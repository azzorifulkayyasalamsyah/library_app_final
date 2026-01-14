// Definisi routes aplikasi untuk navigasi
import 'package:flutter/material.dart';
import '../screens/splash/splash_page.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const SplashPage(),
};
