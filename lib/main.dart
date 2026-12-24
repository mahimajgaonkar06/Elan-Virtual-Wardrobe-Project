import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url:'https://ujxrxrawherdzfithvff.supabase.co',
    publishableKey:'sb_publishable_dbOf1szcohY2z9Y1qD86VA_PoR5JM_a',
  );

  runApp(const ElanApp());
}

class ElanApp extends StatelessWidget {
  const ElanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Elan',
      routerConfig: router,
    );
  }
}