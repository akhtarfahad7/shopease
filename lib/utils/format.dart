String money(double value) => '\$${value.toStringAsFixed(2)}';

String shortDate(DateTime date) =>
    '${date.day}/${date.month}/${date.year}';
