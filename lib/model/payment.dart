class Payment {
  final String id;
  final String orderId;
  final String paymentGateway;
  final String transactionId;
  final double amount;
  final String status;
  final DateTime timestamp;

  Payment({
    required this.id,
    required this.orderId,
    required this.paymentGateway,
    required this.transactionId,
    required this.amount,
    required this.status,
    required this.timestamp,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    id: json['id'],
    orderId: json['orderId'],
    paymentGateway: json['paymentGateway'],
    transactionId: json['transactionId'],
    amount: json['amount'].toDouble(),
    status: json['status'],
    timestamp: DateTime.parse(json['timestamp']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'orderId': orderId,
    'paymentGateway': paymentGateway,
    'transactionId': transactionId,
    'amount': amount,
    'status': status,
    'timestamp': timestamp.toIso8601String(),
  };
}
