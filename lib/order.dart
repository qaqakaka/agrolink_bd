class Order {
  final String id;
  final String cropId;
  final String buyerId;
  final int quantity;
  final DateTime createdAt;
  String status;

  Order({required this.id, required this.cropId, required this.buyerId, required this.quantity, required this.createdAt, this.status = 'Pending'});

  factory Order.fromMap(Map data, String id) {
    return Order(
      id: id,
      cropId: data['cropId'] ?? '',
      buyerId: data['buyerId'] ?? '',
      quantity: data['quantity'] ?? 0,
      createdAt: DateTime.tryParse(data['createdAt'] ?? "") ?? DateTime.now(),
      status: data['status'] ?? 'Pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "cropId": cropId,
      "buyerId": buyerId,
      "quantity": quantity,
      "createdAt": createdAt.toIso8601String(),
      "status": status,
    };
  }
}
