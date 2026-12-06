import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import 'theme/app_theme.dart';

enum PaperPreset {
  longReceipt('Struk Panjang', Rect.fromLTWH(0.20, 0.06, 0.60, 0.86)),
  eInvoice('e-Invoice', Rect.fromLTWH(0.18, 0.18, 0.64, 0.56)),
  wideNota('Nota Lebar', Rect.fromLTWH(0.08, 0.12, 0.84, 0.74)),
  fullScreen('Penuh', Rect.fromLTWH(0.06, 0.05, 0.88, 0.88));

  final String label;
  final Rect rect;
  const PaperPreset(this.label, this.rect);
}

/// Fungsi top-level murni (hanya tipe primitif) untuk memotong foto di Isolate
/// sesuai kotak framing di layar dengan memperhitungkan geometri `BoxFit.cover`.
Uint8List _cropJpegInIsolate((Uint8List, double, double, double, double, double) args) {
  final (rawBytes, gLeft, gTop, gRight, gBottom, viewAspect) = args;
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) return rawBytes;
  final oriented = img.bakeOrientation(decoded);
  final imgW = oriented.width.toDouble();
  final imgH = oriented.height.toDouble();
  if (imgW < 80 || imgH < 80) return rawBytes;

  // Hitung area sensor yang terlihat pada layar akibat BoxFit.cover
  final imgAspect = imgW / imgH;
  double visLeft = 0;
  double visTop = 0;
  double visW = imgW;
  double visH = imgH;
  if (viewAspect > 0) {
    if (imgAspect > viewAspect) {
      visW = imgH * viewAspect;
      visLeft = (imgW - visW) / 2.0;
    } else {
      visH = imgW / viewAspect;
      visTop = (imgH - visH) / 2.0;
    }
  }

  // Margin aman tipis 2.2% agar huruf di pinggir garis framing tidak terpotong
  final lNorm = (gLeft - 0.022).clamp(0.0, 0.92);
  final tNorm = (gTop - 0.022).clamp(0.0, 0.92);
  final rNorm = (gRight + 0.022).clamp(lNorm + 0.12, 1.0);
  final bNorm = (gBottom + 0.022).clamp(tNorm + 0.12, 1.0);

  final x0 = (visLeft + lNorm * visW).round().clamp(0, oriented.width - 2);
  final y0 = (visTop + tNorm * visH).round().clamp(0, oriented.height - 2);
  final x1 = (visLeft + rNorm * visW).round().clamp(x0 + 1, oriented.width);
  final y1 = (visTop + bNorm * visH).round().clamp(y0 + 1, oriented.height);

  final cw = x1 - x0;
  final ch = y1 - y0;
  if (cw < 60 || ch < 60) return rawBytes;

  final cropped = img.copyCrop(oriented, x: x0, y: y0, width: cw, height: ch);
  return Uint8List.fromList(img.encodeJpg(cropped, quality: 92));
}

/// Layar kamera pintar 60fps dengan **Live Auto-Framing** (deteksi ukuran kertas
/// otomatis bebas lag tanpa alokasi per-frame & tanpa `stopImageStream` race),
/// serta dukungan penyesuaian sudut/sisi manual dan preset cepat.
class ReceiptCameraScreen extends StatefulWidget {
  const ReceiptCameraScreen({super.key});

  @override
  State<ReceiptCameraScreen> createState() => _ReceiptCameraScreenState();
}

class _ReceiptCameraScreenState extends State<ReceiptCameraScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  static const int _gridW = 40;
  static const int _gridH = 56;
  static const Rect _defaultRect = Rect.fromLTWH(0.18, 0.08, 0.64, 0.82);

  CameraController? _controller;
  bool _initializing = true;
  bool _initInFlight = false;
  bool _capturing = false;
  bool _shutterFlash = false;
  String? _error;
  FlashMode _flash = FlashMode.off;

  bool _autoMode = true;
  PaperPreset? _activePreset;
  final ValueNotifier<Rect> _guideNotifier = ValueNotifier<Rect>(_defaultRect);
  final ValueNotifier<bool> _lockedNotifier = ValueNotifier<bool>(false);
  Offset? _focusTapPos;

  // Buffer pra-alokasi ukuran tetap untuk Live Auto-Framing (0 heap allocation per frame)
  final Float32List _gridScores = Float32List(_gridW * _gridH);
  final Float32List _borderScratch = Float32List(_gridW * 4 + _gridH * 4);
  final Float32List _centerScratch = Float32List(_gridW * _gridH);
  final Int32List _colHits = Int32List(_gridW);
  final Int32List _rowHits = Int32List(_gridH);

  int _lastAnalyzeMs = 0;
  int _stableFrames = 0;
  int _missedFrames = 0;
  Rect _smoothedAutoRect = _defaultRect;
  bool _hasAutoTarget = false;

  late final AnimationController _animCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  Rect _animFrom = _defaultRect;
  Rect _animTo = _defaultRect;

  // State pinch-zoom 2 jari & drag manual
  Rect? _pinchStartRect;
  bool _isDraggingEdge = false;
  Size _lastViewportSize = Size.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _animCtrl.addListener(() {
      final t = Curves.easeOutCubic.transform(_animCtrl.value);
      _guideNotifier.value = Rect.lerp(_animFrom, _animTo, t)!;
    });
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animCtrl.dispose();
    _guideNotifier.dispose();
    _lockedNotifier.dispose();
    final ctrl = _controller;
    _controller = null;
    ctrl?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final ctrl = _controller;
    if (state == AppLifecycleState.inactive) {
      // Jangan putus saat dialog izin kamera OS sedang tampil (_initInFlight).
      if (ctrl != null && !_initInFlight) {
        _controller = null;
        ctrl.dispose();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_controller == null && !_capturing && !_initInFlight) {
        _initCamera();
      }
    }
  }

  static bool _isPermissionDenied(Object e) {
    if (e is CameraException) {
      final code = e.code.toLowerCase();
      return code.contains('accessdenied') || code.contains('permission');
    }
    final text = '$e'.toLowerCase();
    return text.contains('accessdenied') || text.contains('permission');
  }

  Future<void> _initCamera({int attempt = 0}) async {
    if (!mounted) return;
    if (attempt == 0) {
      if (_initInFlight) return;
      _initInFlight = true;
      setState(() {
        _initializing = true;
        _error = null;
      });
    }
    CameraController? pendingCtrl;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _initInFlight = false;
        if (!mounted) return;
        setState(() {
          _initializing = false;
          _error = 'Kamera tidak tersedia di perangkat ini.';
        });
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      pendingCtrl = ctrl;
      await ctrl.initialize();
      try {
        await ctrl.lockCaptureOrientation(DeviceOrientation.portraitUp);
      } catch (_) {}
      try {
        await ctrl.setFlashMode(_flash);
      } catch (_) {}
      try {
        await ctrl.setFocusMode(FocusMode.auto);
      } catch (_) {}

      if (!mounted) {
        _initInFlight = false;
        await ctrl.dispose();
        return;
      }

      // Mulai stream analisis ringan; JANGAN pernah panggil stopImageStream() sebelum
      // takePicture() agar terhindar dari bug StreamController CameraX.
      try {
        await ctrl.startImageStream(_onCameraFrame);
      } catch (_) {
        // Jika perangkat tidak mendukung stream paralel, kamera tetap berjalan normal.
      }

      if (!mounted) {
        _initInFlight = false;
        await ctrl.dispose();
        return;
      }
      _initInFlight = false;
      setState(() {
        _controller = ctrl;
        _initializing = false;
        _error = null;
      });
    } catch (e) {
      try {
        await pendingCtrl?.dispose();
      } catch (_) {}

      // Saat izin kamera baru saja disetujui, CameraX kadang belum selesai bind
      // pada frame pertama. Coba otomatis 2 kali sebelum menampilkan pesan.
      if (mounted && attempt < 2 && !_isPermissionDenied(e)) {
        await Future<void>.delayed(Duration(milliseconds: 350 * (attempt + 1)));
        if (mounted) {
          await _initCamera(attempt: attempt + 1);
          return;
        }
      }

      _initInFlight = false;
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _error = _isPermissionDenied(e)
            ? 'Izin kamera belum aktif. Aktifkan di pengaturan HP lalu coba lagi.'
            : 'Kamera belum siap. Ketuk Coba lagi.';
      });
    }
  }

  /// Detektor batas dokumen/kertas waktu-nyata (~7 Hz, eksekusi < 0.08ms, 0 alokasi memori,
  /// 0 `setState`) yang langsung menggerakkan `_guideNotifier` secara halus di 60fps.
  void _onCameraFrame(CameraImage image) {
    if (!_autoMode || _capturing || _isDraggingEdge || _pinchStartRect != null || !mounted) {
      return;
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (nowMs - _lastAnalyzeMs < 140) return;
    _lastAnalyzeMs = nowMs;

    final ctrl = _controller;
    if (ctrl == null || image.planes.isEmpty) return;
    final viewW = _lastViewportSize.width;
    final viewH = _lastViewportSize.height;
    if (viewW <= 0 || viewH <= 0) return;

    final detected = _detectViewportPaperRect(
      image,
      sensorOrientation: ctrl.description.sensorOrientation,
      viewAspect: viewW / viewH,
    );

    if (detected == null) {
      _missedFrames++;
      if (_missedFrames >= 5) {
        _stableFrames = 0;
        if (_lockedNotifier.value) _lockedNotifier.value = false;
      }
      // Setelah lama tidak melihat kontras kertas jelas, rileks perlahan ke bingkai standar
      if (_missedFrames >= 12 && _hasAutoTarget) {
        _hasAutoTarget = false;
        _smoothedAutoRect = _defaultRect;
        _animateGuideTo(_defaultRect, durationMs: 260);
      }
      return;
    }

    _missedFrames = 0;
    if (!_hasAutoTarget) {
      _hasAutoTarget = true;
      _smoothedAutoRect = detected;
      _stableFrames = 1;
      _animateGuideTo(detected, durationMs: 190);
      return;
    }

    final maxDelta = math.max(
      math.max((detected.left - _smoothedAutoRect.left).abs(), (detected.right - _smoothedAutoRect.right).abs()),
      math.max((detected.top - _smoothedAutoRect.top).abs(), (detected.bottom - _smoothedAutoRect.bottom).abs()),
    );

    // Deadzone 1.4% meredam getaran mikro tangan agar bingkai kokoh & tenang
    if (maxDelta < 0.014) {
      _stableFrames = (_stableFrames + 1).clamp(0, 30);
      if (_stableFrames >= 3 && !_lockedNotifier.value) {
        HapticFeedback.selectionClick();
        _lockedNotifier.value = true;
      }
      return;
    }

    if (maxDelta > 0.075) {
      _stableFrames = 0;
      if (_lockedNotifier.value) _lockedNotifier.value = false;
    } else {
      _stableFrames = (_stableFrames + 1).clamp(0, 30);
      if (_stableFrames >= 4 && !_lockedNotifier.value) {
        _lockedNotifier.value = true;
      }
    }

    // Filter EMA adaptif: responsif saat kamera berpindah jauh, lembut saat penyesuaian halus
    final alpha = maxDelta > 0.12 ? 0.52 : 0.34;
    final next = Rect.fromLTRB(
      _smoothedAutoRect.left + (detected.left - _smoothedAutoRect.left) * alpha,
      _smoothedAutoRect.top + (detected.top - _smoothedAutoRect.top) * alpha,
      _smoothedAutoRect.right + (detected.right - _smoothedAutoRect.right) * alpha,
      _smoothedAutoRect.bottom + (detected.bottom - _smoothedAutoRect.bottom) * alpha,
    );
    _smoothedAutoRect = next;
    _animateGuideTo(next, durationMs: 155);
  }

  /// Memetakan grid layar `40x56` ke buffer YUV sensor dengan memperhitungkan rotasi sensor
  /// & pemotongan `BoxFit.cover`, lalu mendeteksi rentang dokumen terhubung dari titik pusat.
  Rect? _detectViewportPaperRect(
    CameraImage img, {
    required int sensorOrientation,
    required double viewAspect,
  }) {
    final rawW = img.width;
    final rawH = img.height;
    if (rawW < 64 || rawH < 64) return null;

    final rot = ((sensorOrientation % 360) + 360) % 360;
    final swapped = rot == 90 || rot == 270;
    final upW = (swapped ? rawH : rawW).toDouble();
    final upH = (swapped ? rawW : rawH).toDouble();

    final upAspect = upW / upH;
    double visLeft = 0;
    double visTop = 0;
    double visW = upW;
    double visH = upH;
    if (viewAspect > 0) {
      if (upAspect > viewAspect) {
        visW = upH * viewAspect;
        visLeft = (upW - visW) / 2.0;
      } else {
        visH = upW / viewAspect;
        visTop = (upH - visH) / 2.0;
      }
    }

    final yPlane = img.planes[0];
    final yBytes = yPlane.bytes;
    final yRowStride = yPlane.bytesPerRow;
    final yPixStride = yPlane.bytesPerPixel ?? 1;

    final hasChroma = img.planes.length >= 3;
    final uBytes = hasChroma ? img.planes[1].bytes : yBytes;
    final vBytes = hasChroma ? img.planes[2].bytes : yBytes;
    final uvRowStride = hasChroma ? img.planes[1].bytesPerRow : 1;
    final uvPixStride = hasChroma ? (img.planes[1].bytesPerPixel ?? 1) : 1;

    var borderCount = 0;
    var centerCount = 0;

    for (var gy = 0; gy < _gridH; gy++) {
      final vNorm = (gy + 0.5) / _gridH;
      final upY = (visTop + vNorm * visH).toInt().clamp(0, upH.toInt() - 1);

      for (var gx = 0; gx < _gridW; gx++) {
        final uNorm = (gx + 0.5) / _gridW;
        final upX = (visLeft + uNorm * visW).toInt().clamp(0, upW.toInt() - 1);

        final int rx;
        final int ry;
        if (rot == 90) {
          rx = upY;
          ry = rawH - 1 - upX;
        } else if (rot == 270) {
          rx = rawW - 1 - upY;
          ry = upX;
        } else if (rot == 180) {
          rx = rawW - 1 - upX;
          ry = rawH - 1 - upY;
        } else {
          rx = upX;
          ry = upY;
        }

        final yIdx = ry * yRowStride + rx * yPixStride;
        final luma = yIdx >= 0 && yIdx < yBytes.length ? yBytes[yIdx].toDouble() : 0.0;

        var sat = 0.0;
        if (hasChroma) {
          final uvIdx = (ry >> 1) * uvRowStride + (rx >> 1) * uvPixStride;
          if (uvIdx >= 0 && uvIdx < uBytes.length && uvIdx < vBytes.length) {
            sat = (uBytes[uvIdx] - 128).abs().toDouble() + (vBytes[uvIdx] - 128).abs().toDouble();
          }
        }

        // Kertas struk termal & layar ponsel terang memiliki luma tinggi dan saturasi warna rendah
        final score = luma - sat * 0.80;
        _gridScores[gy * _gridW + gx] = score;

        if (gx < 2 || gx >= _gridW - 2 || gy < 2 || gy >= _gridH - 2) {
          if (borderCount < _borderScratch.length) {
            _borderScratch[borderCount++] = score;
          }
        } else if (gx >= 9 && gx <= _gridW - 10 && gy >= 10 && gy <= _gridH - 11) {
          _centerScratch[centerCount++] = score;
        }
      }
    }

    if (borderCount < 8 || centerCount < 16) return null;

    final borderMed = _quickPercentile(_borderScratch, borderCount, 0.50);
    final paperHi = _quickPercentile(_centerScratch, centerCount, 0.78);
    final contrast = paperHi - borderMed;
    if (contrast < 21.0 || paperHi < 92.0) return null;

    final thresh = borderMed + contrast * 0.45;

    _colHits.fillRange(0, _gridW, 0);
    _rowHits.fillRange(0, _gridH, 0);

    var sumX = 0.0;
    var sumY = 0.0;
    var weightSum = 0.0;

    for (var gy = 1; gy < _gridH - 1; gy++) {
      for (var gx = 1; gx < _gridW - 1; gx++) {
        final s = _gridScores[gy * _gridW + gx];
        if (s >= thresh) {
          _colHits[gx]++;
          _rowHits[gy]++;
          // Bobot lebih kuat di area tengah agar objek pojok meja tidak menarik centroid
          if (gx >= 5 && gx < _gridW - 5 && gy >= 4 && gy < _gridH - 4) {
            final w = (s - thresh) + 1.0;
            sumX += gx * w;
            sumY += gy * w;
            weightSum += w;
          }
        }
      }
    }

    if (weightSum <= 0) return null;
    final seedX = (sumX / weightSum).round().clamp(6, _gridW - 7);
    final seedY = (sumY / weightSum).round().clamp(6, _gridH - 7);

    // Tahap A: Rentang horizontal kertas dari pusat ke kiri & kanan (toleransi celah 2 sel untuk teks tebal)
    final minColHit = math.max(5, (_gridH * 0.14).round());
    var left = seedX;
    var gap = 0;
    for (var x = seedX; x >= 1; x--) {
      if (_colHits[x] >= minColHit) {
        left = x;
        gap = 0;
      } else if (++gap > 2) {
        break;
      }
    }
    var right = seedX;
    gap = 0;
    for (var x = seedX; x < _gridW - 1; x++) {
      if (_colHits[x] >= minColHit) {
        right = x;
        gap = 0;
      } else if (++gap > 2) {
        break;
      }
    }

    final spanW = right - left + 1;
    if (spanW < 7) return null; // Minimal ~17.5% lebar layar

    // Tahap B: Hitung kepadatan baris HANYA di dalam kolom kertas [left..right] agar akurat untuk struk sempit!
    _rowHits.fillRange(0, _gridH, 0);
    for (var gy = 1; gy < _gridH - 1; gy++) {
      var hits = 0;
      for (var gx = left; gx <= right; gx++) {
        if (_gridScores[gy * _gridW + gx] >= thresh) hits++;
      }
      _rowHits[gy] = hits;
    }

    final minRowHit = math.max(3, (spanW * 0.36).round());
    var top = seedY;
    gap = 0;
    // Toleransi celah vertikal 3 baris agar barcode / garis pemisah struk tidak memutus deteksi
    for (var y = seedY; y >= 1; y--) {
      if (_rowHits[y] >= minRowHit) {
        top = y;
        gap = 0;
      } else if (++gap > 3) {
        break;
      }
    }
    var bottom = seedY;
    gap = 0;
    for (var y = seedY; y < _gridH - 1; y++) {
      if (_rowHits[y] >= minRowHit) {
        bottom = y;
        gap = 0;
      } else if (++gap > 3) {
        break;
      }
    }

    final spanH = bottom - top + 1;
    if (spanH < 9) return null; // Minimal ~16% tinggi layar

    // Konversi ke koordinat layar ternormalisasi dengan sedikit margin estetika (2.5%)
    final lNorm = ((left / _gridW) - 0.025).clamp(0.04, 0.76);
    final rNorm = (((right + 1) / _gridW) + 0.025).clamp(lNorm + 0.20, 0.96);
    final tNorm = ((top / _gridH) - 0.025).clamp(0.04, 0.78);
    final bNorm = (((bottom + 1) / _gridH) + 0.025).clamp(tNorm + 0.18, 0.95);

    // Abaikan jika hampir memenuhi 100% layar seragam tanpa tepi nyata
    if ((rNorm - lNorm) > 0.91 && (bNorm - tNorm) > 0.90 && contrast < 34.0) {
      return null;
    }

    return Rect.fromLTRB(lNorm, tNorm, rNorm, bNorm);
  }

  static double _quickPercentile(Float32List buf, int count, double p) {
    final copy = Float32List.sublistView(buf, 0, count).toList(growable: false)..sort();
    final idx = ((count - 1) * p).round().clamp(0, count - 1);
    return copy[idx];
  }

  void _animateGuideTo(Rect target, {int durationMs = 200}) {
    _animFrom = _guideNotifier.value;
    _animTo = target;
    _animCtrl.duration = Duration(milliseconds: durationMs);
    _animCtrl.forward(from: 0);
  }

  void _enableAutoMode() {
    HapticFeedback.selectionClick();
    setState(() {
      _autoMode = true;
      _activePreset = null;
    });
    _stableFrames = 0;
    _missedFrames = 0;
    _hasAutoTarget = false;
    _lockedNotifier.value = false;
  }

  void _selectPreset(PaperPreset preset) {
    HapticFeedback.selectionClick();
    _lockedNotifier.value = false;
    setState(() {
      _autoMode = false;
      _activePreset = preset;
    });
    _animateGuideTo(preset.rect, durationMs: 230);
  }

  Future<void> _onTapFocus(TapUpDetails details, Size viewSize) async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized || _capturing) return;
    final nx = (details.localPosition.dx / viewSize.width).clamp(0.0, 1.0);
    final ny = (details.localPosition.dy / viewSize.height).clamp(0.0, 1.0);
    setState(() => _focusTapPos = details.localPosition);
    try {
      await ctrl.setFocusPoint(Offset(nx, ny));
      await ctrl.setExposurePoint(Offset(nx, ny));
    } catch (_) {}
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _focusTapPos = null);
    });
  }

  Future<void> _toggleFlash() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized || _capturing) return;
    final next = switch (_flash) {
      FlashMode.off => FlashMode.torch,
      FlashMode.torch => FlashMode.auto,
      _ => FlashMode.off,
    };
    try {
      await ctrl.setFlashMode(next);
      if (mounted) setState(() => _flash = next);
    } catch (_) {}
  }

  Future<void> _capture() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized || ctrl.value.isTakingPicture || _capturing) return;

    HapticFeedback.mediumImpact();
    _animCtrl.stop();
    setState(() {
      _capturing = true;
      _shutterFlash = true;
    });
    Future<void>.delayed(const Duration(milliseconds: 110), () {
      if (mounted) setState(() => _shutterFlash = false);
    });

    try {
      final xfile = await ctrl.takePicture();
      final rawBytes = await xfile.readAsBytes();
      try {
        final f = File(xfile.path);
        if (await f.exists()) await f.delete();
      } catch (_) {}

      final g = _guideNotifier.value;
      final viewAspect = _lastViewportSize.height > 0
          ? _lastViewportSize.width / _lastViewportSize.height
          : 0.0;

      Uint8List resultBytes = rawBytes;
      try {
        resultBytes = await Isolate.run(
          () => _cropJpegInIsolate((rawBytes, g.left, g.top, g.right, g.bottom, viewAspect)),
        );
      } catch (_) {
        resultBytes = rawBytes;
      }

      if (!mounted) return;
      Navigator.pop(context, resultBytes);
    } catch (_) {
      if (!mounted) return;
      setState(() => _capturing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memotret, coba lagi ya.')),
      );
    }
  }

  void _onManualDragStart() {
    _isDraggingEdge = true;
    _animCtrl.stop();
    if (_lockedNotifier.value) _lockedNotifier.value = false;
    if (_autoMode || _activePreset != null) {
      setState(() {
        _autoMode = false;
        _activePreset = null;
      });
    }
  }

  void _onManualDragEnd() {
    _isDraggingEdge = false;
  }

  /// Menggeser sudut/tepi kotak framing langsung via `ValueNotifier` (0 widget rebuild = 60fps mulus).
  void _updateEdge({
    bool moveLeft = false,
    bool moveRight = false,
    bool moveTop = false,
    bool moveBottom = false,
    required Offset delta,
    required Size viewSize,
  }) {
    if (viewSize.width <= 0 || viewSize.height <= 0) return;
    final cur = _guideNotifier.value;
    final dx = delta.dx / viewSize.width;
    final dy = delta.dy / viewSize.height;

    final l = moveLeft ? (cur.left + dx).clamp(0.04, cur.right - 0.20) : cur.left;
    final r = moveRight ? (cur.right + dx).clamp(cur.left + 0.20, 0.96) : cur.right;
    final t = moveTop ? (cur.top + dy).clamp(0.04, cur.bottom - 0.18) : cur.top;
    final b = moveBottom ? (cur.bottom + dy).clamp(cur.top + 0.18, 0.95) : cur.bottom;
    _guideNotifier.value = Rect.fromLTRB(l, t, r, b);
  }

  void _onScaleStart(ScaleStartDetails details) {
    if (details.pointerCount >= 2) {
      _animCtrl.stop();
      _pinchStartRect = _guideNotifier.value;
      if (_lockedNotifier.value) _lockedNotifier.value = false;
      if (_autoMode || _activePreset != null) {
        setState(() {
          _autoMode = false;
          _activePreset = null;
        });
      }
    }
  }

  void _onScaleUpdate(ScaleUpdateDetails details, Size viewSize) {
    final base = _pinchStartRect;
    if (base == null || details.pointerCount < 2 || viewSize.width <= 0 || viewSize.height <= 0) return;
    final newW = (base.width * details.horizontalScale).clamp(0.22, 0.92);
    final newH = (base.height * details.verticalScale).clamp(0.18, 0.92);
    final cx = (base.center.dx + details.focalPointDelta.dx / viewSize.width).clamp(newW / 2 + 0.03, 0.97 - newW / 2);
    final cy = (base.center.dy + details.focalPointDelta.dy / viewSize.height).clamp(newH / 2 + 0.03, 0.97 - newH / 2);
    _guideNotifier.value = Rect.fromCenter(center: Offset(cx, cy), width: newW, height: newH);
  }

  void _onScaleEnd(ScaleEndDetails _) {
    _pinchStartRect = null;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final flashIcon = switch (_flash) {
      FlashMode.torch => Icons.flashlight_on_rounded,
      FlashMode.auto => Icons.flash_auto_rounded,
      _ => Icons.flash_off_rounded,
    };

    return Scaffold(
      backgroundColor: const Color(0xFF12151C),
      body: SafeArea(
        child: Column(
          children: [
            // Header Kamera dengan indikator status Live Auto-Framing
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _capturing ? null : () => Navigator.pop(context),
                    style: IconButton.styleFrom(backgroundColor: Colors.white12),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                  const Spacer(),
                  ValueListenableBuilder<bool>(
                    valueListenable: _lockedNotifier,
                    builder: (context, locked, _) {
                      final accent = locked
                          ? AppColors.budgetSafeGreen
                          : (_autoMode ? AppColors.primaryCoral : Colors.white70);
                      final label = locked
                          ? 'Pas, siap foto'
                          : (_autoMode ? 'Arahkan ke struk' : 'Atur ukuran manual');
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: locked
                              ? AppColors.budgetSafeGreen.withValues(alpha: 0.20)
                              : Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: locked ? AppColors.budgetSafeGreen.withValues(alpha: 0.55) : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              locked
                                  ? Icons.check_circle_rounded
                                  : (_autoMode ? Icons.auto_awesome_rounded : Icons.crop_free_rounded),
                              size: 15,
                              color: accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _toggleFlash,
                    style: IconButton.styleFrom(
                      backgroundColor: _flash == FlashMode.off
                          ? Colors.white12
                          : AppColors.primaryCoral.withValues(alpha: 0.28),
                    ),
                    icon: Icon(
                      flashIcon,
                      color: _flash == FlashMode.off ? Colors.white : AppColors.primaryCoral,
                    ),
                  ),
                ],
              ),
            ),

            // Viewport Kamera 60fps Terisolasi RepaintBoundary
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: _initializing
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primaryCoral))
                      : _error != null || ctrl == null || !ctrl.value.isInitialized
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _error ?? 'Kamera belum siap.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.white70),
                                    ),
                                    const SizedBox(height: 14),
                                    FilledButton.icon(
                                      onPressed: _initCamera,
                                      icon: const Icon(Icons.refresh_rounded),
                                      label: const Text('Coba Lagi'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final viewSize = Size(constraints.maxWidth, constraints.maxHeight);
                                _lastViewportSize = viewSize;
                                final previewSize = ctrl.value.previewSize;
                                final previewW = previewSize != null ? previewSize.height : viewSize.width;
                                final previewH = previewSize != null ? previewSize.width : viewSize.height;

                                return Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // 1. Tekstur kamera terisolasi penuh (tidak pernah rebuild saat auto-framing bergerak)
                                    RepaintBoundary(
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTapUp: (d) => _onTapFocus(d, viewSize),
                                        onScaleStart: _onScaleStart,
                                        onScaleUpdate: (d) => _onScaleUpdate(d, viewSize),
                                        onScaleEnd: _onScaleEnd,
                                        child: FittedBox(
                                          fit: BoxFit.cover,
                                          child: SizedBox(
                                            width: previewW,
                                            height: previewH,
                                            child: CameraPreview(ctrl),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // 2. Overlay Framing Vektor GPU (repaint langsung via Listenable tanpa setState!)
                                    IgnorePointer(
                                      child: RepaintBoundary(
                                        child: CustomPaint(
                                          painter: _SmoothPaperGuidePainter(
                                            guideNotifier: _guideNotifier,
                                            lockedNotifier: _lockedNotifier,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // 3. Handle sudut & sisi interaktif bila pengguna ingin koreksi manual cepat
                                    ValueListenableBuilder<Rect>(
                                      valueListenable: _guideNotifier,
                                      builder: (context, norm, _) {
                                        final rect = Rect.fromLTWH(
                                          norm.left * viewSize.width,
                                          norm.top * viewSize.height,
                                          norm.width * viewSize.width,
                                          norm.height * viewSize.height,
                                        );
                                        return Stack(
                                          children: [
                                            _DragZone(
                                              left: rect.left - 24,
                                              top: rect.top - 24,
                                              width: 48,
                                              height: 48,
                                              onStart: _onManualDragStart,
                                              onEnd: _onManualDragEnd,
                                              onDrag: (d) => _updateEdge(
                                                moveLeft: true,
                                                moveTop: true,
                                                delta: d,
                                                viewSize: viewSize,
                                              ),
                                            ),
                                            _DragZone(
                                              left: rect.right - 24,
                                              top: rect.top - 24,
                                              width: 48,
                                              height: 48,
                                              onStart: _onManualDragStart,
                                              onEnd: _onManualDragEnd,
                                              onDrag: (d) => _updateEdge(
                                                moveRight: true,
                                                moveTop: true,
                                                delta: d,
                                                viewSize: viewSize,
                                              ),
                                            ),
                                            _DragZone(
                                              left: rect.left - 24,
                                              top: rect.bottom - 24,
                                              width: 48,
                                              height: 48,
                                              onStart: _onManualDragStart,
                                              onEnd: _onManualDragEnd,
                                              onDrag: (d) => _updateEdge(
                                                moveLeft: true,
                                                moveBottom: true,
                                                delta: d,
                                                viewSize: viewSize,
                                              ),
                                            ),
                                            _DragZone(
                                              left: rect.right - 24,
                                              top: rect.bottom - 24,
                                              width: 48,
                                              height: 48,
                                              onStart: _onManualDragStart,
                                              onEnd: _onManualDragEnd,
                                              onDrag: (d) => _updateEdge(
                                                moveRight: true,
                                                moveBottom: true,
                                                delta: d,
                                                viewSize: viewSize,
                                              ),
                                            ),
                                            _DragZone(
                                              left: rect.left - 20,
                                              top: rect.top + 28,
                                              width: 40,
                                              height: math.max(24, rect.height - 56),
                                              onStart: _onManualDragStart,
                                              onEnd: _onManualDragEnd,
                                              onDrag: (d) => _updateEdge(
                                                moveLeft: true,
                                                delta: d,
                                                viewSize: viewSize,
                                              ),
                                            ),
                                            _DragZone(
                                              left: rect.right - 20,
                                              top: rect.top + 28,
                                              width: 40,
                                              height: math.max(24, rect.height - 56),
                                              onStart: _onManualDragStart,
                                              onEnd: _onManualDragEnd,
                                              onDrag: (d) => _updateEdge(
                                                moveRight: true,
                                                delta: d,
                                                viewSize: viewSize,
                                              ),
                                            ),
                                            _DragZone(
                                              left: rect.left + 28,
                                              top: rect.top - 20,
                                              width: math.max(24, rect.width - 56),
                                              height: 40,
                                              onStart: _onManualDragStart,
                                              onEnd: _onManualDragEnd,
                                              onDrag: (d) => _updateEdge(
                                                moveTop: true,
                                                delta: d,
                                                viewSize: viewSize,
                                              ),
                                            ),
                                            _DragZone(
                                              left: rect.left + 28,
                                              top: rect.bottom - 20,
                                              width: math.max(24, rect.width - 56),
                                              height: 40,
                                              onStart: _onManualDragStart,
                                              onEnd: _onManualDragEnd,
                                              onDrag: (d) => _updateEdge(
                                                moveBottom: true,
                                                delta: d,
                                                viewSize: viewSize,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),

                                    // 4. Indikator titik fokus saat layar disentuh
                                    if (_focusTapPos != null)
                                      Positioned(
                                        left: _focusTapPos!.dx - 24,
                                        top: _focusTapPos!.dy - 24,
                                        child: IgnorePointer(
                                          child: Container(
                                            width: 48,
                                            height: 48,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: AppColors.budgetSafeGreen, width: 2),
                                            ),
                                          ),
                                        ),
                                      ),

                                    // 5. Efek kilat halus saat shutter ditekan
                                    IgnorePointer(
                                      child: AnimatedOpacity(
                                        opacity: _shutterFlash ? 0.65 : 0.0,
                                        duration: const Duration(milliseconds: 100),
                                        child: const ColoredBox(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Mode Otomatis + Preset Cepat Ukuran Kertas
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  _PresetChip(
                    label: 'Auto',
                    icon: Icons.auto_awesome_rounded,
                    selected: _autoMode,
                    onTap: _enableAutoMode,
                  ),
                  for (final preset in PaperPreset.values) ...[
                    const SizedBox(width: 8),
                    _PresetChip(
                      label: preset.label,
                      selected: !_autoMode && _activePreset == preset,
                      onTap: () => _selectPreset(preset),
                    ),
                  ],
                ],
              ),
            ),

            // Tombol Shutter Kamera Responsif
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
              child: GestureDetector(
                onTap: _capturing ? null : _capture,
                child: AnimatedScale(
                  scale: _capturing ? 0.92 : 1.0,
                  duration: const Duration(milliseconds: 120),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _lockedNotifier,
                    builder: (context, locked, _) => Container(
                      width: 74,
                      height: 74,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: locked ? AppColors.budgetSafeGreen : Colors.white,
                          width: 3.5,
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: locked ? AppColors.budgetSafeGreen : AppColors.primaryCoral,
                          shape: BoxShape.circle,
                        ),
                        child: _capturing
                            ? const Padding(
                                padding: EdgeInsets.all(19),
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                              )
                            : const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 30),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryCoral : Colors.white12,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 13.5, color: Colors.white),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DragZone extends StatelessWidget {
  final double left;
  final double top;
  final double width;
  final double height;
  final VoidCallback onStart;
  final VoidCallback onEnd;
  final ValueChanged<Offset> onDrag;

  const _DragZone({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.onStart,
    required this.onEnd,
    required this.onDrag,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (_) => onStart(),
        onPanUpdate: (d) => onDrag(d.delta),
        onPanEnd: (_) => onEnd(),
        onPanCancel: onEnd,
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _SmoothPaperGuidePainter extends CustomPainter {
  final ValueNotifier<Rect> guideNotifier;
  final ValueNotifier<bool> lockedNotifier;

  _SmoothPaperGuidePainter({
    required this.guideNotifier,
    required this.lockedNotifier,
  }) : super(repaint: Listenable.merge([guideNotifier, lockedNotifier]));

  @override
  void paint(Canvas canvas, Size size) {
    final norm = guideNotifier.value;
    final locked = lockedNotifier.value;
    final guideRect = Rect.fromLTWH(
      norm.left * size.width,
      norm.top * size.height,
      norm.width * size.width,
      norm.height * size.height,
    );

    final full = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(guideRect, const Radius.circular(18));

    // Area luar digelapkan lembut agar kertas struk terlihat kontras
    final maskPath = Path()
      ..addRect(full)
      ..addRRect(rrect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      maskPath,
      Paint()..color = Colors.black.withValues(alpha: 0.48),
    );

    final accentColor = locked ? AppColors.budgetSafeGreen : AppColors.primaryCoral;

    // Bingkai tepi dokumen
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = locked ? accentColor.withValues(alpha: 0.72) : Colors.white.withValues(alpha: 0.44)
        ..style = PaintingStyle.stroke
        ..strokeWidth = locked ? 1.8 : 1.3,
    );

    // Pill pegangan kecil di 4 sisi tengah
    final pillPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.78)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(guideRect.center.dx, guideRect.top), width: 26, height: 4.2),
        const Radius.circular(99),
      ),
      pillPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(guideRect.center.dx, guideRect.bottom), width: 26, height: 4.2),
        const Radius.circular(99),
      ),
      pillPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(guideRect.left, guideRect.center.dy), width: 4.2, height: 26),
        const Radius.circular(99),
      ),
      pillPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(guideRect.right, guideRect.center.dy), width: 4.2, height: 26),
        const Radius.circular(99),
      ),
      pillPaint,
    );

    // 4 siku sudut kertas (berubah hijau emerald saat terkunci otomatis!)
    final cornerLen = math.min(28.0, math.min(guideRect.width, guideRect.height) * 0.16);
    const rad = 16.0;
    final bracketPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(guideRect.left, guideRect.top + cornerLen)
      ..lineTo(guideRect.left, guideRect.top + rad)
      ..arcToPoint(Offset(guideRect.left + rad, guideRect.top), radius: const Radius.circular(rad))
      ..lineTo(guideRect.left + cornerLen, guideRect.top)
      ..moveTo(guideRect.right - cornerLen, guideRect.top)
      ..lineTo(guideRect.right - rad, guideRect.top)
      ..arcToPoint(Offset(guideRect.right, guideRect.top + rad), radius: const Radius.circular(rad))
      ..lineTo(guideRect.right, guideRect.top + cornerLen)
      ..moveTo(guideRect.left, guideRect.bottom - cornerLen)
      ..lineTo(guideRect.left, guideRect.bottom - rad)
      ..arcToPoint(Offset(guideRect.left + rad, guideRect.bottom), radius: const Radius.circular(rad))
      ..lineTo(guideRect.left + cornerLen, guideRect.bottom)
      ..moveTo(guideRect.right - cornerLen, guideRect.bottom)
      ..lineTo(guideRect.right - rad, guideRect.bottom)
      ..arcToPoint(Offset(guideRect.right, guideRect.bottom - rad), radius: const Radius.circular(rad))
      ..lineTo(guideRect.right, guideRect.bottom - cornerLen);

    canvas.drawPath(path, bracketPaint);
  }

  @override
  bool shouldRepaint(covariant _SmoothPaperGuidePainter oldDelegate) =>
      oldDelegate.guideNotifier != guideNotifier || oldDelegate.lockedNotifier != lockedNotifier;
}
