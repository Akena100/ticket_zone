class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? profileImageUrl;
  final DateTime createdAt;
  final String? notificationId;
  final bool isOrganizer;
  final OrganizerProfile? organizerProfile;
  final List<String> interests;

  AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.profileImageUrl,
    required this.createdAt,
    this.notificationId,
    this.isOrganizer = false,
    this.organizerProfile,
    this.interests = const [],
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'],
    fullName: json['fullName'],
    email: json['email'],
    phoneNumber: json['phoneNumber'],
    profileImageUrl: json['profileImageUrl'],
    createdAt: DateTime.parse(json['createdAt']),
    notificationId: json['notificationId'] as String?,
    isOrganizer: json['isOrganizer'] ?? false,
    organizerProfile:
        json['organizerProfile'] != null
            ? OrganizerProfile.fromJson(json['organizerProfile'])
            : null,
    interests: List<String>.from(json['interests'] ?? []),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phoneNumber': phoneNumber,
    'profileImageUrl': profileImageUrl,
    'createdAt': createdAt.toIso8601String(),
    'notificationId': notificationId,
    'isOrganizer': isOrganizer,
    'organizerProfile': organizerProfile?.toJson(),
    'interests': interests,
  };
}

class OrganizerProfile {
  final String companyName;
  final String? companyLogoUrl;
  final String bankName;
  final String branchName;
  final String accountNumber;
  final String accountOwnerName;
  final String? companyDescription;
  final String? website;
  final List<String> organizerCategories;
  final bool isVerified;

  OrganizerProfile({
    required this.companyName,
    this.companyLogoUrl,
    required this.bankName,
    required this.branchName,
    required this.accountNumber,
    required this.accountOwnerName,
    this.companyDescription,
    this.website,
    this.organizerCategories = const [],
    this.isVerified = false,
  });

  factory OrganizerProfile.fromJson(Map<String, dynamic> json) =>
      OrganizerProfile(
        companyName: json['companyName'],
        companyLogoUrl: json['companyLogoUrl'],
        bankName: json['bankName'],
        branchName: json['branchName'],
        accountNumber: json['accountNumber'],
        accountOwnerName: json['accountOwnerName'],
        companyDescription: json['companyDescription'],
        website: json['website'],
        organizerCategories: List<String>.from(
          json['organizerCategories'] ?? [],
        ),
        isVerified: json['isVerified'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'companyName': companyName,
    'companyLogoUrl': companyLogoUrl,
    'bankName': bankName,
    'branchName': branchName,
    'accountNumber': accountNumber,
    'accountOwnerName': accountOwnerName,
    'companyDescription': companyDescription,
    'website': website,
    'organizerCategories': organizerCategories,
    'isVerified': isVerified,
  };
}
