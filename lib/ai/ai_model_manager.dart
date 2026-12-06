import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Spesifikasi berkas model Qwen2.5-0.5B-Instruct (ONNX INT4) dari Hugging Face.
class _ModelArtifact {
  final String fileName;
  final String url;
  final int expectedMinBytes;

  const _ModelArtifact({
    required this.fileName,
    required this.url,
    required this.expectedMinBytes,
  });
}

bool _validateJsonFileInIsolate(String path) {
  try {
    final raw = File(path).readAsStringSync();
    jsonDecode(raw);
    return true;
  } catch (_) {
    return false;
  }
}

/// Mengelola pengunduhan on-demand, verifikasi integritas, dan cache lokal
/// model `Qwen2.5-0.5B-Instruct` (ONNX INT4 `model_q4f16.onnx`) di direktori
/// Application Support sehingga ukuran APK tetap ramping (zero APK bloat).
class AiModelManager extends ChangeNotifier {
  static const String modelFolderName = 'qwen2.5-0.5b-instruct-onnx';
  static const String _repoBaseUrl =
      'https://huggingface.co/onnx-community/Qwen2.5-0.5B-Instruct-ONNX/resolve/main/';
  static const Duration _ioTimeout = Duration(seconds: 30);

  static const List<_ModelArtifact> _artifacts = [
    _ModelArtifact(
      fileName: 'model_q4f16.onnx',
      url: '${_repoBaseUrl}onnx/model_q4f16.onnx',
      expectedMinBytes: 430 * 1024 * 1024, // ~460.6 MB INT4
    ),
    _ModelArtifact(
      fileName: 'tokenizer.json',
      url: '${_repoBaseUrl}tokenizer.json',
      expectedMinBytes: 5 * 1024 * 1024, // ~7.0 MB
    ),
    _ModelArtifact(
      fileName: 'config.json',
      url: '${_repoBaseUrl}config.json',
      expectedMinBytes: 200,
    ),
  ];

  final ValueNotifier<double> progressNotifier = ValueNotifier<double>(0.0);
  final StreamController<double> _progressController = StreamController<double>.broadcast();

  bool _isReady = false;
  bool _isDownloading = false;
  bool _cancelRequested = false;
  String? _errorMessage;
  int _cachedBytes = 0;
  int _downloadedBytesNow = 0;
  int _expectedTotalBytes = 0;
  String? _modelDirPath;
  HttpClient? _activeClient;
  Future<bool>? _activeDownloadFuture;

  bool get isReady => _isReady;
  bool get isDownloading => _isDownloading;
  double get progress => progressNotifier.value;
  Stream<double> get progressStream => _progressController.stream;
  String? get errorMessage => _errorMessage;

  String get modelSizeLabel {
    if (_cachedBytes > 0) {
      final mb = _cachedBytes / (1024 * 1024);
      return mb >= 1024 ? '${(mb / 1024).toStringAsFixed(2)} GB' : '${mb.toStringAsFixed(0)} MB';
    }
    return '~468 MB (INT4)';
  }

  String get downloadProgressLabel {
    final pct = (progress * 100).round();
    if (_expectedTotalBytes > 0 && _downloadedBytesNow > 0) {
      final curMb = (_downloadedBytesNow / (1024 * 1024)).toStringAsFixed(0);
      final totMb = (_expectedTotalBytes / (1024 * 1024)).toStringAsFixed(0);
      return '$curMb / $totMb MB ($pct%)';
    }
    return '$pct%';
  }

  Future<Directory> _resolveModelDir() async {
    if (_modelDirPath != null) return Directory(_modelDirPath!);
    final supportDir = await getApplicationSupportDirectory();
    final dir = Directory(p.join(supportDir.path, 'models', modelFolderName));
    _modelDirPath = dir.path;
    return dir;
  }

  Future<String?> get modelPath async {
    final dir = await _resolveModelDir();
    final minBytes = _artifacts.first.expectedMinBytes;
    for (final name in const ['model_q4f16.onnx', 'model_q4.onnx']) {
      final file = File(p.join(dir.path, name));
      if (await file.exists() && await file.length() >= minBytes) {
        return file.path;
      }
    }
    return null;
  }

  Future<String?> get tokenizerPath async {
    final dir = await _resolveModelDir();
    final file = File(p.join(dir.path, 'tokenizer.json'));
    return await file.exists() ? file.path : null;
  }

  /// Memeriksa status cache model lokal saat startup atau sebelum inferensi.
  Future<bool> checkAvailability() async {
    try {
      final dir = await _resolveModelDir();
      final ok = await _verifyAllArtifacts(dir);
      _isReady = ok;
      if (ok) {
        _cachedBytes = await _totalSizeBytes(dir);
        _setProgress(1.0);
      } else if (!_isDownloading) {
        _cachedBytes = 0;
        _setProgress(0.0);
      }
      notifyListeners();
      return ok;
    } catch (_) {
      _isReady = false;
      _errorMessage = 'Gagal memeriksa status model AI.';
      notifyListeners();
      return false;
    }
  }

  /// Mengunduh berkas model Qwen2.5-0.5B-Instruct (ONNX INT4) secara streaming
  /// dengan progress real-time, timeout jaringan, dan penulisan atomik (`.tmp` -> rename).
  Future<bool> downloadModel() {
    if (_isDownloading && _activeDownloadFuture != null) {
      return _activeDownloadFuture!;
    }
    final fut = _runDownload();
    _activeDownloadFuture = fut;
    return fut;
  }

  Future<bool> _runDownload() async {
    _isDownloading = true;
    _cancelRequested = false;
    _errorMessage = null;
    _downloadedBytesNow = 0;
    _expectedTotalBytes = 0;
    _setProgress(0.0);
    notifyListeners();

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 25)
      ..idleTimeout = const Duration(seconds: 25);
    _activeClient = client;

    try {
      final dir = await _resolveModelDir();
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final sizes = <int>[];
      for (final art in _artifacts) {
        if (_cancelRequested) throw StateError('Unduhan dibatalkan.');
        final len = await _fetchContentLength(client, art.url);
        sizes.add(len ?? art.expectedMinBytes);
      }
      final totalExpected = sizes.fold<int>(0, (s, v) => s + v);
      _expectedTotalBytes = totalExpected;
      var downloadedSoFar = 0;

      for (var i = 0; i < _artifacts.length; i++) {
        if (_cancelRequested) {
          throw StateError('Unduhan dibatalkan.');
        }
        final art = _artifacts[i];
        final destFile = File(p.join(dir.path, art.fileName));

        if (await _isSingleArtifactValid(destFile, art)) {
          downloadedSoFar += await destFile.length();
          _downloadedBytesNow = downloadedSoFar;
          _setProgress((downloadedSoFar / totalExpected).clamp(0.0, 0.99));
          notifyListeners();
          continue;
        }

        final tempFile = File('${destFile.path}.tmp');
        if (await tempFile.exists()) {
          try {
            await tempFile.delete();
          } catch (_) {}
        }

        final request = await client.getUrl(Uri.parse(art.url)).timeout(_ioTimeout);
        request.headers.set(HttpHeaders.userAgentHeader, 'HaiBill/1.0');
        final response = await request.close().timeout(_ioTimeout);
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw HttpException('HTTP ${response.statusCode} saat mengunduh ${art.fileName}');
        }

        final expectedLen = response.contentLength > 0 ? response.contentLength : sizes[i];
        final sink = tempFile.openWrite();
        var fileBytes = 0;
        var lastNotifyMs = 0;
        final sw = Stopwatch()..start();

        try {
          await for (final chunk in response.timeout(_ioTimeout)) {
            if (_cancelRequested) {
              throw StateError('Unduhan dibatalkan.');
            }
            sink.add(chunk);
            fileBytes += chunk.length;
            final totalNow = downloadedSoFar + fileBytes;
            _downloadedBytesNow = totalNow;
            if (totalExpected > 0) {
              _setProgress((totalNow / totalExpected).clamp(0.0, 0.99));
            }
            if (sw.elapsedMilliseconds - lastNotifyMs >= 150) {
              lastNotifyMs = sw.elapsedMilliseconds;
              notifyListeners();
            }
          }
          await sink.flush();
          await sink.close();
        } catch (e) {
          try {
            await sink.close();
          } catch (_) {}
          try {
            if (await tempFile.exists()) await tempFile.delete();
          } catch (_) {}
          rethrow;
        }

        if (fileBytes < art.expectedMinBytes ||
            (response.contentLength > 0 && fileBytes != response.contentLength)) {
          try {
            if (await tempFile.exists()) await tempFile.delete();
          } catch (_) {}
          throw FormatException(
            'Berkas ${art.fileName} tidak lengkap ($fileBytes / $expectedLen bytes).',
          );
        }

        if (art.fileName.endsWith('.json')) {
          final jsonOk = await Isolate.run(() => _validateJsonFileInIsolate(tempFile.path));
          if (!jsonOk) {
            try {
              if (await tempFile.exists()) await tempFile.delete();
            } catch (_) {}
            throw FormatException('Berkas ${art.fileName} rusak (bukan JSON valid).');
          }
        }

        if (await destFile.exists()) {
          await destFile.delete();
        }
        await tempFile.rename(destFile.path);
        downloadedSoFar += fileBytes;
        _downloadedBytesNow = downloadedSoFar;
      }

      // Cukup verifikasi ukuran akhir karena JSON baru saja divalidasi di atas
      final hasModel = await modelPath != null;
      if (!hasModel) {
        throw const FormatException('Verifikasi integritas model gagal setelah unduhan.');
      }

      _cachedBytes = await _totalSizeBytes(dir);
      _isReady = true;
      _errorMessage = null;
      _setProgress(1.0);
      return true;
    } catch (_) {
      _isReady = false;
      // Jangan tampilkan pesan error merah apabila pengguna sendiri yang membatalkan
      _errorMessage = _cancelRequested ? null : 'Unduhan terhenti. Cek koneksi internet lalu coba lagi.';
      _setProgress(0.0);
      return false;
    } finally {
      _activeClient = null;
      client.close(force: true);
      _isDownloading = false;
      _activeDownloadFuture = null;
      notifyListeners();
    }
  }

  /// Membatalkan unduhan yang sedang berjalan.
  void cancelDownload() {
    if (!_isDownloading) return;
    _cancelRequested = true;
    _activeClient?.close(force: true);
  }

  /// Menghapus seluruh cache model LLM lokal secara aman setelah unduhan/file ditutup.
  Future<void> deleteCache() async {
    if (_isDownloading) {
      cancelDownload();
      try {
        await _activeDownloadFuture;
      } catch (_) {}
    }
    try {
      final dir = await _resolveModelDir();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
      _isReady = false;
      _cachedBytes = 0;
      _downloadedBytesNow = 0;
      _expectedTotalBytes = 0;
      _errorMessage = null;
      _setProgress(0.0);
    } catch (_) {
      _errorMessage = 'Gagal menghapus model AI. Coba lagi nanti.';
    } finally {
      notifyListeners();
    }
  }

  Future<int?> _fetchContentLength(HttpClient client, String url) async {
    try {
      final req = await client.headUrl(Uri.parse(url)).timeout(const Duration(seconds: 12));
      req.headers.set(HttpHeaders.userAgentHeader, 'HaiBill/1.0');
      final res = await req.close().timeout(const Duration(seconds: 12));
      await res.drain<void>().timeout(const Duration(seconds: 10));
      return res.contentLength > 0 ? res.contentLength : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _isSingleArtifactValid(File file, _ModelArtifact art) async {
    if (!await file.exists()) return false;
    final len = await file.length();
    if (len < art.expectedMinBytes) return false;
    if (art.fileName.endsWith('.json')) {
      final path = file.path;
      return Isolate.run(() => _validateJsonFileInIsolate(path));
    }
    return true;
  }

  Future<bool> _verifyAllArtifacts(Directory dir) async {
    if (!await dir.exists()) return false;
    final hasModel = await modelPath != null;
    if (!hasModel) return false;
    for (final art in _artifacts.skip(1)) {
      final file = File(p.join(dir.path, art.fileName));
      if (!await _isSingleArtifactValid(file, art)) return false;
    }
    return true;
  }

  Future<int> _totalSizeBytes(Directory dir) async {
    var total = 0;
    if (!await dir.exists()) return 0;
    await for (final entity in dir.list()) {
      if (entity is File && !entity.path.endsWith('.tmp')) {
        total += await entity.length();
      }
    }
    return total;
  }

  void _setProgress(double value) {
    final clamped = value.clamp(0.0, 1.0);
    progressNotifier.value = clamped;
    if (!_progressController.isClosed) {
      _progressController.add(clamped);
    }
  }

  @override
  void dispose() {
    cancelDownload();
    progressNotifier.dispose();
    _progressController.close();
    super.dispose();
  }
}
