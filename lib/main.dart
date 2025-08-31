import 'package:flutter/material.dart';
import 'package:flutter_projects/screens/login_screen.dart';
import 'package:flutter_projects/screens/splash_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ecommerce App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SplashScreen(), // start app with Splash
    );
  }
}
