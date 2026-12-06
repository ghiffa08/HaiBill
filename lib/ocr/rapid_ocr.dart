// Ported to Dart from RapidOCR 1.4.4 (https://github.com/RapidAI/RapidOCR),
// itself derived from PaddleOCR: Copyright (c) 2020 PaddlePaddle Authors.
// Licensed under the Apache License 2.0 (see NOTICES).
// Changed for Receipt: translated from Python to Dart and adapted to the app.

import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';

import 'db_postprocess.dart';
import 'image_ops.dart';
import 'ocr_pipeline.dart';

class OcrResult {
  final List<OcrLine> lines;
  final Map<String, int> timingsMs;
  final int imageWidth, imageHeight;
  const OcrResult(this.lines, this.timingsMs, this.imageWidth, this.imageHeight);

  String get text => lines.map((l) => l.text).join('\n');
}

/// RapidOCR (PP-OCRv4/v5 det + cls + rec) on-device via ONNX Runtime.
///
/// Dilengkapi antrean eksklusif (`_withLock`) dan blok `try/finally` ketat pada
/// seluruh handle native `OrtValue` serta `ui.Codec`/`ui.Image` agar bebas bocor memori.
class RapidOcr {
  final OrtSession _det;
  final OrtSession _cls;
  final OrtSession _rec;
  final List<String> _chars;
  Future<void> _serial = Future<void>.value();
  bool _closed = false;

  RapidOcr._(this._det, this._cls, this._rec, this._chars);

  static Future<RapidOcr> load() async {
    final ort = OnnxRuntime();
    final options = OrtSessionOptions(useArena: false, intraOpNumThreads: 4);
    final det = await ort.createSessionFromAsset('assets/models/det.onnx', options: options);
    final cls = await ort.createSessionFromAsset('assets/models/cls.onnx', options: options);
    final rec = await ort.createSessionFromAsset('assets/models/rec.onnx', options: options);
    final keys = await rootBundle.loadString('assets/models/keys.txt');
    final dict = keys.replaceAll('\r', '').replaceFirst(RegExp(r'\n$'), '').split('\n');
    return RapidOcr._(det, cls, rec, ['blank', ...dict, ' ']);
  }

  Future<T> _withLock<T>(Future<T> Function() action) {
    final prev = _serial;
    final gate = Completer<void>();
    _serial = gate.future;
    return prev.then((_) async {
      try {
        if (_closed) throw StateError('RapidOcr session is already closed.');
        return await action();
      } finally {
        gate.complete();
      }
    });
  }

  Future<void> warmUp() => _withLock(() async {
        for (final (session, shape) in [
          (_det, [1, 3, 96, 96]),
          (_cls, [1, 3, 48, 192]),
          (_rec, [1, 3, 48, 320]),
        ]) {
          OrtValue? input;
          Map<String, OrtValue>? out;
          try {
            input = await OrtValue.fromList(Float32List(shape.reduce((a, b) => a * b)), shape);
            out = await session.run({'x': input});
          } finally {
            await input?.dispose();
            if (out != null) {
              for (final v in out.values) {
                await v.dispose();
              }
            }
          }
        }
      });

  Future<void> close() => _withLock(() async {
        _closed = true;
        await _det.close();
        await _cls.close();
        await _rec.close();
      });

  Future<OcrResult> recognize(Uint8List imageBytes) => _withLock(() async {
        final timings = <String, int>{};
        final sw = Stopwatch()..start();
        void lap(String name) {
          timings[name] = sw.elapsedMilliseconds;
          sw.reset();
        }

        ui.Codec? codec;
        ui.Image? frame;
        final Uint8List rgba;
        final int w;
        final int h;
        try {
          codec = await ui.instantiateImageCodec(imageBytes);
          frame = (await codec.getNextFrame()).image;
          final byteData = await frame.toByteData(format: ui.ImageByteFormat.rawRgba);
          if (byteData == null) {
            throw const FormatException('Gagal membaca piksel gambar untuk OCR.');
          }
          rgba = byteData.buffer.asUint8List();
          w = frame.width;
          h = frame.height;
        } finally {
          frame?.dispose();
          codec?.dispose();
        }

        final detInput = await _prepareInIsolate(w, h, rgba);
        lap('decodifica');

        final pred = await _runFloat(_det, detInput.tensor);
        lap('rilevamento');

        final (boxes, crops) = await _cropInIsolate(detInput, pred);
        lap('ritagli');
        if (boxes.isEmpty) return OcrResult(const [], timings, detInput.rawW, detInput.rawH);

        for (final batch in OcrPipeline.batches(crops, OcrConfig.clsBatch)) {
          final t = OcrPipeline.clsTensor(crops, batch);
          final probs = await _runFloat(_cls, t);
          OcrPipeline.applyCls(crops, batch, probs);
        }
        lap('orientamento');

        final texts = List<({String text, double score})>.filled(crops.length, (text: '', score: 0.0));
        for (final batch in OcrPipeline.batches(crops, OcrConfig.recBatch)) {
          final t = OcrPipeline.recTensor(crops, batch);
          OrtValue? input;
          Map<String, OrtValue>? out;
          try {
            input = await OrtValue.fromList(t.data, t.shape);
            out = await _rec.run({'x': input});
            final idxValue = out['indices']!, scoreValue = out['scores']!;
            final indices = (await idxValue.asFlattenedList()).cast<int>();
            final scores = (await scoreValue.asFlattenedList()).map((e) => (e as num).toDouble()).toList();
            final n = idxValue.shape[0], steps = idxValue.shape[1];
            final decoded = OcrPipeline.ctcDecode(indices, scores, n, steps, _chars);
            for (var k = 0; k < batch.length; k++) {
              texts[batch[k]] = decoded[k];
            }
          } finally {
            await input?.dispose();
            if (out != null) {
              for (final v in out.values) {
                await v.dispose();
              }
            }
          }
        }
        lap('riconoscimento');

        final lines = <OcrLine>[
          for (var i = 0; i < boxes.length; i++)
            if (texts[i].score >= OcrConfig.textScore)
              OcrLine(OcrPipeline.toOriginal(detInput, boxes[i].points), texts[i].text, texts[i].score),
        ];
        return OcrResult(lines, timings, detInput.rawW, detInput.rawH);
      });

  static Future<DetInput> _prepareInIsolate(int w, int h, Uint8List rgba) =>
      Isolate.run(() => OcrPipeline.prepareDetection(BgrImage.fromRgba(w, h, rgba)));

  static Future<(List<DetBox>, List<BgrImage>)> _cropInIsolate(DetInput input, Float32List pred) =>
      Isolate.run(() {
        final boxes = OcrPipeline.detectBoxes(input, pred);
        return (boxes, OcrPipeline.cropLines(input.image, boxes));
      });

  /// Esegue un modello con un solo input "x" e un solo output float.
  static Future<Float32List> _runFloat(OrtSession session, Tensor t) async {
    OrtValue? input;
    Map<String, OrtValue>? out;
    try {
      input = await OrtValue.fromList(t.data, t.shape);
      out = await session.run({'x': input});
      final value = out.values.first;
      final list = await value.asFlattenedList();
      return list is Float32List ? list : Float32List.fromList([for (final e in list) (e as num).toDouble()]);
    } finally {
      await input?.dispose();
      if (out != null) {
        for (final v in out.values) {
          await v.dispose();
        }
      }
    }
  }
}
