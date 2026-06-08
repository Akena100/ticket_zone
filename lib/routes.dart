import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:ticket_zone/screens/home.dart';
import 'package:ticket_zone/screens/login_screen.dart';
import 'package:ticket_zone/screens/new_registration_screen.dart';
import 'package:ticket_zone/screens/create_event_screen.dart';
import 'package:ticket_zone/screens/event_details_screen.dart';
import 'package:ticket_zone/screens/my_tickets_screen.dart';
import 'package:ticket_zone/screens/profile_screen.dart';
import 'package:ticket_zone/screens/settings_screen.dart';
import 'package:ticket_zone/screens/checkout_screen.dart';
import 'package:ticket_zone/screens/payment_success_screen.dart';
import 'package:ticket_zone/screens/my_events_screen.dart';
import 'package:ticket_zone/screens/ticket_details_screen.dart';
import 'package:ticket_zone/screens/organizer_profile_screen.dart';
import 'package:ticket_zone/screens/dashboard_screen.dart';
import 'package:ticket_zone/screens/interests_screen.dart';
import 'package:ticket_zone/screens/verification_requests_screen.dart';
import 'package:ticket_zone/screens/ticket_scanner_screen.dart';
import 'package:ticket_zone/screens/personal_info_screen.dart';
import 'package:ticket_zone/screens/payment_methods_screen.dart';
import 'package:ticket_zone/screens/category_events_screen.dart';
import 'package:ticket_zone/screens/notifications_screen.dart';
import 'package:ticket_zone/screens/help_screen.dart';
import 'package:ticket_zone/screens/about_screen.dart';
import 'package:ticket_zone/services/auth_service.dart';

class Routes {
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String createEvent = '/create-event';
  static const String eventDetails = '/event-details';
  static const String myTickets = '/my-tickets';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String checkout = '/checkout';
  static const String paymentSuccess = '/payment-success';
  static const String myEvents = '/my-events';
  static const String ticketDetails = '/ticket-details';
  static const String organizerProfile = '/organizer-profile';
  static const String dashboard = '/dashboard';
  static const String interests = '/interests';
  static const String verificationRequests = '/verification-requests';
  static const String scanner = '/scanner';
  static const String notifications = '/notifications';
  static const String help = '/help';
  static const String about = '/about';
  static const String personalInfo = '/personal-info';
  static const String paymentMethods = '/payment-methods';
  static const String categoryEvents = '/category-events';

  static Future<bool> _isAdmin(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;
    if (user == null) return false;

    final doc =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

    return doc.exists && (doc.data()?['isAdmin'] == true);
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const NewRegistrationScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case createEvent:
        return MaterialPageRoute(builder: (_) => const CreateEventScreen());
      case eventDetails:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => EventDetailsScreen(event: args['event']),
        );
      case myTickets:
        return MaterialPageRoute(builder: (_) => const MyTicketsScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => ProfileScreen());
      case Routes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case checkout:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (_) => CheckoutScreen(
                event: args['event'],
                ticketType: args['ticketType'],
                quantity: args['quantity'],
              ),
        );
      case paymentSuccess:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (_) => PaymentSuccessScreen(
                event: args['event'],
                ticketType: args['ticketType'],
                quantity: args['quantity'],
                tickets: args['tickets'],
              ),
        );
      case myEvents:
        return MaterialPageRoute(builder: (_) => const MyEventsScreen());
      case ticketDetails:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => TicketDetailsScreen(ticket: args['ticket']),
        );
      case organizerProfile:
        return MaterialPageRoute(
          builder: (_) => const OrganizerProfileScreen(),
        );
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case interests:
        return MaterialPageRoute(builder: (_) => const InterestsScreen());
      case verificationRequests:
        return MaterialPageRoute(
          builder:
              (context) => FutureBuilder<bool>(
                future: _isAdmin(context),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (!snapshot.hasData || !snapshot.data!) {
                    return const Scaffold(
                      body: Center(
                        child: Text(
                          'You do not have permission to access this page',
                        ),
                      ),
                    );
                  }

                  return const VerificationRequestsScreen();
                },
              ),
        );
      case scanner:
        return MaterialPageRoute(
          builder:
              (_) => TicketScannerScreen(eventId: settings.arguments as String),
        );
      case personalInfo:
        return MaterialPageRoute(builder: (_) => const PersonalInfoScreen());
      case paymentMethods:
        return MaterialPageRoute(builder: (_) => const PaymentMethodsScreen());
      case categoryEvents:
        final category = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => CategoryEventsScreen(category: category),
        );
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case help:
        return MaterialPageRoute(builder: (_) => const HelpScreen());
      case about:
        return MaterialPageRoute(builder: (_) => const AboutScreen());
      default:
        return MaterialPageRoute(
          builder:
              (_) => Scaffold(
                body: Center(
                  child: Text('No route defined for ${settings.name}'),
                ),
              ),
        );
    }
  }
}
