import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
import 'package:ticket_zone/model/event.dart';
import 'package:ticket_zone/model/ticket_type.dart';
import 'package:ticket_zone/model/ticket.dart';
import 'package:ticket_zone/services/auth_service.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter createRouter(AuthService authService) {
    return GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/',
      redirect: (context, state) {
        final isLoggedIn = authService.currentUser != null;
        final isLoggingIn = state.matchedLocation == '/login' || 
                           state.matchedLocation == '/register';

        if (!isLoggedIn && !isLoggingIn) {
          return '/login';
        }

        if (isLoggedIn && isLoggingIn) {
          return '/';
        }

        return null;
      },
      routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomePage(),
        routes: [
          GoRoute(
            path: 'login',
            name: 'login',
            builder: (context, state) => const LoginScreen(),
          ),
          GoRoute(
            path: 'register',
            name: 'register',
            builder: (context, state) => const NewRegistrationScreen(),
          ),
          GoRoute(
            path: 'create-event',
            name: 'createEvent',
            builder: (context, state) => const CreateEventScreen(),
          ),
          GoRoute(
            path: 'event-details',
            name: 'eventDetails',
            builder: (context, state) {
              final extra = state.extra;
              Event? event;
              if (extra is Event) {
                event = extra;
              } else if (extra is Map<String, dynamic>) {
                event = Event.fromJson(extra);
              }
              if (event == null) {
                return const Scaffold(
                  body: Center(child: Text('Event not found')),
                );
              }
              return EventDetailsScreen(event: event);
            },
          ),
          GoRoute(
            path: 'my-tickets',
            name: 'myTickets',
            builder: (context, state) => const MyTicketsScreen(),
          ),
          GoRoute(
            path: 'profile',
            name: 'profile',
            builder: (context, state) => ProfileScreen(),
          ),
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: 'checkout',
            name: 'checkout',
            builder: (context, state) {
              final args = state.extra as Map<String, dynamic>?;
              if (args == null) {
                return const Scaffold(
                  body: Center(child: Text('Checkout data not found')),
                );
              }
              // Safely convert event and ticketType if they're maps
              final event = args['event'] is Event 
                  ? args['event'] as Event 
                  : Event.fromJson(args['event'] as Map<String, dynamic>);
              final ticketType = args['ticketType'] is TicketType 
                  ? args['ticketType'] as TicketType 
                  : TicketType.fromJson(args['ticketType'] as Map<String, dynamic>);
              return CheckoutScreen(
                event: event,
                ticketType: ticketType,
                quantity: args['quantity'] as int,
              );
            },
          ),
          GoRoute(
            path: 'payment-success',
            name: 'paymentSuccess',
            builder: (context, state) {
              final args = state.extra as Map<String, dynamic>?;
              if (args == null) {
                return const Scaffold(
                  body: Center(child: Text('Payment data not found')),
                );
              }
              // Safely convert objects if they're maps
              final event = args['event'] is Event 
                  ? args['event'] as Event 
                  : Event.fromJson(args['event'] as Map<String, dynamic>);
              final ticketType = args['ticketType'] is TicketType 
                  ? args['ticketType'] as TicketType 
                  : TicketType.fromJson(args['ticketType'] as Map<String, dynamic>);
              final ticketsList = (args['tickets'] as List)
                  .map((ticket) => ticket is Ticket 
                      ? ticket 
                      : Ticket.fromJson(ticket as Map<String, dynamic>))
                  .toList();
              return PaymentSuccessScreen(
                event: event,
                ticketType: ticketType,
                quantity: args['quantity'] as int,
                tickets: ticketsList,
              );
            },
          ),
          GoRoute(
            path: 'my-events',
            name: 'myEvents',
            builder: (context, state) => const MyEventsScreen(),
          ),
          GoRoute(
            path: 'ticket-details',
            name: 'ticketDetails',
            builder: (context, state) {
              final extra = state.extra;
              Ticket? ticket;
              if (extra is Ticket) {
                ticket = extra;
              } else if (extra is Map<String, dynamic>) {
                ticket = Ticket.fromJson(extra);
              }
              if (ticket == null) {
                return const Scaffold(
                  body: Center(child: Text('Ticket not found')),
                );
              }
              return TicketDetailsScreen(ticket: ticket);
            },
          ),
          GoRoute(
            path: 'organizer-profile',
            name: 'organizerProfile',
            builder: (context, state) => const OrganizerProfileScreen(),
          ),
          GoRoute(
            path: 'dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: 'interests',
            name: 'interests',
            builder: (context, state) => const InterestsScreen(),
          ),
          GoRoute(
            path: 'verification-requests',
            name: 'verificationRequests',
            builder: (context, state) =>
                const VerificationRequestsScreen(),
          ),
          GoRoute(
            path: 'scanner',
            name: 'scanner',
            builder: (context, state) {
              final eventId = state.extra as String?;
              if (eventId == null) {
                return const Scaffold(
                  body: Center(child: Text('Event ID not found')),
                );
              }
              return TicketScannerScreen(eventId: eventId);
            },
          ),
          GoRoute(
            path: 'personal-info',
            name: 'personalInfo',
            builder: (context, state) => const PersonalInfoScreen(),
          ),
          GoRoute(
            path: 'payment-methods',
            name: 'paymentMethods',
            builder: (context, state) => const PaymentMethodsScreen(),
          ),
          GoRoute(
            path: 'category-events',
            name: 'categoryEvents',
            builder: (context, state) {
              final category = state.extra as String?;
              if (category == null) {
                return const Scaffold(
                  body: Center(child: Text('Category not found')),
                );
              }
              return CategoryEventsScreen(category: category);
            },
          ),
          GoRoute(
            path: 'notifications',
            name: 'notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: 'help',
            name: 'help',
            builder: (context, state) => const HelpScreen(),
          ),
          GoRoute(
            path: 'about',
            name: 'about',
            builder: (context, state) => const AboutScreen(),
          ),
        ],
      ),
    ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Text('Error: ${state.error}'),
        ),
      ),
    );
  }
}
