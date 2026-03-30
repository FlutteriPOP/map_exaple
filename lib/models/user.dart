class User {
  final String id;
  final String name;
  final String profileImageUrl;
  final double latitude;
  final double longitude;

  User({
    required this.id,
    required this.name,
    required this.profileImageUrl,
    required this.latitude,
    required this.longitude,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      profileImageUrl: json['profileImageUrl'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'profileImageUrl': profileImageUrl,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
