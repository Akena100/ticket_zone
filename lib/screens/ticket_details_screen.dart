import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ticket_zone/model/ticket.dart';
import 'package:ticket_zone/model/event.dart';
import 'package:ticket_zone/services/qr_code_service.dart';
import 'package:intl/intl.dart';

class TicketDetailsScreen extends StatelessWidget {
  final Ticket ticket;
  final QRCodeService _qrService = QRCodeService();

  TicketDetailsScreen({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket Details'),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.purpleAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  if (ticket.qrCodeImageUrl != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: _qrService.generateQRCode(
                        ticket.qrCodeImageUrl!,
                        size: 200,
                      ),
                    )
                  else
                    const Text(
                      'QR Code not available',
                      style: TextStyle(color: Colors.white),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'Show this QR code at the event entrance',
                    style: TextStyle(color: Colors.white.withOpacity(0.9)),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FutureBuilder<DocumentSnapshot>(
                future:
                    FirebaseFirestore.instance
                        .collection('events')
                        .doc(ticket.eventId)
                        .get(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final eventData =
                      snapshot.data!.data() as Map<String, dynamic>;
                  final event = Event.fromJson(eventData);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoSection('Event Details', [
                        _buildInfoRow('Event', event.title),
                        _buildInfoRow(
                          'Date',
                          DateFormat('MMM d, yyyy').format(event.startDateTime),
                        ),
                        _buildInfoRow(
                          'Time',
                          DateFormat('h:mm a').format(event.startDateTime),
                        ),
                        _buildInfoRow('Location', event.location),
                      ]),
                      const SizedBox(height: 24),
                      _buildInfoSection('Ticket Information', [
                        _buildInfoRow('Order ID', ticket.orderId),
                        _buildInfoRow(
                          'Status',
                          ticket.isUsed ? 'Used' : 'Valid',
                        ),
                        if (ticket.usedAt != null)
                          _buildInfoRow(
                            'Used At',
                            DateFormat(
                              'MMM d, yyyy h:mm a',
                            ).format(ticket.usedAt!),
                          ),
                        _buildInfoRow(
                          'Issued',
                          DateFormat(
                            'MMM d, yyyy h:mm a',
                          ).format(ticket.issuedAt),
                        ),
                      ]),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
