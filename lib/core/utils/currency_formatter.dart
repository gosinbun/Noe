import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';

/// Uniform IDR currency formatter & English date labels per DESIGN.md §2.1.
final class CurrencyFormatter {
  const CurrencyFormatter._();

  static const Set<String> _zeroDecimalCurrencies = <String>{'JPY', 'KRW'};

  static const List<String> _shortMonths = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> _fullMonths = <String>[
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static String formatIdr(int amount) {
    final absVal = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < absVal.length; i++) {
      final posFromEnd = absVal.length - i;
      buffer.write(absVal[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  static String formatSignedIdr(TransactionType type, int amount) {
    return switch (type) {
      TransactionType.expense => '-${formatIdr(amount)}',
      TransactionType.income => '+${formatIdr(amount)}',
      TransactionType.transfer => '⇄ ${formatIdr(amount)}',
    };
  }

  static String formatNetIdr(int netAmount) {
    if (netAmount > 0) return '+${formatIdr(netAmount)}';
    if (netAmount < 0) return '-${formatIdr(netAmount.abs())}';
    return formatIdr(0);
  }

  static String formatForeignAmount(String currencyCode, int originalMinor) {
    final code = currencyCode.toUpperCase();
    if (_zeroDecimalCurrencies.contains(code)) {
      return '$code ${_formatThousands(originalMinor)}';
    }
    final major = originalMinor ~/ 100;
    final minor = (originalMinor % 100).abs().toString().padLeft(2, '0');
    return '$code ${_formatThousands(major)}.$minor';
  }

  static String formatTransactionAmount(TransactionModel tx) {
    final idr = tx.amountIdr;
    if (idr != null) {
      return formatSignedIdr(tx.type, idr);
    }
    final minor = tx.originalAmountMinor;
    if (tx.isForeignCurrency && minor != null) {
      return formatForeignAmount(tx.currencyCode, minor);
    }
    return 'IDR rate needed';
  }

  static String formatCompactAxis(double value) {
    if (value >= 1000000) {
      final m = value / 1000000;
      return '${m % 1 == 0 ? m.toInt() : m.toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      return '${(value / 1000).round()}K';
    }
    return value.round().toString();
  }

  static String formatMonthYear(DateTime month) {
    final idx = (month.month - 1).clamp(0, 11);
    return '${_fullMonths[idx]} ${month.year}';
  }

  static String formatShortMonthYear(DateTime month) {
    final idx = (month.month - 1).clamp(0, 11);
    return '${_shortMonths[idx]} ${month.year}';
  }

  static String formatDateHeading(DateTime date, {DateTime? now}) {
    final ref = now ?? DateTime(2026, 12, 22);
    final d = DateTime(date.year, date.month, date.day);
    final today = DateTime(ref.year, ref.month, ref.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final shortDate = '${d.day} ${_shortMonths[d.month - 1]} ${d.year}';
    if (d == today) return 'Today • $shortDate';
    if (d == yesterday) return 'Yesterday • $shortDate';
    return shortDate;
  }

  static String formatShortDate(DateTime date) {
    return '${date.day} ${_shortMonths[date.month - 1]} ${date.year}';
  }

  static String formatTime(DateTime dateTime) {
    final h = dateTime.hour.toString().padLeft(2, '0');
    final m = dateTime.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String _formatThousands(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }
}
