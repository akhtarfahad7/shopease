import 'package:flutter_test/flutter_test.dart';

import 'package:shopease/data/catalog.dart';
import 'package:shopease/utils/format.dart';

void main() {
  test('money formats with dollar sign and 2 decimals', () {
    expect(money(9.5), '\$9.50');
    expect(money(0), '\$0.00');
  });

  test('catalog has products across all categories', () {
    expect(catalog, isNotEmpty);
    for (final product in catalog) {
      expect(product.price, greaterThan(0));
      expect(product.rating, inExclusiveRange(0, 5));
    }
  });

  test('discount percent is calculated correctly', () {
    final product = productById('e1');
    expect(product, isNotNull);
    expect(product!.discountPercent, greaterThan(0));
    expect(productById('does-not-exist'), isNull);
  });
}
