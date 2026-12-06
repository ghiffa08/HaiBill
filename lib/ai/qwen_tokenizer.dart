import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Byte-Level BPE Tokenizer kompatibel dengan `Qwen2.5-0.5B-Instruct` (`tokenizer.json`).
class QwenTokenizer {
  static const int endoOfTextId = 151643; // <|endoftext|>
  static const int imStartId = 151644; // <|im_start|>
  static const int imEndId = 151645; // <|im_end|>

  static final RegExp _preTokenizeRegex = RegExp(
    r"(?:'s|'t|'re|'ve|'m|'ll|'d)|[^\r\n\p{L}\p{N}]?\p{L}+|\p{N}| ?[^\s\p{L}\p{N}]+[\r\n]*|\s*[\r\n]+|\s+(?!\S)|\s+",
    unicode: true,
    caseSensitive: false,
  );

  final Map<String, int> _encoder;
  final Map<int, String> _decoder;
  final Map<String, int> _bpeRanks;
  final Map<String, int> _specialTokens;
  final Map<int, String> _specialDecoder;
  final RegExp? _specialSplitRegex;
  final Map<int, String> _byteToUnicode;
  final Map<String, int> _unicodeToByte;
  final Map<String, List<String>> _bpeCache = {};

  QwenTokenizer._({
    required Map<String, int> encoder,
    required Map<int, String> decoder,
    required Map<String, int> bpeRanks,
    required Map<String, int> specialTokens,
    required Map<int, String> specialDecoder,
  })  : _encoder = encoder,
        _decoder = decoder,
        _bpeRanks = bpeRanks,
        _specialTokens = specialTokens,
        _specialDecoder = specialDecoder,
        _specialSplitRegex = specialTokens.isEmpty
            ? null
            : RegExp(
                (specialTokens.keys.toList()..sort((a, b) => b.length.compareTo(a.length)))
                    .map(RegExp.escape)
                    .join('|'),
              ),
        _byteToUnicode = _buildByteToUnicode(),
        _unicodeToByte = {
          for (final e in _buildByteToUnicode().entries) e.value: e.key,
        };

  static Future<QwenTokenizer> fromFile(String tokenizerJsonPath) async {
    final raw = await File(tokenizerJsonPath).readAsString();
    return fromJsonString(raw);
  }

  static QwenTokenizer fromJsonString(String rawJson) {
    final root = jsonDecode(rawJson) as Map<String, dynamic>;
    final model = root['model'] as Map<String, dynamic>;
    final vocabRaw = model['vocab'] as Map<String, dynamic>;

    final encoder = <String, int>{};
    final decoder = <int, String>{};
    vocabRaw.forEach((k, v) {
      final id = (v as num).toInt();
      encoder[k] = id;
      decoder[id] = k;
    });

    final mergesRaw = model['merges'] as List<dynamic>? ?? const [];
    final bpeRanks = <String, int>{};
    for (var i = 0; i < mergesRaw.length; i++) {
      final entry = mergesRaw[i];
      if (entry is String) {
        bpeRanks[entry] = i;
      } else if (entry is List && entry.length >= 2) {
        bpeRanks['${entry[0]} ${entry[1]}'] = i;
      }
    }

    final specialTokens = <String, int>{};
    final specialDecoder = <int, String>{};
    final addedRaw = root['added_tokens'] as List<dynamic>? ?? const [];
    for (final item in addedRaw) {
      if (item is! Map<String, dynamic>) continue;
      final content = item['content'] as String?;
      final id = (item['id'] as num?)?.toInt();
      if (content != null && id != null) {
        specialTokens[content] = id;
        specialDecoder[id] = content;
        decoder.putIfAbsent(id, () => content);
      }
    }

    // Pastikan token ChatML inti selalu terdaftar
    specialTokens.putIfAbsent('<|endoftext|>', () => endoOfTextId);
    specialTokens.putIfAbsent('<|im_start|>', () => imStartId);
    specialTokens.putIfAbsent('<|im_end|>', () => imEndId);
    specialDecoder.putIfAbsent(endoOfTextId, () => '<|endoftext|>');
    specialDecoder.putIfAbsent(imStartId, () => '<|im_start|>');
    specialDecoder.putIfAbsent(imEndId, () => '<|im_end|>');

    return QwenTokenizer._(
      encoder: encoder,
      decoder: decoder,
      bpeRanks: bpeRanks,
      specialTokens: specialTokens,
      specialDecoder: specialDecoder,
    );
  }

  /// Menyusun prompt ChatML standar Qwen2.5-Instruct.
  String formatChatMl({
    required String systemPrompt,
    required String userPrompt,
  }) {
    return '<|im_start|>system\n$systemPrompt<|im_end|>\n'
        '<|im_start|>user\n$userPrompt<|im_end|>\n'
        '<|im_start|>assistant\n';
  }

  /// Mengodekan prompt ChatML secara aman (teks user tidak dapat menginjeksi token spesial).
  List<int> encodeChatMl({
    required String systemPrompt,
    required String userPrompt,
  }) {
    final ids = <int>[];
    ids.add(imStartId);
    _encodeSegment('system\n$systemPrompt', ids);
    ids.add(imEndId);
    _encodeSegment('\n', ids);
    ids.add(imStartId);
    _encodeSegment('user\n$userPrompt', ids);
    ids.add(imEndId);
    _encodeSegment('\n', ids);
    ids.add(imStartId);
    _encodeSegment('assistant\n', ids);
    return ids;
  }

  List<int> encode(String text) {
    if (text.isEmpty) return const [];
    final safeText = _sanitizeUtf16(text);
    final ids = <int>[];
    final splitRegex = _specialSplitRegex;
    if (splitRegex == null) {
      _encodeSegment(safeText, ids);
      return ids;
    }

    var cursor = 0;
    for (final m in splitRegex.allMatches(safeText)) {
      if (m.start > cursor) {
        _encodeSegment(safeText.substring(cursor, m.start), ids);
      }
      final special = m.group(0)!;
      final specialId = _specialTokens[special];
      if (specialId != null) {
        ids.add(specialId);
      }
      cursor = m.end;
    }
    if (cursor < safeText.length) {
      _encodeSegment(safeText.substring(cursor), ids);
    }
    return ids;
  }

  void _encodeSegment(String segment, List<int> outIds) {
    final clean = _sanitizeUtf16(segment);
    for (final match in _preTokenizeRegex.allMatches(clean)) {
      final tokenStr = match.group(0)!;
      final bytes = utf8.encode(tokenStr);
      final buf = StringBuffer();
      for (final b in bytes) {
        buf.write(_byteToUnicode[b]);
      }
      final byteEncoded = buf.toString();
      for (final bpeToken in _bpe(byteEncoded)) {
        final id = _encoder[bpeToken];
        if (id != null) outIds.add(id);
      }
    }
  }

  /// Mengganti lone UTF-16 surrogate (misal akibat pemotongan emoji) dengan U+FFFD
  /// agar `utf8.encode` tidak pernah melempar `FormatException`.
  static String _sanitizeUtf16(String input) {
    var hasLone = false;
    final len = input.length;
    for (var i = 0; i < len; i++) {
      final cu = input.codeUnitAt(i);
      if (cu >= 0xD800 && cu <= 0xDBFF) {
        if (i + 1 >= len || input.codeUnitAt(i + 1) < 0xDC00 || input.codeUnitAt(i + 1) > 0xDFFF) {
          hasLone = true;
          break;
        }
        i++;
      } else if (cu >= 0xDC00 && cu <= 0xDFFF) {
        hasLone = true;
        break;
      }
    }
    if (!hasLone) return input;

    final sb = StringBuffer();
    for (var i = 0; i < len; i++) {
      final cu = input.codeUnitAt(i);
      if (cu >= 0xD800 && cu <= 0xDBFF) {
        if (i + 1 < len) {
          final next = input.codeUnitAt(i + 1);
          if (next >= 0xDC00 && next <= 0xDFFF) {
            sb.writeCharCode(cu);
            sb.writeCharCode(next);
            i++;
            continue;
          }
        }
        sb.writeCharCode(0xFFFD);
      } else if (cu >= 0xDC00 && cu <= 0xDFFF) {
        sb.writeCharCode(0xFFFD);
      } else {
        sb.writeCharCode(cu);
      }
    }
    return sb.toString();
  }

  String decode(List<int> ids, {bool skipSpecialTokens = true}) {
    if (ids.isEmpty) return '';
    final bytes = <int>[];
    final out = StringBuffer();

    void flushBytes() {
      if (bytes.isEmpty) return;
      out.write(utf8.decode(Uint8List.fromList(bytes), allowMalformed: true));
      bytes.clear();
    }

    for (final id in ids) {
      final special = _specialDecoder[id];
      if (special != null) {
        if (!skipSpecialTokens) {
          flushBytes();
          out.write(special);
        }
        continue;
      }
      final piece = _decoder[id];
      if (piece == null) continue;
      for (var i = 0; i < piece.length; i++) {
        final ch = piece[i];
        final b = _unicodeToByte[ch];
        if (b != null) {
          bytes.add(b);
        } else {
          flushBytes();
          out.write(ch);
        }
      }
    }
    flushBytes();
    return out.toString();
  }

  List<String> _bpe(String token) {
    final cached = _bpeCache[token];
    if (cached != null) return cached;

    if (token.length <= 1) {
      final single = [token];
      _bpeCache[token] = single;
      return single;
    }

    var word = [for (var i = 0; i < token.length; i++) token[i]];

    while (word.length > 1) {
      String? bestFirst;
      String? bestSecond;
      var bestRank = 0x7fffffff;

      for (var i = 0; i < word.length - 1; i++) {
        final key = '${word[i]} ${word[i + 1]}';
        final rank = _bpeRanks[key];
        if (rank != null && rank < bestRank) {
          bestRank = rank;
          bestFirst = word[i];
          bestSecond = word[i + 1];
        }
      }

      if (bestFirst == null || bestSecond == null) break;

      final merged = <String>[];
      var i = 0;
      while (i < word.length) {
        if (i < word.length - 1 && word[i] == bestFirst && word[i + 1] == bestSecond) {
          merged.add('$bestFirst$bestSecond');
          i += 2;
        } else {
          merged.add(word[i]);
          i += 1;
        }
      }
      word = merged;
    }

    if (_bpeCache.length > 8192) _bpeCache.clear();
    _bpeCache[token] = word;
    return word;
  }

  static Map<int, String> _buildByteToUnicode() {
    final bs = <int>[
      for (var i = 33; i <= 126; i++) i,
      for (var i = 161; i <= 172; i++) i,
      for (var i = 174; i <= 255; i++) i,
    ];
    final cs = List<int>.from(bs);
    var n = 0;
    for (var b = 0; b < 256; b++) {
      if (!bs.contains(b)) {
        bs.add(b);
        cs.add(256 + n);
        n++;
      }
    }
    return {
      for (var i = 0; i < bs.length; i++) bs[i]: String.fromCharCode(cs[i]),
    };
  }
}
