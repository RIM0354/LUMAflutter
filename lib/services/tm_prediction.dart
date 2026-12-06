class TmPrediction {
  final String label;
  final double probability;
  final double secondProbability;
  final String summary;

  const TmPrediction({
    required this.label,
    required this.probability,
    required this.secondProbability,
    required this.summary,
  });
}
