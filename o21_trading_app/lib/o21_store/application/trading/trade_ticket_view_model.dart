class TradeTicketViewModel {
  const TradeTicketViewModel();

  int? parseQuantity(String input) {
    final value = input.trim();
    if (value.isEmpty || !RegExp(r'^[0-9]+$').hasMatch(value)) return null;
    return int.tryParse(value);
  }

  String? validateQuantity(String input) {
    final quantity = parseQuantity(input);
    if (quantity == null) return 'Enter a whole-number quantity.';
    if (quantity <= 0) return 'Quantity must be greater than zero.';
    return null;
  }

  String? validateSubmission({
    required String input,
    required int? pricePaise,
  }) {
    final quantityError = validateQuantity(input);
    if (quantityError != null) return quantityError;
    if (pricePaise == null || pricePaise <= 0) {
      return 'A live price is not available yet.';
    }
    if (projectedValuePaise(quantity: input, pricePaise: pricePaise) == null) {
      return 'Order value is too large. Reduce the quantity.';
    }
    return null;
  }

  int? projectedValuePaise({
    required String quantity,
    required int pricePaise,
  }) {
    final parsed = parseQuantity(quantity);
    if (parsed == null || parsed <= 0 || pricePaise <= 0) return null;
    const maxInt = 0x7fffffffffffffff;
    if (parsed > maxInt ~/ pricePaise) return null;
    return parsed * pricePaise;
  }
}
