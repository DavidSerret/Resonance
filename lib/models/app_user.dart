class AppUser {
  final int? id; // null until it is saved in the database
  final String name;
  final String email;
  final String university;

  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.university,
  });

  // Builds a user from a row of the users table.
  factory AppUser.fromMap(Map<String, Object?> row) {
    return AppUser(
      id: row['id'] as int,
      name: row['name'] as String,
      email: row['email'] as String,
      university: row['university'] as String,
    );
  }

  String get firstName => name.split(' ').first;

  // First letter of the first two names, for the avatar.
  String get initials {
    final words = name.split(' ').where((word) => word.isNotEmpty).take(2);
    return words.map((word) => word[0].toUpperCase()).join();
  }
}
