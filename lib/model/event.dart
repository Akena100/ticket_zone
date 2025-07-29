import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String title;
  final String description;
  final String category;
  final String organizerId;
  final String venue;
  final String location;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final String posterImageUrl;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.organizerId,
    required this.venue,
    required this.location,
    required this.startDateTime,
    required this.endDateTime,
    required this.posterImageUrl,
    required this.isPublished,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    category: json['category'],
    organizerId: json['organizerId'],
    venue: json['venue'],
    location: json['location'],
    startDateTime:
        json['startDateTime'] is Timestamp
            ? (json['startDateTime'] as Timestamp).toDate()
            : DateTime.parse(json['startDateTime']),
    endDateTime:
        json['endDateTime'] is Timestamp
            ? (json['endDateTime'] as Timestamp).toDate()
            : DateTime.parse(json['endDateTime']),
    posterImageUrl: json['posterImageUrl'],
    isPublished: json['isPublished'],
    createdAt:
        json['createdAt'] is Timestamp
            ? (json['createdAt'] as Timestamp).toDate()
            : DateTime.parse(json['createdAt']),
    updatedAt:
        json['updatedAt'] is Timestamp
            ? (json['updatedAt'] as Timestamp).toDate()
            : DateTime.parse(json['updatedAt']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'organizerId': organizerId,
    'venue': venue,
    'location': location,
    'startDateTime': startDateTime.toIso8601String(),
    'endDateTime': endDateTime.toIso8601String(),
    'posterImageUrl': posterImageUrl,
    'isPublished': isPublished,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}
