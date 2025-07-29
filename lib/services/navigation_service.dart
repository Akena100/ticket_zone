import 'package:flutter/material.dart';
import 'package:ticket_zone/screens/home.dart';
import 'package:ticket_zone/screens/login_screen.dart';
import 'package:ticket_zone/screens/my_tickets_screen.dart';
import 'package:ticket_zone/screens/profile_screen.dart';
import 'package:ticket_zone/screens/registration_screen.dart';
import 'package:ticket_zone/screens/settings_screen.dart';
import 'package:ticket_zone/screens/personal_info_screen.dart';
import 'package:ticket_zone/screens/payment_methods_screen.dart';
import 'package:ticket_zone/screens/checkout_screen.dart';
import 'package:ticket_zone/screens/create_event_screen.dart';
import 'package:ticket_zone/screens/ticket_scanner_screen.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Future<dynamic> navigateTo(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamed(
      routeName,
      arguments: arguments,
    );
  }

  static Future<dynamic> navigateToReplacement(
    String routeName, {
    Object? arguments,
  }) {
    return navigatorKey.currentState!.pushReplacementNamed(
      routeName,
      arguments: arguments,
    );
  }

  static void goBack() {
    return navigatorKey.currentState!.pop();
  }

  static void popUntil(String routeName) {
    navigatorKey.currentState!.popUntil(ModalRoute.withName(routeName));
  }
}

class Routes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String eventDetails = '/event-details';
  static const String myTickets = '/my-tickets';
  static const String profile = '/profile';
  static const String scanner = '/scanner';
  static const String settings = '/settings';
  static const String personalInfo = '/personal-info';
  static const String paymentMethods = '/payment-methods';
  static const String createEvent = '/create-event';
  static const String checkout = '/checkout';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => const LoginScreen(),
      register: (context) => const RegistrationScreen(),
      home: (context) => const HomePage(),
      myTickets: (context) => const MyTicketsScreen(),
      profile: (context) => ProfileScreen(),
      settings: (context) => const SettingsScreen(),
      personalInfo: (context) => const PersonalInfoScreen(),
      paymentMethods: (context) => const PaymentMethodsScreen(),
      createEvent: (context) => const CreateEventScreen(),
      scanner:
          (context) => TicketScannerScreen(
            eventId: ModalRoute.of(context)!.settings.arguments as String,
          ),
      checkout: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return CheckoutScreen(
          event: args['event'],
          ticketType: args['ticketType'],
          quantity: args['quantity'],
        );
      },
    };
  }
}
