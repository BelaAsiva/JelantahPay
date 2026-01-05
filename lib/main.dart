import 'package:flutter/material.dart';
import 'core/supabase_config.dart';
import 'core/theme.dart'; 
import 'auth/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  

  await SupabaseConfig.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jelantah Pay',
      
      theme: AppTheme.lightTheme, 
      
      home: const SplashPage(), 
    );
  }
}