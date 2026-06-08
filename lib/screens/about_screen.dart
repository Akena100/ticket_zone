import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 24),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.circular(60),
            ),
            child: const Icon(
              Icons.airplane_ticket,
              size: 60,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Ticket Zone',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Version 1.0.0',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const Text(
            'About Us',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ticket Zone is a mobile application that allows users to browse, discover, and purchase tickets for various events including concerts, conferences, sports events, and more. We aim to make event discovery and ticketing seamless and convenient for everyone.',
            style: TextStyle(height: 1.6, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          const Text(
            'Our Mission',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'To revolutionize the way people discover and experience events by providing a user-friendly platform that connects event organizers with enthusiastic attendees.',
            style: TextStyle(height: 1.6, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          const Text(
            'Contact Information',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'Email: info@ticketzone.com\nPhone: +256 700 000000\nWebsite: www.ticketzone.com',
            style: TextStyle(height: 1.8),
          ),
          const SizedBox(height: 24),
          const Text(
            'Follow Us',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.facebook),
                onPressed: () {},
                color: Colors.deepPurple,
              ),
              IconButton(
                icon: const Icon(Icons.email),
                onPressed: () {},
                color: Colors.deepPurple,
              ),
              IconButton(
                icon: const Icon(Icons.language),
                onPressed: () {},
                color: Colors.deepPurple,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            '© 2024 Ticket Zone. All rights reserved.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
