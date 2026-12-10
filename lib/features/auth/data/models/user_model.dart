import '../../domain/entities/user.dart';

class UserModel {
  const UserModel({required this.user, required this.passwordHash, required this.passwordSalt});

  final User user;
  final String passwordHash;
  final String passwordSalt;

  factory UserModel.fromMap(Map<String, Object?> map) => UserModel(
        user: User(
          id: map['id']! as int,
          name: map['name']! as String,
          email: map['email']! as String,
          role: UserRole.fromName(map['role']! as String),
          createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
        ),
        passwordHash: map['password_hash']! as String,
        passwordSalt: map['password_salt']! as String,
      );
}
