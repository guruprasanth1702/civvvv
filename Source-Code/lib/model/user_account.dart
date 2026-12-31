class UserAccount {
  const UserAccount({
    required this.id,
    required this.displayName,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    required this.createdAt,
    this.isGuest = false,
  });

  static const String guestId = 'guest';

  final String id;
  final String displayName;
  final String email;
  final String passwordHash;
  final String passwordSalt;
  final DateTime createdAt;
  final bool isGuest;

  factory UserAccount.guest() {
    return UserAccount(
      id: guestId,
      displayName: 'Guest',
      email: '',
      passwordHash: '',
      passwordSalt: '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      isGuest: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'passwordHash': passwordHash,
      'passwordSalt': passwordSalt,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
      passwordSalt: json['passwordSalt'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
