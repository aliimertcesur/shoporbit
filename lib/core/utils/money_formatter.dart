String formatUsdCents(int cents) {
  final bool negative = cents < 0;
  final int absCents = cents.abs();
  final int dollars = absCents ~/ 100;
  final String rem = (absCents % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}\$$dollars.$rem';
}
