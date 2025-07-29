import 'package:flutter/material.dart';

class TicketZoneHeader extends StatelessWidget {
  const TicketZoneHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: const [
          TicketCard(
            title: "This Week",
            subtitle: "28 events",
            icon: Icons.calendar_today,
            iconBgColor: Color(0xFF1DA1F2), // blue
          ),
          TicketCard(
            title: "New shows",
            subtitle: "8 events",
            icon: Icons.campaign,
            iconBgColor: Color(0xFF9B59B6), // purple
          ),
          TicketCard(
            title: "Late night",
            subtitle: "15 events",
            icon: Icons.nightlight_round,
            iconBgColor: Color(0xFFE67E22), // orange
          ),
          TicketCard(
            title: "Popular",
            subtitle: "36 events",
            icon: Icons.trending_up,
            iconBgColor: Color(0xFF2ECC71), // green
          ),
        ],
      ),
    );
  }
}

class TicketCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBgColor;

  const TicketCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12, top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
