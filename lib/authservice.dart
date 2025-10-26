import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';

class AuthService {
  static const String _baseUrl = 'http://10.0.2.2:4000/api';
  String? _token;
  String? _userId;
  String? _role;

  String? get token => _token;
  String? get userId => _userId;
  String? get role => _role;

  Future<bool> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data.containsKey('token') && data.containsKey('id') && data.containsKey('role')) {
          _token = data['token'];
          _userId = data['id'];
          _role = data['role'];
          await Hive.box('auth').putAll({'token': _token, 'userId': _userId, 'role': _role});
          return true;
        }
        return false;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<bool> signUp(String email, String password, String role) async {
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'role': role}),
      );
      if (res.statusCode == 201) {
        final data = jsonDecode(res.body);
        if (data.containsKey('token') && data.containsKey('id') && data.containsKey('role')) {
          _token = data['token'];
          _userId = data['id'];
          _role = data['role'];
          await Hive.box('auth').putAll({'token': _token, 'userId': _userId, 'role': _role});
          return true;
        }
        return false;
      }
      return false;
    } catch (e) {
      print('Signup error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _userId = null;
    _role = null;
    await Hive.box('auth').clear();
  }
}