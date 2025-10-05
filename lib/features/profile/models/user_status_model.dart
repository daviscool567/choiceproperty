class UserStatsModel {
  final int propertiesViewed;
  final int propertiesLoved;
  final int propertiesBooked;

  UserStatsModel({
    required this.propertiesViewed,
    required this.propertiesLoved,
    required this.propertiesBooked,
  });

  factory UserStatsModel.fromJson(Map<String, dynamic> json) {
    return UserStatsModel(
      propertiesViewed: json['propertiesViewed'] ?? 0,
      propertiesLoved: json['propertiesLoved'] ?? 0,
      propertiesBooked: json['propertiesBooked'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'propertiesViewed': propertiesViewed,
      'propertiesLoved': propertiesLoved,
      'propertiesBooked': propertiesBooked,
    };
  }
}
