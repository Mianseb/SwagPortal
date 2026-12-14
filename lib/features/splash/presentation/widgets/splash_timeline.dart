import 'package:flutter/foundation.dart';

/// Timing of one van-loading cycle in the splash animation.
///
/// Every value is expressed in seconds from the start of the splash timeline.
@immutable
class SplashCycle {
  const SplashCycle({
    required this.vanAppears,
    required this.packageStarts,
    required this.packageEnters,
    required this.vanLeaves,
    required this.vanGone,
  });

  /// The van fades in at the fixed loading position.
  final double vanAppears;

  /// The package becomes visible on the left of the road.
  final double packageStarts;

  /// The package has travelled behind the van's cargo body and is hidden.
  final double packageEnters;

  /// The van starts driving away along the curve to the right.
  final double vanLeaves;

  /// The van has left the screen.
  final double vanGone;
}

/// The approved splash timeline: three van-loading cycles with slightly
/// varied timing so the sequence never feels mechanical.
abstract final class SplashTimeline {
  /// Logo and road fade-in at the very start.
  static const double logoFadeSeconds = 0.8;

  /// Fade/scale-in of every new van at the loading position.
  static const double vanAppearSeconds = 0.35;

  static const List<SplashCycle> cycles = <SplashCycle>[
    SplashCycle(
      vanAppears: 0.8,
      packageStarts: 1.2,
      packageEnters: 1.85,
      vanLeaves: 2.15,
      vanGone: 2.75,
    ),
    SplashCycle(
      vanAppears: 3.1,
      packageStarts: 3.5,
      packageEnters: 4.08,
      vanLeaves: 4.33,
      vanGone: 4.88,
    ),
    SplashCycle(
      vanAppears: 5.2,
      packageStarts: 5.6,
      packageEnters: 6.3,
      vanLeaves: 6.58,
      vanGone: 7.18,
    ),
  ];

  /// The splash never ends before this many cycles have completed.
  static const int minimumCycles = 2;

  static int get maximumCycles => cycles.length;

  static const double totalSeconds = 7.18;
  static const Duration duration = Duration(milliseconds: 7180);

  /// Number of cycles whose van has fully left the screen at [elapsedSeconds].
  static int completedCycles(double elapsedSeconds) {
    var count = 0;
    for (final cycle in cycles) {
      if (elapsedSeconds >= cycle.vanGone) count++;
    }
    return count;
  }
}
