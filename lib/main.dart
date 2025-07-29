import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ticket_zone/theme/theme_data.dart';
import 'firebase_options.dart';
import 'package:ticket_zone/services/navigation_service.dart' as nav_service;
import 'package:ticket_zone/services/auth_service.dart';
import 'package:ticket_zone/widgets/auth_wrapper.dart';
import 'package:ticket_zone/routes.dart';
import 'package:ticket_zone/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Ticket Zone',
            navigatorKey: nav_service.NavigationService.navigatorKey,
            home: const AuthWrapper(),
            onGenerateRoute: Routes.onGenerateRoute,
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
