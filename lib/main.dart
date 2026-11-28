import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pages/home_page.dart';
import 'services/product_store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProductStore.init(); 
  runApp(const BloomeraApp());
}

class BloomeraApp extends StatelessWidget {
  const BloomeraApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.deepPink),
    );
    return MaterialApp(
      title: 'Bloomera',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFFFEEF2),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
      theme: base.copyWith(
        scaffoldBackgroundColor: AppColors.bg,
        textTheme: GoogleFonts.quicksandTextTheme(base.textTheme)
            .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.bg,
          foregroundColor: AppColors.ink,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.quicksand(
              fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
      ),
      home: const HomePage(),
    );
  }
}