enum PaymentMethod {
  cod('cod', 'Cash on Delivery'),
  midtrans('midtrans', 'Online payment (QRIS, e-wallet, bank transfer)');

  final String value;
  final String label;
  const PaymentMethod(this.value, this.label);

  static PaymentMethod fromValue(String value) =>
      values.firstWhere((m) => m.value == value);
}

enum OrderStatus {
  pendingPayment('pending_payment', 'Waiting for payment'),
  processing('processing', 'Being prepared'),
  delivering('delivering', 'On the way'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled');

  final String value;
  final String label;
  const OrderStatus(this.value, this.label);

  static OrderStatus fromValue(String value) =>
      values.firstWhere((s) => s.value == value);
}

class OrderLine {
  final String name;
  final int price;
  final int quantity;

  const OrderLine({
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory OrderLine.fromMap(Map<String, dynamic> map) => OrderLine(
        name: map['name'] as String,
        price: (map['price'] as num).toInt(),
        quantity: (map['quantity'] as num).toInt(),
      );
}

class Order {
  final String id;
  final DateTime createdAt;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final int subtotal;
  final int discount;
  final int shippingFee;
  final int total;
  final String address;
  final List<OrderLine> lines;

  const Order({
    required this.id,
    required this.createdAt,
    required this.status,
    required this.paymentMethod,
    required this.subtotal,
    required this.discount,
    required this.shippingFee,
    required this.total,
    required this.address,
    this.lines = const [],
  });

  bool get needsPayment =>
      status == OrderStatus.pendingPayment &&
      paymentMethod == PaymentMethod.midtrans;

  /// Short code to show customers, e.g. "#3F9A1C".
  String get shortCode => '#${id.substring(0, 6).toUpperCase()}';

  factory Order.fromMap(Map<String, dynamic> map) => Order(
        id: map['id'] as String,
        createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
        status: OrderStatus.fromValue(map['status'] as String),
        paymentMethod: PaymentMethod.fromValue(map['payment_method'] as String),
        subtotal: (map['subtotal'] as num).toInt(),
        discount: (map['discount'] as num).toInt(),
        shippingFee: (map['shipping_fee'] as num).toInt(),
        total: (map['total'] as num).toInt(),
        address: map['address'] as String,
        lines: ((map['order_items'] as List?) ?? const [])
            .map((e) => OrderLine.fromMap(e as Map<String, dynamic>))
            .toList(),
      );
}

/// What the customer fills in on the checkout page.
class CheckoutDetails {
  final String name;
  final String phone;
  final String address;
  final String notes;
  final PaymentMethod paymentMethod;

  const CheckoutDetails({
    required this.name,
    required this.phone,
    required this.address,
    required this.notes,
    required this.paymentMethod,
  });
}
