class TicketType {
  final String id;
  final String eventId;
  final String name;
  final String description;
  final double price;
  final String currency;
  final int quantityAvailable;
  final int quantitySold;
  final DateTime salesStartDate;
  final DateTime salesEndDate;
  final bool isRefundable;

  TicketType({
    required this.id,
    required this.eventId,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.quantityAvailable,
    required this.quantitySold,
    required this.salesStartDate,
    required this.salesEndDate,
    required this.isRefundable,
  });

  factory TicketType.fromJson(Map<String, dynamic> json) => TicketType(
    id: json['id'],
    eventId: json['eventId'],
    name: json['name'],
    description: json['description'],
    price: json['price'].toDouble(),
    currency: json['currency'],
    quantityAvailable: json['quantityAvailable'],
    quantitySold: json['quantitySold'],
    salesStartDate: DateTime.parse(json['salesStartDate']),
    salesEndDate: DateTime.parse(json['salesEndDate']),
    isRefundable: json['isRefundable'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'eventId': eventId,
    'name': name,
    'description': description,
    'price': price,
    'currency': currency,
    'quantityAvailable': quantityAvailable,
    'quantitySold': quantitySold,
    'salesStartDate': salesStartDate.toIso8601String(),
    'salesEndDate': salesEndDate.toIso8601String(),
    'isRefundable': isRefundable,
  };

  TicketType copyWith({
    String? id,
    String? eventId,
    String? name,
    String? description,
    double? price,
    String? currency,
    int? quantityAvailable,
    int? quantitySold,
    DateTime? salesStartDate,
    DateTime? salesEndDate,
    bool? isRefundable,
  }) {
    return TicketType(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      quantityAvailable: quantityAvailable ?? this.quantityAvailable,
      quantitySold: quantitySold ?? this.quantitySold,
      salesStartDate: salesStartDate ?? this.salesStartDate,
      salesEndDate: salesEndDate ?? this.salesEndDate,
      isRefundable: isRefundable ?? this.isRefundable,
    );
  }
}
