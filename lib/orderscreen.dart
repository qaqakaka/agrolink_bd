import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:provider/provider.dart';
import 'crop.dart';
import 'order.dart';
import 'cropservice.dart';
import 'ratingscreen.dart';
import 'authservice.dart';
import 'storageservice.dart';

class OrderScreen extends StatefulWidget {
  final Crop crop;
  const OrderScreen({super.key, required this.crop});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  int quantity = 0;
  String status = 'Pending';

  Future<void> _placeOrder() async {
    if (quantity <= 0 || quantity > widget.crop.quantity) return;

    final order = Order(
      id: const Uuid().v4(),
      cropId: widget.crop.id,
      buyerId: context.read<AuthService>().userId ?? '',
      quantity: quantity,
      createdAt: DateTime.now(),
    );

    await context.read<CropService>().placeOrder(order);

    if (mounted) {
      setState(() => status = 'Placed');
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Order placed!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Place Order')),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(children: [
          Hero(
              tag: 'crop-${widget.crop.id}',
              child: StorageService().getImage(widget.crop.photoUrl)),
          Text(widget.crop.name,
              style:
              const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Text('Quantity available: ${widget.crop.quantity} ${widget.crop.unit}',
              style: const TextStyle(fontSize: 24, color: Colors.black54)),
          TextField(
            decoration: const InputDecoration(
                icon: Icon(Icons.shopping_cart, size: 40),
                labelText: 'Quantity',
                border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            onChanged: (v) => setState(() => quantity = int.tryParse(v) ?? 0),
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(height: 16),
          SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                  onPressed: _placeOrder,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      elevation: 8),
                  child: const Text('Submit Order',
                      style: TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold)))),
          if (status == 'Placed') ...[
            const SizedBox(height: 20),
            Text('Status : $status',
                style: const TextStyle(fontSize: 20, color: Colors.green)),
            TextButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            RatingScreen(cropId: widget.crop.id))),
                child: const Text('Rate Crop',
                    style: TextStyle(fontSize: 20, color: Colors.blue))),
          ]
        ]),
      ),
    );
  }
}
