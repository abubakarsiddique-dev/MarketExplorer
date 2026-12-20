/// Formats a numeric price as "Rs 350" when whole, or "Rs 350.50" otherwise.
String formatPrice(double price) {
  if (price % 1 == 0) {
    return 'Rs ${price.toStringAsFixed(0)}';
  }
  return 'Rs ${price.toStringAsFixed(2)}';
}
