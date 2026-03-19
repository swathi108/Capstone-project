import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/products/cart/presentation/screens/cart_structure.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/admin/presentation/admin_screen.dart';
import 'features/customer/presentation/customer_screen.dart';
import 'features/products/cart/presentation/cart_screen.dart';
import 'features/products/cart/presentation/screens/checkout_screen.dart';
import 'features/products/cart/presentation/order_histroy_screen.dart';
import 'wishlist_screen.dart';
import 'order_status_screen.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lmeyfmieesibxzfsmhnl.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxtZXlmbWllZXNpYnh6ZnNtaG5sIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzI1MjAyOTAsImV4cCI6MjA4ODA5NjI5MH0.3lB6acmU--1ECQ0UOVr5rsTz8U5JOEOqdg433PhA8cU',
  );

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Caparone App',

      /// 🌟 BEAUTIFUL GLOBAL THEME
      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
        ),

        scaffoldBackgroundColor: const Color(0xFFF5F7FB),

        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Color(0xFF4F46E5),
          foregroundColor: Colors.white,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        cardTheme:CardThemeData (
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      /// ROUTES
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/admin': (context) => const AdminScreen(),
        '/customer': (context) => const CustomerScreen(),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/orders': (context) => const OrderHistoryScreen(),
        '/cart': (context) => const CartStructure(),
        '/wishlist': (context) => const WishlistScreen(),
      },
    );
  }
}