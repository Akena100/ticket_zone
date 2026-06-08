class Orders {
  final String id;
  final String userId;
  final String eventId;
  final String ticketTypeId;
  final int quantity;
  final double totalAmount;
  final String currency;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Orders({
    required this.id,
    required this.userId,
    required this.eventId,
    required this.ticketTypeId,
    required this.quantity,
    required this.totalAmount,
    required this.currency,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
  factory Orders.fromJson(Map<String, dynamic> json) => Orders(
    id: json['id'],
    userId: json['userId'],
    eventId: json['eventId'],
    ticketTypeId: json['ticketTypeId'],
    quantity: json['quantity'],
    totalAmount: json['totalAmount'].toDouble(),
    currency: json['currency'],
    status: json['status'],
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'eventId': eventId,
    'ticketTypeId': ticketTypeId,
    'quantity': quantity,
    'totalAmount': totalAmount,
    'currency': currency,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}
