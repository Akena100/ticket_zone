import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ticket_zone/services/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class VerificationRequestsScreen extends StatelessWidget {
  const VerificationRequestsScreen({super.key});

  Future<void> _handleVerification(
    BuildContext context,
    String requestId,
    String organizerId,
    bool approve,
  ) async {
    try {
      // Update the verification request status
      await FirebaseFirestore.instance
          .collection('verificationRequests')
          .doc(requestId)
          .update({
            'status': approve ? 'approved' : 'rejected',
            'processedAt': FieldValue.serverTimestamp(),
            'processedBy':
                Provider.of<AuthService>(
                  context,
                  listen: false,
                ).currentUser?.uid,
          });

      // Update the organizer's verification status
      await FirebaseFirestore.instance
          .collection('users')
          .doc(organizerId)
          .update({
            'organizerProfile.verificationStatus':
                approve ? 'verified' : 'rejected',
          });

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Organizer ${approve ? 'verified' : 'rejected'} successfully',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verification Requests'),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('verificationRequests')
                .where('status', isEqualTo: 'pending')
                .orderBy('submittedAt', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final requests = snapshot.data?.docs ?? [];

          if (requests.isEmpty) {
            return const Center(
              child: Text('No pending verification requests'),
            );
          }

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index].data() as Map<String, dynamic>;
              final requestId = requests[index].id;
              final organizerId = request['organizerId'] as String;
              final submittedAt =
                  (request['submittedAt'] as Timestamp).toDate();

              return FutureBuilder<DocumentSnapshot>(
                future:
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(organizerId)
                        .get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) {
                    return const SizedBox();
                  }

                  final userData =
                      userSnapshot.data!.data() as Map<String, dynamic>;
                  final organizerProfile =
                      userData['organizerProfile'] as Map<String, dynamic>;

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ExpansionTile(
                      title: Text(organizerProfile['companyName'] ?? 'Unknown'),
                      subtitle: Text(
                        'Submitted on ${DateFormat.yMMMMd().format(submittedAt)}',
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInfoRow('Full Name', userData['fullName']),
                              _buildInfoRow('Email', userData['email']),
                              _buildInfoRow('Phone', userData['phoneNumber']),
                              _buildInfoRow(
                                'Company Description',
                                organizerProfile['companyDescription'],
                              ),
                              _buildInfoRow(
                                'Bank Name',
                                organizerProfile['bankName'],
                              ),
                              _buildInfoRow(
                                'Account Owner',
                                organizerProfile['accountOwnerName'],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed:
                                        () => _handleVerification(
                                          context,
                                          requestId,
                                          organizerId,
                                          true,
                                        ),
                                    icon: const Icon(Icons.check),
                                    label: const Text('Approve'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed:
                                        () => _handleVerification(
                                          context,
                                          requestId,
                                          organizerId,
                                          false,
                                        ),
                                    icon: const Icon(Icons.close),
                                    label: const Text('Reject'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value ?? 'Not provided')),
        ],
      ),
    );
  }
}
