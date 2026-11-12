import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/bookmark_spot.dart';
import 'models/bookmark_spot.g.dart';
import 'screens/auth/splash_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive and register manual TypeAdapter
  await Hive.initFlutter();
  Hive.registerAdapter(BookmarkSpotAdapter());
  await Hive.openBox<BookmarkSpot>('bookmarks');

  // Initialize Local Notifications
  await NotificationService.initialize();

  runApp(const StudySpotApp());
}

class StudySpotApp extends StatelessWidget {
  const StudySpotApp({super.key});

  @override
  Widget build(BuildContext context) {
    const canvasColor = Color(0xFFF2F4F0);
    const surfaceColor = Color(0xFFFFFFFF);
    const darkInk = Color(0xFF111412);

    return MaterialApp(
      title: 'StudySpot Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvasColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF143D2B),
          surface: surfaceColor,
          onSurface: darkInk,
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.light().textTheme,
        ).copyWith(
          titleLarge: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: darkInk,
          ),
          titleMedium: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: darkInk,
          ),
          titleSmall: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: darkInk,
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
