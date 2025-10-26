import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

class StorageService {
  Future<String> uploadImage(File image) async {
    final request = http.MultipartRequest('POST', Uri.parse('http://10.0.2.2:4000/upload'));
    request.files.add(await http.MultipartFile.fromPath('photo', image.path));
    final res = await request.send();
    if (res.statusCode == 200) {
      final response = await http.Response.fromStream(res);
      return jsonDecode(response.body)['url'];
    }
    return '';
  }

  Image getImage(String photoUrl) {
    if (photoUrl.isNotEmpty) {
      try {
        if (photoUrl.startsWith('http')) {
          return Image.network(photoUrl, errorBuilder: (context, error, stackTrace) {
            return const Image(image: AssetImage('assets/images/placeholder.jpg'));
          });
        }
        return Image.memory(base64Decode(photoUrl));
      } catch (e) {
        print('Image load error: $e');
        return const Image(image: AssetImage('assets/images/placeholder.jpg'));
      }
    }
    return const Image(image: AssetImage('assets/images/placeholder.jpg'));
  }
}
