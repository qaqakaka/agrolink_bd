import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:animations/animations.dart';

import 'authservice.dart';
import 'cropservice.dart';
import 'cropprovider.dart';
import 'loginscreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('auth');
  final auth = AuthService();

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: auth),
        ProxyProvider<AuthService, CropService>(
          update: (_, a, __) => CropService(a),
        ),
        ChangeNotifierProvider(create: (_) => CropProvider()),
      ],
      child: const AppRoot(),
    ),
  );
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 18),
          labelLarge: TextStyle(fontSize: 20),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: FadeThroughPageTransitionsBuilder(),
        }),
      ),
      home: const LoginScreen(),
    );
  }
}
