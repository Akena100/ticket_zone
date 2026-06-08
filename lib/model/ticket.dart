import 'package:cloud_firestore/cloud_firestore.dart';

class Ticket {
  final String id;
  final String userId;
  final String orderId;
  final String eventId;
  final String ticketTypeId;
  final bool isUsed;
  final DateTime? usedAt;
  final DateTime issuedAt;
  final String? qrCodeImageUrl;
  Ticket({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.eventId,
    required this.ticketTypeId,
    required this.isUsed,
    this.usedAt,
    required this.issuedAt,
    this.qrCodeImageUrl,
  });
  factory Ticket.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> json = doc.data() as Map<String, dynamic>;
    return Ticket(
      id: doc.id,
      userId: json['userId'],
      orderId: json['orderId'],
      eventId: json['eventId'],
      ticketTypeId: json['ticketTypeId'],
      isUsed: json['isUsed'] ?? false,
      usedAt:
          json['usedAt'] != null
              ? (json['usedAt'] as Timestamp).toDate()
              : null,
      issuedAt: (json['issuedAt'] as Timestamp).toDate(),
      qrCodeImageUrl: json['qrCodeImageUrl'],
    );
  }

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
    id: json['id'],
    userId: json['userId'],
    orderId: json['orderId'],
    eventId: json['eventId'],
    ticketTypeId: json['ticketTypeId'],
    isUsed: json['isUsed'] ?? false,
    usedAt: json['usedAt'] != null ? DateTime.parse(json['usedAt']) : null,
    issuedAt: DateTime.parse(json['issuedAt']),
    qrCodeImageUrl: json['qrCodeImageUrl'],
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'orderId': orderId,
    'eventId': eventId,
    'ticketTypeId': ticketTypeId,
    'isUsed': isUsed,
    'usedAt': usedAt?.toIso8601String(),
    'issuedAt': issuedAt.toIso8601String(),
    'qrCodeImageUrl': qrCodeImageUrl,
  };
}
