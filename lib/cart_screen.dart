import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'cropprovider.dart';
import 'cropservice.dart';
import 'authservice.dart';
import 'order.dart';
import 'storageservice.dart';
import 'ratingscreen.dart';


class CartScreen extends StatefulWidget {
  const CartScreen({super.key});


  @override
  State<CartScreen> createState() => _CartScreenState();
}


class _CartScreenState extends State<CartScreen> {
  bool _loading = false;


  Future<void> _checkout() async {
    final provider = context.read<CropProvider>();
    final service = context.read<CropService>();
    final auth = context.read<AuthService>();
    final items = provider.cartItems;


    if (items.isEmpty) return;


    setState(() => _loading = true);


    try {
      for (final item in items) {
        final order = Order(
          id: const Uuid().v4(),
          cropId: item.crop.id,
          buyerId: auth.userId ?? '',
          quantity: item.quantity,
          createdAt: DateTime.now(),
        );
        await service.placeOrder(order);
      }


      provider.clearCart();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Purchase successful')));
        for (final item in items) {
          if (!mounted) break;
          await Navigator.push(context, MaterialPageRoute(
              builder: (_) => RatingScreen(cropId: item.crop.id)));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Checkout failed: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CropProvider>();
    final items = provider.cartItems;
    final total = items.fold<double>(
        0, (sum, item) => sum + item.crop.price * item.quantity);


    return Scaffold(
      appBar: AppBar(
          title: const Text('Your Cart'), backgroundColor: Colors.green[700]),
      body: items.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final item = items[i];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: SizedBox(width: 60,
                        height: 60,
                        child: StorageService().getImage(item.crop.photoUrl)),
                    title: Text(item.crop.name),
                    subtitle: Text(
                        '${item.crop.price} x ${item.quantity} = ${item.crop
                            .price * item.quantity} Tk'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            if (item.quantity > 1) {
                              provider.setCartQuantity(
                                  item.crop.id, item.quantity - 1);
                            } else {
                              provider.removeFromCart(item.crop.id);
                            }
                          },
                        ),
                        Text('${item.quantity}', style: const TextStyle(
                            fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () =>
                              provider.setCartQuantity(
                                  item.crop.id, item.quantity + 1),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text('Total: ${total.toStringAsFixed(2)} Tk',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _checkout,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[600]),
                    child: _loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Buy Now',
                        style: TextStyle(fontSize: 22, color: Colors.white)),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}