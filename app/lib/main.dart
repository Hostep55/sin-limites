import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sin_limites/services/pocketbase_service.dart';
import 'package:sin_limites/services/session_service.dart';
import 'package:sin_limites/screens/home_screen.dart';
import 'package:sin_limites/utils/theme.dart';

void main() {
  runApp(const SinLimitesApp());
}

class SinLimitesApp extends StatelessWidget {
  const SinLimitesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PocketBaseService()),
        ChangeNotifierProvider(create: (_) => SessionService()),
      ],
      child: MaterialApp(
        title: 'Sin Límites',
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
