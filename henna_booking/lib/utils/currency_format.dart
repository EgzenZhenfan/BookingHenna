import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    String numericOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (numericOnly.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final int value = int.parse(numericOnly);
    final String newText = NumberFormat.currency(locale: 'id', symbol: '', decimalDigits: 0).format(value);

    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

String formatRupiah(dynamic amount) {
  if (amount == null) return 'Rp 0';
  double parsed = double.tryParse(amount.toString()) ?? 0;
  return NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(parsed);
}
