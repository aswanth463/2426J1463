/// Local user profile metadata persisted offline in Filevia.
class UserProfile {
  const UserProfile({
    this.name = '',
    this.email = '',
    this.role = 'Citizen',
    this.region = '',
    this.updatedAt,
  });

  final String name;
  final String email;
  final String role;
  final String region;
  final DateTime? updatedAt;

  bool get isConfigured => name.trim().isNotEmpty || email.trim().isNotEmpty;

  String get displayName =>
      name.trim().isEmpty ? 'Filevia User' : name.trim();

  String get displayEmail =>
      email.trim().isEmpty ? 'Tap Edit Profile to add your email' : email.trim();

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'F';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? role,
    String? region,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      region: region ?? this.region,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'role': role,
        'region': region,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'Citizen',
      region: json['region'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }
}
