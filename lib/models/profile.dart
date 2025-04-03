class Profile {
  final String id;
  final String? fullName;
  final String currency;
  final DateTime createdAt;

  const Profile({
    required this.id,
    this.fullName,
    this.currency = '\$',
    required this.createdAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json['id'] as String,
        fullName: json['full_name'] as String?,
        currency: (json['currency'] as String?) ?? '\$',
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
