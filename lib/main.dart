import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rojgar/providers/auth_provider.dart';
import 'package:rojgar/screen/splash_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => AuthProvider(), child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B55)),
      ),
      home: SplashScreen(),
    );
  }
}
