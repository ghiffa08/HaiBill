import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../security/vault.dart';

/// Foto struk terenkripsi di folder `documents/receipts`.
/// Setiap penyimpanan memakai timestamp mikrodetik + counter monotonik + suffix acak
/// agar penyimpanan beruntun dari toko yang sama tidak pernah saling menimpa file.
class ReceiptPhotos {
  static int _seq = 0;
  static final Random _rng = Random.secure();

  final Future<DataKey> _key;
  final Future<Directory> Function() _baseDir;
  ReceiptPhotos(this._key, {Future<Directory> Function()? baseDir})
      : _baseDir = baseDir ?? getApplicationDocumentsDirectory;

  Future<PhotoCipher>? _cipher;
  Future<PhotoCipher> get cipher => _cipher ??= _key.then(PhotoCipher.new);

  Future<Directory> directory() async => Directory(p.join((await _baseDir()).path, 'receipts'));

  /// Menyimpan foto baru secara unik dan mengembalikan path absolutnya.
  Future<String> save(Uint8List jpeg) async {
    final dir = await directory();
    await dir.create(recursive: true);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final nonce = _rng.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final path = p.join(dir.path, 'scontrino_${stamp}_${_seq++}_$nonce.jpg');
    await (await cipher).writeFile(path, jpeg);
    return path;
  }

  /// Membaca & mendekripsi foto struk; mengembalikan null jika tidak ditemukan.
  Future<Uint8List?> read(String path) async {
    try {
      return await (await cipher).readFile(path);
    } on FileSystemException {
      return null;
    }
  }

  /// Mengenkripsi foto lama yang belum terenkripsi.
  Future<int> encryptLeftovers() async => (await cipher).encryptFolder(await directory());
}
