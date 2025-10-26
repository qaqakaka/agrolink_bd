class Crop {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String unit;
  final String photoUrl;
  final String farmerId;

  Crop({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.photoUrl,
    required this.farmerId,
  });

  factory Crop.fromMap(Map<String, dynamic> data, String id) {
    // 🐞 Optional debug log — can remove later
    print('📝 Parsing crop: $data');

    return Crop(
      id: id,
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      quantity: (data['quantity'] ?? 0).toInt(),
      unit: data['unit'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
      farmerId: data['farmerId'] is Map
          ? (data['farmerId']['_id'] ?? '')
          : (data['farmerId'] ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'photoUrl': photoUrl,
      'farmerId': farmerId,
    };
  }
}
