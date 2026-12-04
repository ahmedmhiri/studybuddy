/// Splits a saved summary into its bullet lines (markers removed).
List<String> summaryBullets(String raw) {
  return raw
      .split('\n')
      .map((l) => l.trim().replaceFirst(RegExp(r'^[-*•]\s*'), ''))
      .where((l) => l.isNotEmpty)
      .toList();
}
