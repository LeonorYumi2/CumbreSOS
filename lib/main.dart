import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'views/home_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CumbreSosApp());
}

/// Aplicación principal de Cumbre SOS.
class CumbreSosApp extends StatelessWidget {
  const CumbreSosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cumbre SOS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeView(),
    );
  }
}
