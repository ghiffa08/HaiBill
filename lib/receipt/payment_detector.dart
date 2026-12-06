import '../data/database.dart';
import 'categorizer.dart';

enum TaiwanPaymentMethod { cash, transitCard, eWallet, creditCard, unknown }

/// Deteksi detail metode pembayaran Taiwan (Tunai, 悠遊卡/一卡通, LINE Pay/街口, Kartu Kredit).
/// Memisahkan kata kunci pembayaran tunai eksplisit dari baris kembalian generik (`找零: 0` / `實收`)
/// yang sering tetap dicetak oleh minimarket Taiwan meski dibayar dengan EasyCard atau LINE Pay.
TaiwanPaymentMethod detectTaiwanPaymentMethod(String ocrText) {
  final t = ' ${normalizeText(ocrText)} ';
  final compact = t.replaceAll(' ', '');
  const transit = ['悠遊卡', '一卡通', 'EASYCARD', 'IPASS', 'ICASH', 'YOUBIKE', 'UBIKE'];
  const eWallet = ['LINEPAY', '街口支付', '街口', 'JKOPAY', '全支付', 'PXPAY', 'TAIWANPAY', '台灣PAY'];
  const credit = [
    '信用卡', 'PAGAMENTO ELETTRONICO', 'CARTA DI CREDITO', 'CARTA DI DEBITO', 'BANCOMAT', 'PAGOBANCOMAT',
    'VISA', 'MASTERCARD', 'MAESTRO', 'AMEX', 'CREDIT CARD', 'DEBIT CARD', 'CONTACTLESS', 'APPLE PAY', 'GOOGLE PAY',
  ];
  const explicitCash = ['現金', '付現', 'CONTANTI', 'CONTANTE', 'PAGAMENTO CONTANTE', 'CASH', 'TUNAI'];
  const changeOrReceived = ['找零', '找錢', '找贖', '實收', 'RESTO'];

  final isTransit = transit.any((k) => compact.contains(k));
  final isWallet = eWallet.any((k) => compact.contains(k));
  final isCredit = credit.any((k) => t.contains(k) || compact.contains(k.replaceAll(' ', '')));
  final isExplicitCash = explicitCash.any((k) => t.contains(k) || compact.contains(k));
  final hasChangeHint = changeOrReceived.any((k) => t.contains(k) || compact.contains(k));

  if (isTransit && !isExplicitCash) return TaiwanPaymentMethod.transitCard;
  if (isWallet && !isExplicitCash) return TaiwanPaymentMethod.eWallet;
  if (isCredit && !isExplicitCash) return TaiwanPaymentMethod.creditCard;
  if ((isExplicitCash || hasChangeHint) && !isTransit && !isWallet && !isCredit) {
    return TaiwanPaymentMethod.cash;
  }
  return TaiwanPaymentMethod.unknown;
}

/// Memetakan metode pembayaran ke [AccountKind] di database (`card`, `cash`, `other`).
AccountKind? detectPaymentKind(String ocrText) {
  return switch (detectTaiwanPaymentMethod(ocrText)) {
    TaiwanPaymentMethod.cash => AccountKind.cash,
    TaiwanPaymentMethod.creditCard || TaiwanPaymentMethod.transitCard || TaiwanPaymentMethod.eWallet => AccountKind.card,
    TaiwanPaymentMethod.unknown => null,
  };
}
