import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_app/ocr/image_ops.dart';
import 'package:receipt_app/ocr/ocr_pipeline.dart';

void main() {
  group('Traditional Chinese (zh-Hant) OCR Assets & Pipeline', () {
    late List<String> dict;
    late List<String> chars;

    setUpAll(() {
      final raw = File('assets/models/keys.txt').readAsStringSync();
      dict = raw.replaceAll('\r', '').replaceFirst(RegExp(r'\n$'), '').split('\n');
      chars = ['blank', ...dict, ' '];
    });

    test('keys.txt matches PP-OCRv5 output class count (18385)', () {
      expect(dict.length, 18383);
      expect(chars.length, 18385);
      expect(chars.first, 'blank');
      expect(chars.last, ' ');
    });

    test('keys.txt contains all critical Taiwan receipt characters', () {
      const requiredTokens = [
        '統一超商',
        '萊爾富',
        '全家',
        '全聯福利中心',
        '總計',
        '合計',
        '小計',
        '應付金額',
        '現金',
        '電子發票',
        '新台幣',
        '元',
        '發票',
        '統編',
        '載具',
      ];
      final charSet = dict.toSet();
      final missing = <String>[];
      for (final token in requiredTokens) {
        for (final rune in token.runes) {
          final ch = String.fromCharCode(rune);
          if (!charSet.contains(ch)) {
            missing.add(ch);
          }
        }
      }
      expect(missing, isEmpty, reason: 'Missing zh-Hant chars: $missing');
    });

    test('OcrPipeline.recTensor uses 48px height matching PP-OCRv5 rec.onnx', () {
      final crop = BgrImage.zeros(120, 32);
      final tensor = OcrPipeline.recTensor([crop], [0]);
      expect(tensor.shape[0], 1);
      expect(tensor.shape[1], 3);
      expect(tensor.shape[2], 48);
      expect(tensor.shape[3], 320);
    });

    test('OcrPipeline.ctcDecode decodes zh-Hant indices and guards out-of-bounds', () {
      final idxTotal1 = chars.indexOf('總');
      final idxTotal2 = chars.indexOf('計');
      expect(idxTotal1, greaterThan(0));
      expect(idxTotal2, greaterThan(0));

      final decoded = OcrPipeline.ctcDecode(
        [0, idxTotal1, idxTotal1, 0, idxTotal2, 999999, -1],
        [0.1, 0.95, 0.90, 0.2, 0.92, 0.5, 0.5],
        1,
        7,
        chars,
      );
      expect(decoded.length, 1);
      expect(decoded.first.text, '總計');
      expect(decoded.first.score, closeTo((0.95 + 0.92) / 2, 1e-6));
    });
  });
}
