import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

import 'package:mobile_app/providers/language_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/providers/market_price_provider.dart';
import 'package:mobile_app/providers/product_provider.dart';
import 'package:mobile_app/providers/chat_provider.dart';
import 'package:mobile_app/providers/transaction_provider.dart';
import 'package:mobile_app/providers/transporter_provider.dart';
import 'package:mobile_app/providers/theme_provider.dart';
import 'package:mobile_app/providers/announcement_provider.dart';
import 'package:mobile_app/screens/auth/landing_page.dart';
import 'package:mobile_app/screens/dashboard/dashboard_page.dart';
import 'package:mobile_app/screens/users/admin_dashboard_page.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Handle Flutter rendering errors gracefully
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'A layout error occurred.',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  details.exception.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => MarketPriceProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => TransporterProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AnnouncementProvider()),
      ],
      child: const AgriMarketApp(),
    ),
  );
}

class AgriMarketApp extends StatelessWidget {
  const AgriMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, UserProvider>(
      builder: (context, languageProvider, themeProvider, userProvider, child) {
        return MaterialApp(
          title: 'AgriMarket',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          locale: languageProvider.currentLocale,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('am')],
          home: userProvider.currentUser != null
              ? (userProvider.currentUser!.role == UserRole.admin
                  ? const AdminDashboardPage()
                  : const DashboardPage())
              : const LandingPage(),
        );
      },
    );
  }
}





