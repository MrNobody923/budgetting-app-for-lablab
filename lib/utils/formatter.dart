String formatCurrency(double amount) {
  String value = amount.toStringAsFixed(2);
  final parts = value.split('.');
  final whole = parts[0];
  const pattern = r'(\d{1,3})(?=(\d{3})+(?!\d))';
  final regExp = RegExp(pattern);
  final formattedWhole = whole.replaceAllMapped(regExp, (match) => '${match[1]},');
  return '₱$formattedWhole.${parts[1]}';
}
