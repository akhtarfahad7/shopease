import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../utils/format.dart';
import 'success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _cardNumber = TextEditingController();
  final _expiry = TextEditingController();
  final _cvc = TextEditingController();
  String _payment = 'Cash on Delivery';

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _address,
      _city,
      _cardNumber,
      _expiry,
      _cvc
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _placeOrder() {
    if (!_formKey.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    final orders = context.read<OrdersProvider>();

    final items = cart.items;
    final subtotal = cart.subtotal;
    final delivery = cart.delivery;
    final total = cart.total;

    final order = orders.placeOrder(
      customerName: _name.text.trim(),
      address: '${_address.text.trim()}, ${_city.text.trim()}',
      paymentMethod: _payment,
      items: items,
      subtotal: subtotal,
      delivery: delivery,
      total: total,
    );
    cart.clear();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => SuccessScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.watch<CartProvider>();
    final isCard = _payment == 'Credit / Debit Card';

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Delivery details',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              decoration: _dec('Full name', Icons.person_outline),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter your name' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: _dec('Phone number', Icons.phone_outlined),
              validator: (v) =>
                  v == null || v.trim().length < 7 ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _address,
              maxLines: 2,
              decoration: _dec('Street address', Icons.home_outlined),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter your address' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _city,
              decoration: _dec('City', Icons.location_city_outlined),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter your city' : null,
            ),
            const SizedBox(height: 24),
            Text('Payment method',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _paymentTile(
                theme, Icons.payments_outlined, 'Cash on Delivery'),
            const SizedBox(height: 8),
            _paymentTile(theme, Icons.credit_card, 'Credit / Debit Card'),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 250),
              crossFadeState: isCard
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _cardNumber,
                      keyboardType: TextInputType.number,
                      maxLength: 16,
                      decoration:
                          _dec('Card number', Icons.credit_card),
                      validator: (v) {
                        if (!isCard) return null;
                        if (v == null || v.trim().length < 12) {
                          return 'Enter a valid card number';
                        }
                        return null;
                      },
                      buildCounter: (_,
                              {required currentLength,
                              required isFocused,
                              maxLength}) =>
                          null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _expiry,
                            keyboardType: TextInputType.datetime,
                            decoration:
                                _dec('MM/YY', Icons.calendar_today_outlined),
                            validator: (v) {
                              if (!isCard) return null;
                              if (v == null || !RegExp(r'^\d{2}/\d{2}$').hasMatch(v.trim())) {
                                return 'Use MM/YY format';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _cvc,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            obscureText: true,
                            decoration: _dec('CVC', Icons.lock_outline),
                            validator: (v) {
                              if (!isCard) return null;
                              if (v == null || v.trim().length < 3) {
                                return 'Invalid CVC';
                              }
                              return null;
                            },
                            buildCounter: (_,
                                    {required currentLength,
                                    required isFocused,
                                    maxLength}) =>
                                null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _summaryRow(theme, 'Subtotal', money(cart.subtotal)),
                  const SizedBox(height: 6),
                  _summaryRow(theme, 'Delivery',
                      cart.delivery == 0 ? 'FREE' : money(cart.delivery)),
                  const Divider(height: 20),
                  _summaryRow(theme, 'Total', money(cart.total), bold: true),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: cart.items.isEmpty ? null : _placeOrder,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text('Place order · ${money(cart.total)}'),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline,
                    size: 14, color: theme.colorScheme.outline),
                const SizedBox(width: 6),
                Text('Demo checkout - no real payment is processed',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      counterText: '',
    );
  }

  Widget _paymentTile(ThemeData theme, IconData icon, String label) {
    final selected = _payment == label;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _payment = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: theme.colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(ThemeData theme, String label, String value,
      {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(value,
            style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.w500)),
      ],
    );
  }
}
