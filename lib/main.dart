import 'package:farm_trace/splash_scr.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const FarmTraceApp());
}

class FarmTraceApp extends StatelessWidget {
  const FarmTraceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farm Trace',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}