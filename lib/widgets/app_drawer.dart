import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ticket_zone/services/auth_service.dart';
import 'package:ticket_zone/services/navigation_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) {
      return _buildGuestDrawer(context);
    }

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future:
          FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
      builder: (context, snapshot) {
        final userData = snapshot.data?.data();
        final displayName = userData?['fullName'] ?? user.displayName ?? 'User';
        final email = userData?['email'] ?? user.email ?? '';
        final isOrganizer = userData?['isOrganizer'] ?? false;
        final isAdmin = userData?['isAdmin'] ?? false;

        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(40),
            bottomRight: Radius.circular(40),
          ),
          child: Drawer(
            elevation: 8,
            backgroundColor: Colors.grey[100],
            child: Column(
              children: [
                _buildHeader(displayName, email),
                const SizedBox(height: 10),
                _buildDrawerItem(context, Icons.home, 'Home', '/home'),
                if (isOrganizer) ...[
                  _buildDrawerItem(
                    context,
                    Icons.add_circle_outline,
                    'Create Event',
                    '/create-event',
                  ),
                  _buildDrawerItem(
                    context,
                    Icons.event,
                    'My Events',
                    '/my-events',
                  ),
                ] else ...[
                  _buildDrawerItem(
                    context,
                    Icons.confirmation_number,
                    'My Tickets',
                    '/my-tickets',
                  ),
                  _buildDrawerItem(
                    context,
                    Icons.interests,
                    'My Interests',
                    '/interests',
                  ),
                ],
                _buildDrawerItem(
                  context,
                  isOrganizer ? Icons.business : Icons.person,
                  isOrganizer ? 'Organization Profile' : 'Profile',
                  isOrganizer ? '/organizer-profile' : '/profile',
                ),
                if (isOrganizer)
                  _buildDrawerItem(
                    context,
                    Icons.bar_chart,
                    'Dashboard',
                    '/dashboard',
                  ),
                if (isAdmin) ...[
                  const Divider(),
                  const Padding(
                    padding: EdgeInsets.only(left: 16, top: 8, bottom: 8),
                    child: Text(
                      'Admin',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildDrawerItem(
                    context,
                    Icons.verified_user,
                    'Organizer Verification',
                    '/verification-requests',
                  ),
                ],
                _buildDrawerItem(
                  context,
                  Icons.settings,
                  'Settings',
                  '/settings',
                ),
                const Spacer(),
                const Divider(thickness: 1),
                _buildDrawerItem(
                  context,
                  Icons.logout,
                  'Logout',
                  '/login',
                  isLogout: true,
                  authService: authService,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(String name, String email) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple, Colors.purpleAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(bottomRight: Radius.circular(40)),
      ),
      padding: const EdgeInsets.only(top: 60, bottom: 20, left: 20, right: 20),
      width: double.infinity,
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Text(
              name[0].toUpperCase(),
              style: const TextStyle(fontSize: 28, color: Colors.deepPurple),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  email,
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    IconData icon,
    String title,
    String route, {
    bool isLogout = false,
    AuthService? authService,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () async {
        Navigator.pop(context); // close drawer
        if (isLogout && authService != null) {
          await authService.signOut();
        }
        if (isLogout) {
          // For logout use pushReplacementNamed to prevent going back
          Navigator.pushReplacementNamed(context, route);
        } else if (ModalRoute.of(context)?.settings.name != route) {
          // For regular navigation use pushNamed to allow going back
          Navigator.pushNamed(context, route);
        }
      },
      hoverColor: Colors.deepPurple.withOpacity(0.1),
      splashColor: Colors.deepPurple.withOpacity(0.2),
    );
  }

  Widget _buildGuestDrawer(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(40),
        bottomRight: Radius.circular(40),
      ),
      child: Drawer(
        elevation: 8,
        backgroundColor: Colors.grey[100],
        child: Column(
          children: [
            _buildHeader('Guest User', ''),
            const SizedBox(height: 10),
            _buildDrawerItem(context, Icons.home, 'Home', '/home'),
            _buildDrawerItem(context, Icons.login, 'Login', '/login'),
            const Spacer(),
            const Divider(thickness: 1),
            _buildDrawerItem(context, Icons.info, 'About', '/about'),
          ],
        ),
      ),
    );
  }
}
