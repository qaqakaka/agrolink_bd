import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'cropservice.dart';
import 'storageservice.dart';
import 'loginscreen.dart';
import 'orderscreen.dart';
import 'cropprovider.dart';
import 'cart_screen.dart' as cart;
import 'package:provider/provider.dart';


class BuyerHome extends StatefulWidget {
  const BuyerHome({super.key});


  @override
  State<BuyerHome> createState() => _BuyerHomeState();
}


class _BuyerHomeState extends State<BuyerHome> {
  @override
  void initState() {
    super.initState();
    _load();
  }


  Future<void> _load() async {
    final service = context.read<CropService>();
    final list = await service.getCrops();
    if (mounted) context.read<CropProvider>().setCrops(list);
  }


  @override
  Widget build(BuildContext context) {
    final service = context.read<CropService>();
    final marketPrices = service.getMarketPrices();
    bool hasInflation = (marketPrices['rice']?['max'] ?? 0) > 80;
    bool hasOffer = false;


    return Scaffold(
      appBar: AppBar(
          title: const Text('Buyer Dashboard', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.green[700],
          actions: [
      IconButton(
      icon: const Icon(Icons.logout),
      onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
    ),
    Consumer<CropProvider>(builder: (_, provider, __) {
    return Stack(
    children: [
    IconButton(
    icon: const Icon(Icons.shopping_cart),
    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const cart.CartScreen())),
    ),
    if (provider.cartCount > 0)
    Positioned(
    right: 4,
    top: 4,
    child: Container(
    padding: const EdgeInsets.all(4),
    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
    child: Text('${provider.cartCount}', style: const TextStyle(color: Colors.white, fontSize: 12)),
    ),
    )
    ],
    );
    })
          ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Market Update', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
                    const SizedBox(height: 8),
                    Text('Rice: ${marketPrices['rice']?['min']} - ${marketPrices['rice']?['max']} ${marketPrices['rice']?['unit']}'),
                    if (hasInflation)
                      const Text('Price Inflation!', style: TextStyle(color: Colors.red)),
                    if (hasOffer)
                      const Text('Special Offer!', style: TextStyle(color: Colors.orange)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Consumer<CropProvider>(builder: (_, provider, __) {
              final crops = provider.crops;
              if (crops.isEmpty) {
                return const Center(child: Text('No crops available'));
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: crops.length,
                itemBuilder: (ctx, i) {
                  final crop = crops[i];
                  final advice = service.getCropAdvice(crop.name);
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: SizedBox(width: 60, height: 60, child: StorageService().getImage(crop.photoUrl)),
                      title: Text(crop.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      subtitle: Text('${crop.price} / ${crop.quantity} ${crop.unit}\nMarket: ${advice['current_price']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_shopping_cart, color: Colors.green),
                        onPressed: () {
                          context.read<CropProvider>().addToCart(crop);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${crop.name} added to cart')));
                        },
                      ),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderScreen(crop: crop))),
                    ),
                  );
                },
              );
            })
          ],
        ),
      ),
    );
  }
}