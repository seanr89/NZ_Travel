class CompletionSummary {
  const CompletionSummary({required this.completed, required this.total});

  final int completed;
  final int total;

  double get fraction => total == 0 ? 0.0 : completed / total;

  int get percentage => (fraction * 100).round();

  bool get isComplete => total > 0 && completed >= total;
}
