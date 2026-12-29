class AppUser {
  final String name;
  final String email;
  final String university;

  const AppUser({
    required this.name,
    required this.email,
    required this.university,
  });

  String get firstName => name.split(' ').first;

  // First letter of the first two names, for the avatar.
  String get initials {
    final words = name.split(' ').where((word) => word.isNotEmpty).take(2);
    return words.map((word) => word[0].toUpperCase()).join();
  }
}
