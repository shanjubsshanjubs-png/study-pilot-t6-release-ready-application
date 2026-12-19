class StudentSummary {
  const StudentSummary({
    required this.name,
    required this.completed,
    required this.total,
  });

  final String name;
  final int completed;
  final int total;

  double get progress => total == 0 ? 0 : completed / total;
}
