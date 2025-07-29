import 'package:flutter/material.dart';
import 'package:ticket_zone/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = AuthService().currentUser?.uid;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body:
          userId == null
              ? const Center(child: Text('Not signed in'))
              : FutureBuilder<DocumentSnapshot>(
                future:
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(userId)
                        .get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const Center(child: Text('User data not found'));
                  }

                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  final isOrganizer = data['isOrganizer'] ?? false;
                  final isAdmin = data['isAdmin'] ?? false;

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _ProfileHeader(userData: data),
                      const SizedBox(height: 24),
                      _buildSection(
                        title: 'Account',
                        children: [
                          _buildListTile(
                            icon: Icons.person_outline,
                            title:
                                isOrganizer
                                    ? 'Organizer Profile'
                                    : 'Personal Information',
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                isOrganizer
                                    ? '/organizer-profile'
                                    : '/personal-info',
                              );
                            },
                          ),
                          if (isOrganizer) ...[
                            _buildListTile(
                              icon: Icons.event,
                              title: 'My Events',
                              onTap:
                                  () => Navigator.pushNamed(
                                    context,
                                    '/my-events',
                                  ),
                            ),
                            _buildListTile(
                              icon: Icons.dashboard,
                              title: 'Dashboard',
                              onTap:
                                  () => Navigator.pushNamed(
                                    context,
                                    '/dashboard',
                                  ),
                            ),
                          ],
                          if (!isOrganizer) ...[
                            _buildListTile(
                              icon: Icons.confirmation_number_outlined,
                              title: 'My Tickets',
                              onTap:
                                  () => Navigator.pushNamed(
                                    context,
                                    '/my-tickets',
                                  ),
                            ),
                            _buildListTile(
                              icon: Icons.interests,
                              title: 'My Interests',
                              onTap:
                                  () => Navigator.pushNamed(
                                    context,
                                    '/interests',
                                  ),
                            ),
                          ],
                          _buildListTile(
                            icon: Icons.notifications_none,
                            title: 'Notifications',
                            onTap:
                                () => Navigator.pushNamed(
                                  context,
                                  '/notifications',
                                ),
                          ),
                          _buildListTile(
                            icon: Icons.payment,
                            title: 'Payment Methods',
                            onTap:
                                () => Navigator.pushNamed(
                                  context,
                                  '/payment-methods',
                                ),
                          ),
                        ],
                      ),
                      if (isAdmin) ...[
                        const SizedBox(height: 24),
                        _buildSection(
                          title: 'Admin',
                          children: [
                            _buildListTile(
                              icon: Icons.verified_user,
                              title: 'Verification Requests',
                              onTap:
                                  () => Navigator.pushNamed(
                                    context,
                                    '/verification-requests',
                                  ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 24),
                      _buildSection(
                        title: 'Support',
                        children: [
                          _buildListTile(
                            icon: Icons.help_outline,
                            title: 'Help Center',
                            onTap: () => Navigator.pushNamed(context, '/help'),
                          ),
                          _buildListTile(
                            icon: Icons.info_outline,
                            title: 'About',
                            onTap: () => Navigator.pushNamed(context, '/about'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildSection(
                        title: 'Account Actions',
                        children: [
                          _buildListTile(
                            icon: Icons.logout,
                            title: 'Log Out',
                            onTap: () async {
                              await AuthService().signOut();
                              if (context.mounted) {
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  '/login',
                                  (route) => false,
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Card(margin: EdgeInsets.zero, child: Column(children: children)),
      ],
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final Map<String, dynamic>? userData;
  const _ProfileHeader({this.userData});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: Colors.deepPurple,
          child: Icon(Icons.person, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text(
          userData?['fullName'] ?? 'User Name',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          userData?['email'] ?? 'user@email.com',
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}
