class CurrencyFormatter {
  const CurrencyFormatter._();

  static String rupees(int paise) {
    final absolutePaise = paise.abs();
    final rupees = (absolutePaise ~/ 100).toString();
    final grouped = rupees.length <= 3
        ? rupees
        : '${rupees.substring(0, rupees.length - 3).replaceAllMapped(RegExp(r'\B(?=(\d{2})+(?!\d))'), (_) => ',')},${rupees.substring(rupees.length - 3)}';
    return '₹${paise < 0 ? '-' : ''}$grouped.${(absolutePaise % 100).toString().padLeft(2, '0')}';
  }
}
