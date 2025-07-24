import 'dart:math';

class StatsHelper {
  double evaluatePlayerStrength({
    required double winRate, // от 0 до 100
    required int matches,
  }) {
    // Считаем надёжность (log для сглаживания, +1 чтобы избежать log(0))
    final reliabilityFactor = (matches > 0) ? (log(matches + 1) / log(10)) : 0;

    // Общий скор: winrate с весом
    final score = winRate * reliabilityFactor;

    return score; // Чем выше, тем "сильнее"
  }
}
