class DailyChallenge {
  const DailyChallenge({
    required this.id,
    required this.topic,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String topic;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}
