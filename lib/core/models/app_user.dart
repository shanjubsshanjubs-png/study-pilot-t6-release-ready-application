enum UserRole { student, mentor }

extension UserRoleLabel on UserRole {
  String get label => this == UserRole.student ? 'Student' : 'Mentor';
}

class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.role,
  });

  final String name;
  final String email;
  final UserRole role;
}
