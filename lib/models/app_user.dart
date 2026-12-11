/// The person who is logged in.
class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
  });

  final int id;
  final String fullName;
  final String email;
  final String role;

  String get firstName {
    final List<String> parts = fullName.trim().split(' ');
    return parts.isEmpty || parts.first.isEmpty ? 'there' : parts.first;
  }

  /// Two letters for the profile picture, for example "MA".
  String get initials {
    final List<String> parts =
        fullName.trim().split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory AppUser.fromMap(Map<String, Object?> map) {
    return AppUser(
      id: map['id'] as int,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      role: map['role'] as String,
    );
  }
}
