import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ticket_zone/theme/theme_data.dart';
import 'firebase_options.dart';
import 'package:ticket_zone/services/auth_service.dart';
import 'package:ticket_zone/router/app_router.dart';
import 'package:ticket_zone/theme/theme_provider.dart';
import 'package:url_strategy/url_strategy.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set clean URL strategy (remove # from URL)
  if (identical(0, 0.0)) {
    // This check is for web platform
    setPathUrlStrategy();
  }
  
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthService>(create: (_) => AuthService()),
        ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
      ],
      child: Consumer2<AuthService, ThemeProvider>(
        builder: (context, authService, themeProvider, _) {
          return MaterialApp.router(
            title: 'Ticket Zone',
            routerConfig: AppRouter.createRouter(authService),
            themeMode: themeProvider.themeMode,
            darkTheme: AppThemes.darkTheme,
            theme: AppThemes.lightTheme,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
