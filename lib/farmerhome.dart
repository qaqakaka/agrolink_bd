import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'addcropscreen.dart';
import 'loginscreen.dart';
import 'cropservice.dart';
import 'crop.dart';
import 'authservice.dart';

class FarmerHome extends StatefulWidget {
  const FarmerHome({super.key});

  @override
  State<FarmerHome> createState() => _FarmerHomeState();
}

class _FarmerHomeState extends State<FarmerHome> {
  List<Crop> previousCrops = [];
  Map<String, dynamic>? marketPrices;
  Map<String, dynamic>? weatherForecast;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final service = context.read<CropService>();
    final auth = context.read<AuthService>();

    // ✅ Load all crops and filter by farmerId
    final allCrops = await service.getCrops();
    previousCrops = allCrops.where((c) => c.farmerId == auth.userId).toList();

    marketPrices = service.getMarketPrices();
    final weatherData = await service.getWeatherForecast('Dhaka');
    weatherForecast = (weatherData['weather'] as List).first as Map<String, dynamic>;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<CropService>();
    bool hasInflation = (marketPrices?['rice']?['max'] ?? 0) > 80;
    bool hasOffer = false;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Welcome Farmer',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, size: 30),
            onPressed: () => Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const LoginScreen(),
                transitionsBuilder: (_, a, __, c) =>
                    FadeTransition(opacity: a, child: c),
              ),
            ),
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFDCEDC8), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// 🌾 Market & Weather
                Card(
                  color: Colors.green[50],
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Market Update',
                              style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green)),
                          const SizedBox(height: 10),
                          Text(
                            'Rice: ${marketPrices?['rice']?['min'] ?? 'N/A'} - ${marketPrices?['rice']?['max'] ?? 'N/A'} ${marketPrices?['rice']?['unit'] ?? ''}',
                            style: const TextStyle(fontSize: 20),
                          ),
                          if (hasInflation)
                            const Text('Price Inflation',
                                style:
                                TextStyle(fontSize: 18, color: Colors.red)),
                          if (hasOffer)
                            const Text('Special Offer',
                                style: TextStyle(
                                    fontSize: 18, color: Colors.orange)),
                          Text(
                            'Weather: ${weatherForecast?['description'] ?? 'N/A'}, Temp: ${weatherForecast?['temp'] ?? 'N/A'}',
                            style: const TextStyle(fontSize: 18),
                          ),
                        ]),
                  ),
                ),

                const SizedBox(height: 20),

                /// ➕ Add Crop Button
                SizedBox(
                  width: double.infinity,
                  height: 70,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => const AddCropScreen(),
                        transitionsBuilder: (_, a, __, c) =>
                            FadeTransition(opacity: a, child: c),
                      ),
                    ).then((_) => _loadData()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      elevation: 8,
                      shadowColor: Colors.green,
                    ),
                    child: const Text(
                      'Add Crop',
                      style: TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// 🧺 Previous Crops
                const Text(
                  'Previous Crops',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green),
                ),
                if (previousCrops.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No crops added yet.',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: previousCrops.length,
                    itemBuilder: (ctx, i) {
                      final crop = previousCrops[i];
                      final advice = service.getCropAdvice(crop.name);

                      return Card(
                        elevation: 4,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: Hero(
                            tag: 'crop-${crop.id}',
                            child: crop.photoUrl.isNotEmpty
                                ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                crop.photoUrl,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                    Icons.image_not_supported,
                                    size: 40,
                                    color: Colors.grey),
                              ),
                            )
                                : const Icon(Icons.grass,
                                size: 50, color: Colors.green),
                          ),
                          title: Text(
                            crop.name,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            'Price: ${crop.price} Tk, Qty: ${crop.quantity} ${crop.unit}\n'
                                'Quality: ${advice['quality']}\n'
                                'Harvest: ${advice['harvest']}\n'
                                'Current: ${advice['current_price']}',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      );
                    },
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
