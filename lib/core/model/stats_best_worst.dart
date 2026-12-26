(int best, int worst) bestWorst(
  Iterable<int> totals, {
  required bool winnerHighest,
}) {
  final values = totals.toList();
  if (values.isEmpty) return (0, 0);
  final lowest = values.reduce((a, b) => a < b ? a : b);
  final highest = values.reduce((a, b) => a > b ? a : b);
  return winnerHighest ? (highest, lowest) : (lowest, highest);
}
