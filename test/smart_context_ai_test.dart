import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_app/ai/ai_model_manager.dart';
import 'package:receipt_app/ai/qwen_tokenizer.dart';
import 'package:receipt_app/ai/smart_context_extractor.dart';
import 'package:receipt_app/data/database.dart';
import 'package:receipt_app/receipt/date_normalizer.dart';

void main() {
  group('QwenTokenizer (Byte-Level BPE & ChatML)', () {
    late QwenTokenizer tokenizer;

    setUpAll(() {
      final miniTokenizer = jsonEncode({
        'added_tokens': [
          {'id': 151643, 'content': '<|endoftext|>', 'special': true},
          {'id': 151644, 'content': '<|im_start|>', 'special': true},
          {'id': 151645, 'content': '<|im_end|>', 'special': true},
        ],
        'model': {
          'type': 'BPE',
          'vocab': {
            'a': 0,
            'b': 1,
            'c': 2,
            'ab': 3,
            'Ġ': 4,
            'N': 5,
            'T': 6,
            r'$': 7,
            'ĠNT': 8,
            '1': 9,
            '0': 10,
            's': 11,
            'y': 12,
            't': 13,
            'e': 14,
            'm': 15,
            'Ċ': 16,
          },
          'merges': [
            'a b',
            'Ġ N',
            'ĠN T',
          ],
        },
      });
      tokenizer = QwenTokenizer.fromJsonString(miniTokenizer);
    });

    test('mengodekan token spesial ChatML dengan ID Qwen2.5 yang tepat', () {
      final prompt = tokenizer.formatChatMl(systemPrompt: 'sys', userPrompt: 'ab');
      final ids = tokenizer.encode(prompt);
      expect(ids.first, QwenTokenizer.imStartId);
      expect(ids.where((id) => id == QwenTokenizer.imStartId).length, 3);
      expect(ids.where((id) => id == QwenTokenizer.imEndId).length, 2);
    });

    test('BPE merge menggabungkan pasangan terurut dan decode mengembalikan teks asli', () {
      final ids = tokenizer.encode('ab NT10');
      expect(ids, contains(3));
      expect(ids, contains(8));
      expect(tokenizer.decode(ids), 'ab NT10');
    });
  });

  group('SmartContextExtractor (LLM Early-Stop, Dynamic Context & Clean Items)', () {
    test('hasCompleteJsonObject hanya true saat kurung kurawal penutup seimbang', () {
      expect(SmartContextExtractor.hasCompleteJsonObject('{"doc_type": "transfer"'), isFalse);
      expect(
        SmartContextExtractor.hasCompleteJsonObject('{"note": "tutup } di dalam string"'),
        isFalse,
      );
      expect(
        SmartContextExtractor.hasCompleteJsonObject('{"doc_type": "transfer", "amount_twd": 250}'),
        isTrue,
      );
    });

    test('parseStrictJsonContext mengenali bukti transfer & otomatis mengosongkan items', () {
      const llmReply = '''```json
{
  "doc_type": "transfer",
  "merchant": "Budi Santoso (CTBC)",
  "amount_twd": 1500,
  "date": "2026-12-05",
  "category": "Tagihan & Kos",
  "payment_method": "Transfer Bank",
  "note": "Patungan bayar listrik & wifi kos",
  "items": [{"name": "電子發票證明聯", "price": 1500}]
}
```''';

      final res = SmartContextExtractor.parseStrictJsonContext(llmReply, inferenceMs: 920);
      expect(res, isNotNull);
      expect(res!.docType, SmartDocType.transfer);
      expect(res.docTypeLabel, 'Bukti Transfer');
      expect(res.merchant, 'Budi Santoso (CTBC)');
      expect(res.amountTwd, 1500);
      expect(res.date, DateTime(2026, 12, 5));
      expect(res.category, 'Tagihan & Kos');
      expect(res.paymentMethod, 'Transfer Bank');
      expect(res.note, 'Patungan bayar listrik & wifi kos');
      expect(res.items, isEmpty);
    });

    test('parseStrictJsonContext mengenali riwayat YouBike / transit dari output LLM', () {
      const llmReply = '{"doc_type":"transit","merchant":"YouBike 2.0","amount_twd":10,"date":"2026-12-05","category":"Transport & MRT","payment_method":"EasyCard / iPASS","note":"18 menit dari Stasiun Gongguan","items":[]}';
      final res = SmartContextExtractor.parseStrictJsonContext(llmReply);
      expect(res, isNotNull);
      expect(res!.docType, SmartDocType.transit);
      expect(res.docTypeLabel, 'Riwayat YouBike / Transit');
      expect(res.merchant, 'YouBike 2.0');
      expect(res.amountTwd, 10);
      expect(res.category, 'Transport & MRT');
      expect(res.items, isEmpty);
    });

    test('parseStrictJsonContext mengekstrak item belanja bersih & menolak judul/nomor seri', () {
      const llmReply = '''
{
  "doc_type": "receipt",
  "merchant": "7-ELEVEN",
  "amount_twd": "NT\$ 125",
  "date": "2026-12-06",
  "category": "Makan & Minum",
  "payment_method": "EasyCard / iPASS",
  "note": "Kopi & Onigiri",
  "items": [
    {"name": "電子發票證明聯", "qty": 1, "price": 0},
    {"name": "AB-12345678", "qty": 1, "price": 0},
    {"name": "Kopi Latte Es", "qty": 1, "price": 55},
    {"name": "Onigiri Salmon", "qty": 2, "price": 70}
  ]
}''';
      final res = SmartContextExtractor.parseStrictJsonContext(llmReply);
      expect(res, isNotNull);
      expect(res!.docType, SmartDocType.receipt);
      expect(res.docTypeLabel, 'Struk Belanja');
      expect(res.amountTwd, 125);
      expect(res.items.length, 2);
      expect(res.items[0].name, 'Kopi Latte Es');
      expect(res.items[0].price, 55);
      expect(res.items[1].name, 'Onigiri Salmon');
      expect(res.items[1].qty, 2);
      expect(res.items[1].price, 70);
    });
  });

  group('Database Multi-Transaction Integrity (Same Merchant)', () {
    test('insertNewExpense dari toko yang sama tidak pernah saling menimpa harga/data', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final cats = await db.allCategories();
      final accs = await db.watchAccounts().first;
      final catId = cats.first.id;
      final accId = accs.first.id;
      final baseDay = DateTime(2026, 12, 6, 10, 0);

      final id1 = await db.insertNewExpense(ExpensesCompanion.insert(
        amountCents: 6500,
        date: baseDay,
        merchant: const Value('7-ELEVEN (統一超商)'),
        categoryId: catId,
        accountId: accId,
      ));
      final id2 = await db.insertNewExpense(ExpensesCompanion.insert(
        amountCents: 12000,
        date: baseDay.add(const Duration(seconds: 5)),
        merchant: const Value('7-ELEVEN (統一超商)'),
        categoryId: catId,
        accountId: accId,
      ));
      final id3 = await db.insertNewExpense(ExpensesCompanion.insert(
        amountCents: 21600,
        date: baseDay.add(const Duration(seconds: 12)),
        merchant: const Value('7-ELEVEN (統一超商)'),
        categoryId: catId,
        accountId: accId,
      ));

      expect({id1, id2, id3}.length, 3);
      final monthRows = await db.watchExpenses(DateTime(2026, 12), DateTime(2027, 1)).first;
      expect(monthRows.length, 3);
      final totalCents = monthRows.fold<int>(0, (s, e) => s + e.expense.amountCents);
      expect(totalCents, 6500 + 12000 + 21600);

      // Update hanya 1 transaksi spesifik tidak mengubah 2 transaksi lainnya dari toko yang sama
      await db.updateExistingExpense(
        id2,
        const ExpensesCompanion(amountCents: Value(13500)),
      );
      final afterUpdate = await db.watchExpenses(DateTime(2026, 12), DateTime(2027, 1)).first;
      expect(afterUpdate.length, 3);
      expect(
        afterUpdate.map((e) => e.expense.amountCents).toSet(),
        {6500, 13500, 21600},
      );
    });

    test('normalizeReceiptDate menolak kode cabang 002-02-15 agar tidak melompat ke tahun 2002', () {
      expect(normalizeReceiptDate('002-02-15', now: DateTime(2026, 12, 6)), isNull);
      expect(normalizeReceiptDate('115/12/05', now: DateTime(2026, 12, 6)), DateTime(2026, 12, 5));
    });
  });

  group('AiModelManager initial state', () {
    test('memiliki state awal bersih tanpa APK bloat', () {
      final manager = AiModelManager();
      expect(manager.isReady, isFalse);
      expect(manager.isDownloading, isFalse);
      expect(manager.progress, 0.0);
      expect(manager.errorMessage, isNull);
      expect(manager.modelSizeLabel, isNotEmpty);
      manager.dispose();
    });
  });
}
