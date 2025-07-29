import 'package:flutter/material.dart';
import 'package:flutterwave_standard/flutterwave.dart';
import 'package:flutterwave_standard/models/subaccount.dart';
import 'package:ticket_zone/model/ticket_type.dart';
import 'package:ticket_zone/model/event.dart';
import 'package:ticket_zone/screens/payment_success_screen.dart';
import 'package:ticket_zone/services/payment_service.dart';
import 'package:ticket_zone/services/ticket_service.dart';
import 'package:ticket_zone/services/auth_service.dart';

class CheckoutScreen extends StatefulWidget {
  final Event event;
  final TicketType ticketType;
  final int quantity;

  const CheckoutScreen({
    super.key,
    required this.event,
    required this.ticketType,
    required this.quantity,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isLoading = false;
  final _paymentService = PaymentService();
  final _ticketService = TicketService();
  final _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderSummary(),
            const SizedBox(height: 24),
            const Text(
              'Payment',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Demo Payment',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This is a demo checkout. Click pay to simulate a successful payment.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    if (_isLoading)
                      const Center(child: CircularProgressIndicator())
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handlePayment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Pay Now'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Actual Payment',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Proceed to actual payment with a live payment method.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _handleActualPayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Pay Now (Actual)'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    final totalPrice = widget.ticketType.price * widget.quantity;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Event: ${widget.event.title}'),
            const SizedBox(height: 8),
            Text('Ticket Type: ${widget.ticketType.name}'),
            const SizedBox(height: 8),
            Text('Quantity: ${widget.quantity}'),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${widget.ticketType.currency} ${totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePayment() async {
    setState(() => _isLoading = true);
    try {
      // Process payment
      await _paymentService.processPayment(
        ticketType: widget.ticketType,
        quantity: widget.quantity,
      );

      // Get current user
      final user = await _authService.getCurrentUser();
      if (user == null) throw Exception('You must be logged in.');

      // Save payment details (simulate orderId)
      final orderId = DateTime.now().millisecondsSinceEpoch.toString();
      await _paymentService.savePaymentDetails(
        userId: user.id,
        eventId: widget.event.id,
        ticketTypeId: widget.ticketType.id,
        quantity: widget.quantity,
        amount: widget.ticketType.price * widget.quantity,
        currency: widget.ticketType.currency,
      );

      // Create tickets and generate QR codes
      final tickets = await _ticketService.createTickets(
        userId: user.id,
        eventId: widget.event.id,
        ticketTypeId: widget.ticketType.id,
        orderId: orderId,
        quantity: widget.quantity,
      );

      if (!mounted) return;

      // Navigate to success screen with tickets
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => PaymentSuccessScreen(
                event: widget.event,
                ticketType: widget.ticketType,
                quantity: widget.quantity,
                tickets: tickets,
              ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleActualPayment() async {
    setState(() => _isLoading = true);
    try {
      final user = await _authService.getCurrentUser();
      if (user == null) throw Exception('You must be logged in.');

      final totalAmount = widget.ticketType.price * widget.quantity;
      final txRef = DateTime.now().millisecondsSinceEpoch.toString();

      final Flutterwave flutterwave = Flutterwave(
        publicKey: "FLWPUBK_TEST-b62f6ebbefebefd6dc1989f8309f43e2-X",
        currency: 'UGX',
        redirectUrl: "https://your-redirect-url.com",
        txRef: txRef,
        amount: totalAmount.toString(),
        customer: Customer(
          name: user.fullName,
          phoneNumber: user.phoneNumber,
          email: user.email,
        ),
        paymentOptions:
            "card, payattitude, barter, bank transfer, ugandamobilemoney",
        customization: Customization(title: "Ticket Payment"),
        isTestMode: true,
        // subAccounts: [
        //   SubAccount(
        //     id: "SUBACCOUNT_ID_1",
        //     transactionChargeType: "flat",
        //     transactionPercentage: 0.0,
        //   ),
        // ],
      );
      if (!mounted) return;
      final ChargeResponse response = await flutterwave.charge(context);

      if (response.status == "success") {
        // Save payment details
        await _paymentService.savePaymentDetails(
          userId: user.id,
          eventId: widget.event.id,
          ticketTypeId: widget.ticketType.id,
          quantity: widget.quantity,
          amount: totalAmount,
          currency: widget.ticketType.currency,
        );

        // Create tickets
        final tickets = await _ticketService.createTickets(
          userId: user.id,
          eventId: widget.event.id,
          ticketTypeId: widget.ticketType.id,
          orderId: txRef,
          quantity: widget.quantity,
        );

        if (!mounted) return;

        // Navigate to success screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (context) => PaymentSuccessScreen(
                  event: widget.event,
                  ticketType: widget.ticketType,
                  quantity: widget.quantity,
                  tickets: tickets,
                ),
          ),
        );
      } else {
        throw Exception('Payment failed or was cancelled.');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
