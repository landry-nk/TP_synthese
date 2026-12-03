class AuthUser {
  const AuthUser({
    required this.id,
    required this.displayName,
    required this.email,
  });

  final int id;
  final String displayName;
  final String email;
}

class AccountRecord {
  const AccountRecord({
    required this.user,
    required this.passwordHash,
    required this.salt,
  });

  final AuthUser user;
  final String passwordHash;
  final String salt;

  Map<String, Object?> toMap() => {
    'id': user.id == 0 ? null : user.id,
    'display_name': user.displayName,
    'email': user.email,
    'password_hash': passwordHash,
    'salt': salt,
  };

  factory AccountRecord.fromMap(Map<String, Object?> map) => AccountRecord(
    user: AuthUser(
      id: map['id']! as int,
      displayName: map['display_name']! as String,
      email: map['email']! as String,
    ),
    passwordHash: map['password_hash']! as String,
    salt: map['salt']! as String,
  );
}
