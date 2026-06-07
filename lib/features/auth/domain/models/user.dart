class AppUser {
  final int id;
  final String email;
  final String firstname;
  final String lastname;
  final String theme;

  const AppUser({
    required this.id,
    required this.email,
    required this.firstname,
    required this.lastname,
    this.theme = 'light',
  });

  static AppUser get defaultUser => const AppUser(
    id: 1,
    email: 'student@urfu.ru',
    firstname: 'Студент',
    lastname: 'УрФУ',
  );
}
