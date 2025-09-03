import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'providers/horse_provider.dart';
import 'screens/calendar_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize timezone data
  tz.initializeTimeZones();
  
  // Initialize Dutch locale for date formatting
  await initializeDateFormatting('nl_NL', null);
  
  // Initialize notification service
  await NotificationService.initialize();
  
  runApp(const PaardenbeheerApp());
}

class PaardenbeheerApp extends StatelessWidget {
  const PaardenbeheerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HorseProvider()),
      ],
      child: MaterialApp(
        title: 'Paardenbeheer',
        debugShowCheckedModeBanner: false,
        locale: const Locale('nl', 'NL'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('nl', 'NL'),
          Locale('en', 'US'),
        ],
        theme: ThemeData(
          primarySwatch: Colors.deepOrange,
          primaryColor: Colors.deepOrange.shade600,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepOrange,
            brightness: Brightness.light,
            primary: Colors.deepOrange.shade600,
            secondary: Colors.amber.shade600,
            tertiary: Colors.teal.shade600,
            surface: Colors.orange.shade50,
            background: const Color(0xFFFFF8E1),
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
          scaffoldBackgroundColor: const Color(0xFFFFF3E0),
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.deepOrange.shade600,
            foregroundColor: Colors.white,
            elevation: 8,
            centerTitle: true,
            shadowColor: Colors.deepOrange.shade200,
            titleTextStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          cardTheme: CardTheme(
            elevation: 8,
            shadowColor: Colors.orange.shade200,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            color: Colors.white,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 6,
              shadowColor: Colors.deepOrange.shade200,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            backgroundColor: Colors.amber.shade600,
            foregroundColor: Colors.white,
            elevation: 12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          bottomNavigationBarTheme: BottomNavigationBarThemeData(
            backgroundColor: Colors.white,
            selectedItemColor: Colors.deepOrange.shade600,
            unselectedItemColor: Colors.grey.shade500,
            elevation: 12,
            type: BottomNavigationBarType.fixed,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.orange.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.deepOrange.shade600, width: 3),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.orange.shade300),
            ),
            filled: true,
            fillColor: Colors.orange.shade50,
            contentPadding: const EdgeInsets.all(20),
            labelStyle: TextStyle(color: Colors.deepOrange.shade600),
            hintStyle: TextStyle(color: Colors.orange.shade400),
          ),
          chipTheme: ChipThemeData(
            backgroundColor: Colors.amber.shade100,
            selectedColor: Colors.amber.shade600,
            labelStyle: TextStyle(color: Colors.orange.shade800),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
          ),
          dialogTheme: DialogTheme(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 12,
            backgroundColor: Colors.white,
          ),
        ),
        home: const CalendarScreen(),
      ),
    );
  }
}
