import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ticket_zone/model/event.dart';
import 'package:ticket_zone/model/ticket.dart';
import 'package:ticket_zone/model/ticket_type.dart';
import 'package:ticket_zone/services/qr_code_service.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final Event event;
  final TicketType ticketType;
  final int quantity;
  final List<Ticket> tickets;

  const PaymentSuccessScreen({
    super.key,
    required this.event,
    required this.ticketType,
    required this.quantity,
    required this.tickets,
  });

  @override
  Widget build(BuildContext context) {
    final qrService = QRCodeService();
    return WillPopScope(
      onWillPop: () async => false, // Disable back button
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 96,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Payment Successful!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Thank you for purchasing tickets to ${event.title}',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  _buildTicketSummary(),
                  const SizedBox(height: 32),
                  const Text(
                    'Show this QR code at the event entrance:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  if (tickets.isNotEmpty)
                    qrService.generateQRCode(
                      tickets.first.qrCodeImageUrl ?? tickets.first.id,
                      size: 220,
                    ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your tickets have been saved and are available in the My Tickets section.',
                    style: TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        context.go('/my-tickets');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('View My Tickets'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        context.go('/');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Continue Shopping'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTicketSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Order Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '#${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            const Divider(),
            _buildSummaryRow('Event', event.title),
            _buildSummaryRow('Ticket Type', ticketType.name),
            _buildSummaryRow('Quantity', quantity.toString()),
            _buildSummaryRow(
              'Total',
              '\$${(ticketType.price * quantity).toStringAsFixed(2)}',
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
