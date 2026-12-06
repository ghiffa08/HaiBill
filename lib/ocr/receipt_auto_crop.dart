import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'geometry.dart';
import 'ocr_pipeline.dart';

/// Utilitas Auto-Crop foto struk 2 tahap (100% on-device di background isolate):
/// 1. [preCropReceiptPaper]: memotong latar belakang meja sebelum OCR dengan deteksi
///    rentang kertas terhubung dari pusat (center-outward) agar objek pinggir meja diabaikan.
/// 2. [cropReceiptFromOcr]: memotong presisi mengikuti kluster kotak teks hasil OCR +
///    tepi kertas fisik (termasuk logo atas & QR e-Invoice) serta meluruskan kemiringan
///    secara cepat (dibatasi maks 1600px sebelum rotasi untuk kecepatan 3-4x lipat).
abstract final class ReceiptAutoCrop {
  static const int _maxSavedSide = 1600;

  /// Tahap 1 (Pra-OCR): Deteksi cepat area kertas struk putih/krem di atas meja/latar gelap.
  static Future<Uint8List> preCropReceiptPaper(Uint8List imageBytes) {
    return Isolate.run(() => preCropReceiptPaperSync(imageBytes));
  }

  /// Tahap 2 (Pasca-OCR): Auto-crop presisi mengikuti batas teks struk + tepi kertas fisik
  /// dan meluruskan kemiringan (`skewRadians`) bila miring 1.2°–15°.
  static Future<Uint8List> cropReceiptFromOcr(
    Uint8List imageBytes,
    List<OcrLine> lines, {
    double skewRadians = 0.0,
  }) {
    final rawBoxes = [
      for (final l in lines)
        if (l.text.trim().isNotEmpty) [for (final p in l.box) (p.x, p.y)],
    ];
    return Isolate.run(() => _cropFromBoxesSync(imageBytes, rawBoxes, skewRadians));
  }

  /// Versi sinkron untuk unit test & eksekusi di dalam isolate.
  static Uint8List preCropReceiptPaperSync(Uint8List imageBytes) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) return imageBytes;
    final src = img.bakeOrientation(decoded);
    if (src.width < 120 || src.height < 120) return imageBytes;

    final bounds = _detectBrightPaperRect(src);
    if (bounds == null) return imageBytes;

    final cropArea = bounds.width * bounds.height;
    final fullArea = src.width * src.height;
    // Hanya potong sebelum OCR bila kertas < 84% frame & tetap cukup besar (>= 10%)
    if (cropArea <= 0 || cropArea >= fullArea * 0.84 || cropArea < fullArea * 0.10) {
      return imageBytes;
    }

    final cropped = img.copyCrop(
      src,
      x: bounds.left,
      y: bounds.top,
      width: bounds.width,
      height: bounds.height,
    );
    return Uint8List.fromList(img.encodeJpg(cropped, quality: 94));
  }

  static Uint8List cropReceiptFromOcrSync(
    Uint8List imageBytes,
    List<OcrLine> lines, {
    double skewRadians = 0.0,
  }) {
    final rawBoxes = [
      for (final l in lines)
        if (l.text.trim().isNotEmpty) [for (final p in l.box) (p.x, p.y)],
    ];
    return _cropFromBoxesSync(imageBytes, rawBoxes, skewRadians);
  }

  static Uint8List _cropFromBoxesSync(
    Uint8List imageBytes,
    List<List<(double, double)>> rawBoxes,
    double skewRadians,
  ) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) return imageBytes;
    var work = img.bakeOrientation(decoded);
    if (work.width < 80 || work.height < 80) return imageBytes;

    // Skala turun foto raksasa (> 1600px) sebelum rotasi/crop agar 3-4x lebih cepat & hemat ruang
    var boxScale = 1.0;
    final maxSide = math.max(work.width, work.height);
    if (maxSide > _maxSavedSide) {
      boxScale = _maxSavedSide / maxSide;
      work = img.copyResize(
        work,
        width: (work.width * boxScale).round(),
        height: (work.height * boxScale).round(),
        interpolation: img.Interpolation.linear,
      );
    }

    // Jika tidak ada teks OCR terbaca, fallback ke deteksi kertas berbasis kecerahan
    if (rawBoxes.isEmpty) {
      final paper = _detectBrightPaperRect(work);
      if (paper == null) return imageBytes;
      final areaRatio = (paper.width * paper.height) / (work.width * work.height);
      if (areaRatio >= 0.92 || areaRatio < 0.10) return imageBytes;
      final cropped = img.copyCrop(work, x: paper.left, y: paper.top, width: paper.width, height: paper.height);
      return Uint8List.fromList(img.encodeJpg(cropped, quality: 88));
    }

    // Luruskan kemiringan struk (1.2° .. 15°) agar hasil crop tegak rapi
    final skewDeg = skewRadians * 180 / math.pi;
    var boxes = [
      for (final b in rawBoxes) [for (final (x, y) in b) Point2(x * boxScale, y * boxScale)],
    ];
    var rotated = false;
    if (skewDeg.abs() >= 1.2 && skewDeg.abs() <= 15.0) {
      final origCx = work.width / 2.0;
      final origCy = work.height / 2.0;
      work = img.copyRotate(work, angle: -skewDeg);
      final newCx = work.width / 2.0;
      final newCy = work.height / 2.0;
      final c = math.cos(-skewRadians);
      final s = math.sin(-skewRadians);
      boxes = [
        for (final b in boxes)
          [
            for (final p in b)
              Point2(
                ((p.x - origCx) * c - (p.y - origCy) * s + newCx).clamp(0.0, work.width - 1.0),
                ((p.x - origCx) * s + (p.y - origCy) * c + newCy).clamp(0.0, work.height - 1.0),
              ),
          ],
      ];
      rotated = true;
    }

    // Saring outlier teks latar belakang (mis. tulisan kecil di meja jauh di luar kolom struk)
    final inliers = _filterReceiptCluster(boxes, work.width, work.height);
    var minX = work.width.toDouble();
    var minY = work.height.toDouble();
    var maxX = 0.0;
    var maxY = 0.0;
    for (final b in inliers) {
      for (final p in b) {
        if (p.x < minX) minX = p.x;
        if (p.y < minY) minY = p.y;
        if (p.x > maxX) maxX = p.x;
        if (p.y > maxY) maxY = p.y;
      }
    }

    final textW = math.max(1.0, maxX - minX);
    final textH = math.max(1.0, maxY - minY);

    // Perluas dari kotak teks menuju tepi kertas struk fisik (termasuk logo atas & QR code bawah)
    final refined = _expandToPaperEdges(
      work,
      minX: minX,
      minY: minY,
      maxX: maxX,
      maxY: maxY,
      textW: textW,
      textH: textH,
    );

    final areaRatio = (refined.width * refined.height) / (work.width * work.height);
    if (!rotated && boxScale == 1.0 && areaRatio >= 0.94) {
      return imageBytes;
    }
    if (refined.width < 60 || refined.height < 60) return imageBytes;

    final cropped = img.copyCrop(
      work,
      x: refined.left,
      y: refined.top,
      width: refined.width,
      height: refined.height,
    );
    return Uint8List.fromList(img.encodeJpg(cropped, quality: 88));
  }

  /// Membuang kotak teks terisolasi yang berada jauh di luar kolom utama struk.
  static List<List<Point2>> _filterReceiptCluster(List<List<Point2>> boxes, int imgW, int imgH) {
    if (boxes.length <= 2) return boxes;
    final lefts = <double>[];
    final rights = <double>[];
    final centers = <double>[];
    for (final b in boxes) {
      final l = b.map((p) => p.x).reduce(math.min);
      final r = b.map((p) => p.x).reduce(math.max);
      lefts.add(l);
      rights.add(r);
      centers.add((l + r) / 2);
    }
    lefts.sort();
    rights.sort();
    centers.sort();

    final q1Left = lefts[lefts.length ~/ 4];
    final q3Right = rights[(rights.length * 3) ~/ 4];
    final medCenter = centers[centers.length ~/ 2];
    final estWidth = math.max(imgW * 0.16, q3Right - q1Left);
    final allowMinX = math.min(q1Left, medCenter - estWidth * 0.5) - estWidth * 0.28;
    final allowMaxX = math.max(q3Right, medCenter + estWidth * 0.5) + estWidth * 0.28;

    final kept = [
      for (final b in boxes)
        () {
          final l = b.map((p) => p.x).reduce(math.min);
          final r = b.map((p) => p.x).reduce(math.max);
          final cx = (l + r) / 2;
          return cx >= allowMinX && cx <= allowMaxX && l >= allowMinX - estWidth * 0.15;
        }()
            ? b
            : null,
    ].whereType<List<Point2>>().toList();

    return kept.isEmpty ? boxes : kept;
  }

  /// Memperluas kotak teks ke batas tepi kertas terang di sekitarnya agar logo atas,
  /// QR code e-Invoice Taiwan, dan margin putih kertas struk tetap utuh dan rapi.
  static ({int left, int top, int width, int height}) _expandToPaperEdges(
    img.Image src, {
    required double minX,
    required double minY,
    required double maxX,
    required double maxY,
    required double textW,
    required double textH,
  }) {
    final w = src.width;
    final h = src.height;

    final basePadX = math.max(10.0, textW * 0.06);
    final basePadTop = math.max(14.0, math.min(textH * 0.07, textW * 0.16));
    final basePadBottom = math.max(14.0, math.min(textH * 0.08, textW * 0.20));

    final sampleLumas = <double>[];
    final sx0 = minX.round().clamp(0, w - 1);
    final sx1 = maxX.round().clamp(0, w - 1);
    final sy0 = minY.round().clamp(0, h - 1);
    final sy1 = maxY.round().clamp(0, h - 1);
    final stepX = math.max(1, ((sx1 - sx0) / 20).round());
    final stepY = math.max(1, ((sy1 - sy0) / 26).round());
    for (var y = sy0; y <= sy1; y += stepY) {
      for (var x = sx0; x <= sx1; x += stepX) {
        sampleLumas.add(_paperScore(src.getPixel(x, y)));
      }
    }
    sampleLumas.sort();
    final paperRef = sampleLumas.isEmpty ? 200.0 : sampleLumas[(sampleLumas.length * 0.74).floor()];

    // Sampel tepi luar gambar untuk mengukur warna latar/meja yang sebenarnya
    final bgVals = <double>[];
    final edgeStepX = math.max(2, w ~/ 24);
    final edgeStepY = math.max(2, h ~/ 24);
    for (var x = 0; x < w; x += edgeStepX) {
      bgVals.add(_paperScore(src.getPixel(x, 2)));
      bgVals.add(_paperScore(src.getPixel(x, h - 3)));
    }
    for (var y = 0; y < h; y += edgeStepY) {
      bgVals.add(_paperScore(src.getPixel(2, y)));
      bgVals.add(_paperScore(src.getPixel(w - 3, y)));
    }
    bgVals.sort();
    final bgMed = bgVals.isEmpty ? 80.0 : bgVals[bgVals.length ~/ 2];

    // Untuk screenshot dark-mode (paperRef rendah), cukup gunakan padding proporsional tanpa ekspansi liar
    final isBrightPaper = paperRef >= 95.0 && (paperRef - bgMed) >= 18.0;
    final threshold = isBrightPaper
        ? math.max(paperRef * 0.74, bgMed + (paperRef - bgMed) * 0.48)
        : double.infinity;

    double rowScore(int y, int xStart, int xEnd) {
      if (xEnd <= xStart) return 0;
      final st = math.max(1, ((xEnd - xStart) / 22).round());
      var sum = 0.0;
      var n = 0;
      for (var x = xStart; x <= xEnd; x += st) {
        sum += _paperScore(src.getPixel(x, y));
        n++;
      }
      return n == 0 ? 0 : sum / n;
    }

    double colScore(int x, int yStart, int yEnd) {
      if (yEnd <= yStart) return 0;
      final st = math.max(1, ((yEnd - yStart) / 24).round());
      var sum = 0.0;
      var n = 0;
      for (var y = yStart; y <= yEnd; y += st) {
        sum += _paperScore(src.getPixel(x, y));
        n++;
      }
      return n == 0 ? 0 : sum / n;
    }

    // Batas ekspansi wajar: cukup luas untuk mencakup logo atas & 2 QR code di bagian bawah e-Invoice Taiwan
    final maxExtraX = (textW * 0.16).round();
    final maxExtraTop = (textW * 0.36).round();
    final maxExtraBottom = (textW * 0.48).round();
    final stepScan = math.max(2, (math.min(w, h) / 160).round());

    var left = (minX - basePadX).round().clamp(0, w - 1);
    final minLeft = (minX - basePadX - maxExtraX).round().clamp(0, w - 1);
    if (isBrightPaper) {
      while (left - stepScan >= minLeft && colScore(left - stepScan, sy0, sy1) >= threshold) {
        left -= stepScan;
      }
    }

    var right = (maxX + basePadX).round().clamp(0, w - 1);
    final maxRight = (maxX + basePadX + maxExtraX).round().clamp(0, w - 1);
    if (isBrightPaper) {
      while (right + stepScan <= maxRight && colScore(right + stepScan, sy0, sy1) >= threshold) {
        right += stepScan;
      }
    }

    var top = (minY - basePadTop).round().clamp(0, h - 1);
    final minTop = (minY - basePadTop - maxExtraTop).round().clamp(0, h - 1);
    if (isBrightPaper) {
      while (top - stepScan >= minTop && rowScore(top - stepScan, left, right) >= threshold) {
        top -= stepScan;
      }
    }

    var bottom = (maxY + basePadBottom).round().clamp(0, h - 1);
    final maxBottom = (maxY + basePadBottom + maxExtraBottom).round().clamp(0, h - 1);
    if (isBrightPaper) {
      while (bottom + stepScan <= maxBottom && rowScore(bottom + stepScan, left, right) >= threshold) {
        bottom += stepScan;
      }
    }

    final neatPad = math.max(4, (textW * 0.018).round());
    left = (left - neatPad).clamp(0, w - 1);
    right = (right + neatPad).clamp(0, w - 1);
    top = (top - neatPad).clamp(0, h - 1);
    bottom = (bottom + neatPad).clamp(0, h - 1);

    final cw = (right - left + 1).clamp(1, w - left);
    final ch = (bottom - top + 1).clamp(1, h - top);
    return (left: left, top: top, width: cw, height: ch);
  }

  /// Deteksi cepat persegi kertas struk berbasis **Center-Outward Connected Span**
  /// (mengabaikan pantulan/objek terang di pojok meja dan berjalan 2x lebih cepat pada grid 180px).
  static ({int left, int top, int width, int height})? _detectBrightPaperRect(img.Image src) {
    const targetSide = 180;
    final scale = math.min(1.0, targetSide / math.max(src.width, src.height));
    final sw = math.max(32, (src.width * scale).round());
    final sh = math.max(32, (src.height * scale).round());
    final small = scale < 1.0
        ? img.copyResize(src, width: sw, height: sh, interpolation: img.Interpolation.nearest)
        : src;

    final scores = Float32List(sw * sh);
    for (var y = 0; y < sh; y++) {
      for (var x = 0; x < sw; x++) {
        scores[y * sw + x] = _paperScore(small.getPixel(x, y));
      }
    }

    final borderVals = <double>[];
    final centerVals = <double>[];
    final bx = math.max(2, (sw * 0.06).round());
    final by = math.max(2, (sh * 0.06).round());
    final cx0 = (sw * 0.28).round(), cx1 = (sw * 0.72).round();
    final cy0 = (sh * 0.24).round(), cy1 = (sh * 0.76).round();

    for (var y = 0; y < sh; y++) {
      for (var x = 0; x < sw; x++) {
        final v = scores[y * sw + x];
        if (x < bx || x >= sw - bx || y < by || y >= sh - by) {
          borderVals.add(v);
        } else if (x >= cx0 && x <= cx1 && y >= cy0 && y <= cy1) {
          centerVals.add(v);
        }
      }
    }
    if (borderVals.isEmpty || centerVals.isEmpty) return null;
    borderVals.sort();
    centerVals.sort();

    final borderMed = borderVals[borderVals.length ~/ 2];
    final paperHi = centerVals[(centerVals.length * 0.76).floor()];
    if (paperHi - borderMed < 24.0 || paperHi < 92.0) return null;

    final thresh = borderMed + (paperHi - borderMed) * 0.46;

    // Hitung proyeksi kolom dan titik pusat (centroid) kertas di area tengah
    final colHits = Int32List(sw);
    var sumX = 0.0;
    var sumY = 0.0;
    var weightSum = 0.0;
    for (var y = 1; y < sh - 1; y++) {
      for (var x = 1; x < sw - 1; x++) {
        final s = scores[y * sw + x];
        if (s >= thresh) {
          colHits[x]++;
          if (x >= bx && x < sw - bx && y >= by && y < sh - by) {
            final w = (s - thresh) + 1.0;
            sumX += x * w;
            sumY += y * w;
            weightSum += w;
          }
        }
      }
    }
    if (weightSum <= 0) return null;
    final seedX = (sumX / weightSum).round().clamp(bx, sw - bx - 1);
    final seedY = (sumY / weightSum).round().clamp(by, sh - by - 1);

    // Pindai horizontal keluar dari centroid (toleransi celah 4px untuk teks gelap)
    final minColCount = math.max(3, (sh * 0.14).round());
    final maxGapX = math.max(3, (sw * 0.035).round());
    var left = seedX;
    var gap = 0;
    for (var x = seedX; x >= 0; x--) {
      if (colHits[x] >= minColCount) {
        left = x;
        gap = 0;
      } else if (++gap > maxGapX) {
        break;
      }
    }
    var right = seedX;
    gap = 0;
    for (var x = seedX; x < sw; x++) {
      if (colHits[x] >= minColCount) {
        right = x;
        gap = 0;
      } else if (++gap > maxGapX) {
        break;
      }
    }
    final spanW = right - left + 1;
    if (spanW < sw * 0.16) return null;

    // Pindai vertikal HANYA di dalam rentang kolom kertas [left..right] (toleransi celah barcode/logo)
    final rowHits = Int32List(sh);
    for (var y = 0; y < sh; y++) {
      var hits = 0;
      for (var x = left; x <= right; x++) {
        if (scores[y * sw + x] >= thresh) hits++;
      }
      rowHits[y] = hits;
    }

    final minRowCount = math.max(3, (spanW * 0.34).round());
    final maxGapY = math.max(4, (sh * 0.05).round());
    var top = seedY;
    gap = 0;
    for (var y = seedY; y >= 0; y--) {
      if (rowHits[y] >= minRowCount) {
        top = y;
        gap = 0;
      } else if (++gap > maxGapY) {
        break;
      }
    }
    var bottom = seedY;
    gap = 0;
    for (var y = seedY; y < sh; y++) {
      if (rowHits[y] >= minRowCount) {
        bottom = y;
        gap = 0;
      } else if (++gap > maxGapY) {
        break;
      }
    }
    if (bottom - top < sh * 0.16) return null;

    // Margin pengaman 6.5% agar huruf pinggir tidak pernah terpotong sebelum OCR
    final padX = ((right - left) * 0.065).round() + 2;
    final padY = ((bottom - top) * 0.065).round() + 2;
    final rx0 = ((left - padX).clamp(0, sw - 1) / scale).round().clamp(0, src.width - 1);
    final ry0 = ((top - padY).clamp(0, sh - 1) / scale).round().clamp(0, src.height - 1);
    final rx1 = ((right + padX).clamp(0, sw - 1) / scale).round().clamp(0, src.width - 1);
    final ry1 = ((bottom + padY).clamp(0, sh - 1) / scale).round().clamp(0, src.height - 1);

    return (
      left: rx0,
      top: ry0,
      width: (rx1 - rx0 + 1).clamp(1, src.width - rx0),
      height: (ry1 - ry0 + 1).clamp(1, src.height - ry0),
    );
  }

  /// Skor "kemiripan kertas struk": kecerahan tinggi dikurangi penalti saturasi warna.
  static double _paperScore(img.Pixel p) {
    final r = p.r.toDouble();
    final g = p.g.toDouble();
    final b = p.b.toDouble();
    final luma = 0.299 * r + 0.587 * g + 0.114 * b;
    final maxC = math.max(r, math.max(g, b));
    final minC = math.min(r, math.min(g, b));
    final chroma = maxC - minC;
    return luma - chroma * 0.72;
  }
}
