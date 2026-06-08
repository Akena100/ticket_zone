import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help Center'),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildFAQTile(
            question: 'How do I purchase tickets?',
            answer:
                'Browse events, select your preferred event, choose tickets, and proceed to checkout to purchase.',
          ),
          _buildFAQTile(
            question: 'Can I cancel my order?',
            answer:
                'Yes, you can cancel your order within 24 hours of purchase for a full refund.',
          ),
          _buildFAQTile(
            question: 'How do I get my tickets?',
            answer:
                'Your tickets will be sent to your email immediately after purchase. You can also view them in the My Tickets section.',
          ),
          _buildFAQTile(
            question: 'What payment methods do you accept?',
            answer: 'We accept credit cards, debit cards, and mobile money payments.',
          ),
          _buildFAQTile(
            question: 'How do I transfer my ticket to someone else?',
            answer:
                'Currently, tickets cannot be transferred. Each ticket is tied to the original buyer.',
          ),
          const SizedBox(height: 24),
          const Text(
            'Contact Support',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text('Email: support@ticketzone.com'),
          const Text('Phone: +256 700 000000'),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement contact support functionality
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
            child: const Text('Send Email'),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQTile({required String question, required String answer}) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(answer),
        ),
      ],
    );
  }
}
