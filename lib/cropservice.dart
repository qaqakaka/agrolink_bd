import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'crop.dart';
import 'order.dart';
import 'authservice.dart';

class CropService {
  final AuthService auth;
  static const String _baseUrl = 'http://10.0.2.2:4000/api';

  CropService(this.auth);

  /// ------------------------------
  /// 🔹 Get all crops (for both buyer & farmer)
  /// ------------------------------
  Future<List<Crop>> getCrops() async {
    final res = await http.get(
      Uri.parse('$_baseUrl/crops'),
      headers: {'Authorization': 'Bearer ${auth.token}'},
    );

    print('📦 getCrops response: ${res.statusCode}');
    print('📦 getCrops response body: ${res.body}');

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((json) => Crop.fromMap(json, json['_id'])).toList();
    } else {
      print('❌ Failed to fetch crops: ${res.statusCode} ${res.body}');
      return [];
    }
  }

  /// ------------------------------
  /// 🔹 Add a new crop (with optional image)
  /// ------------------------------
  Future<void> addCrop(
      String name, double price, int quantity, String unit, File? imageFile) async {
    try {
      final uri = Uri.parse('$_baseUrl/crops');
      final request = http.MultipartRequest('POST', uri);

      // Add token header
      request.headers['Authorization'] = 'Bearer ${auth.token}';

      // Add text fields
      request.fields['name'] = name;
      request.fields['price'] = price.toString();
      request.fields['quantity'] = quantity.toString();
      request.fields['unit'] = unit;

      // Add optional photo file
      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('photo', imageFile.path),
        );
      }

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        print('✅ Crop added successfully: ${response.body}');
      } else {
        print('❌ Failed to add crop: ${response.statusCode} ${response.body}');
        throw Exception('Failed to add crop');
      }
    } catch (e) {
      print('⚠️ Error in addCrop: $e');
      rethrow;
    }
  }

  /// ------------------------------
  /// 🔹 Place an order (buyer only)
  /// ------------------------------
  Future<void> placeOrder(Order order) async {
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/orders'),
        headers: {
          'Authorization': 'Bearer ${auth.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'cropId': order.cropId,
          'quantity': order.quantity,
        }),
      );

      if (res.statusCode != 201) {
        print('❌ Failed to place order: ${res.statusCode} ${res.body}');
        throw Exception('Failed to place order');
      } else {
        print('✅ Order placed successfully: ${res.body}');
      }
    } catch (e) {
      print('⚠️ Error in placeOrder: $e');
      rethrow;
    }
  }

  /// ------------------------------
  /// 🔹 Add rating (buyer only)
  /// ------------------------------
  Future<void> addRating(String cropId, int rating, String comment) async {
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/ratings'),
        headers: {
          'Authorization': 'Bearer ${auth.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'cropId': cropId,
          'rating': rating,
          'comment': comment,
        }),
      );

      if (res.statusCode != 201) {
        print('❌ Failed to add rating: ${res.statusCode} ${res.body}');
        throw Exception('Failed to add rating');
      } else {
        print('✅ Rating added successfully');
      }
    } catch (e) {
      print('⚠️ Error in addRating: $e');
      rethrow;
    }
  }

  /// ------------------------------
  /// 🔹 Market Prices (static)
  /// ------------------------------
  Map<String, dynamic> getMarketPrices() {
    return {
      'rice': {'min': 55, 'max': 80, 'unit': 'Tk/kg'},
      'wheat': {'min': 40, 'max': 50, 'unit': 'Tk/kg'}
    };
  }

  /// ------------------------------
  /// 🔹 Crop Advice (static demo)
  /// ------------------------------
  Map<String, String> getCropAdvice(String cropName) {
    const advice = {
      'rice': {
        'quality': 'High',
        'harvest': 'November 2025',
        'current_price': '70 Tk/kg'
      },
      'wheat': {
        'quality': 'Medium',
        'harvest': 'December 2025',
        'current_price': '45 Tk/kg'
      }
    };
    return advice[cropName.toLowerCase()] ??
        {'quality': 'N/A', 'harvest': 'N/A', 'current_price': 'N/A'};
  }

  /// ------------------------------
  /// 🔹 Fake Weather Forecast
  /// ------------------------------
  Future<Map<String, dynamic>> getWeatherForecast(String location) async {
    return {
      'weather': [
        {'description': 'Sunny', 'temp': '28 C'}
      ]
    };
  }
}
