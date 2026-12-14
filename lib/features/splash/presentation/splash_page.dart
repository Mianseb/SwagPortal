import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:swagportal/features/auth/presentation/auth_bloc.dart';
import 'package:swagportal/features/splash/presentation/widgets/splash_scene_painter.dart';
import 'package:swagportal/features/splash/presentation/widgets/splash_timeline.dart';

/// Keeps the native splash visible first, then presents the branded Flutter
/// splash while the authentication/session bootstrap completes.
///
/// The animated splash plays whole van-loading cycles. It never ends before
/// [SplashTimeline.minimumCycles] cycles have finished and the authentication
/// bootstrap is ready, and it always ends after the last cycle
/// ([SplashTimeline.maximumCycles]) so a slow dependency cannot block the
/// application indefinitely. The splash only ever ends right after a van has
/// driven away, never in the middle of loading a package.
class SplashGate extends StatefulWidget {
  const SplashGate({required this.child, super.key});

  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
  }

class _SplashGateState extends State<SplashGate> {
  /// Hard safety net in case the animation can never complete.
  static const _safetyDuration = Duration(seconds: 10);

  Timer? _safetyTimer;
  int _completedCycles = 0;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _safetyTimer = Timer(_safetyDuration, () {
      if (!mounted || !_showSplash) return;
      setState(() => _showSplash = false);
    });
  }

  bool _isAuthReady(AuthState state) =>
      state is AuthAuthenticated ||
      state is AuthUnauthenticated ||
      state is AuthFailureState;

  void _tryFinish() {
    if (!_showSplash || !mounted) return;

    final reachedMaximum = _completedCycles >= SplashTimeline.maximumCycles;
    final reachedMinimum = _completedCycles >= SplashTimeline.minimumCycles;
    final authReady = _isAuthReady(context.read<AuthBloc>().state);

    if (reachedMaximum || (reachedMinimum && authReady)) {
      setState(() => _showSplash = false);
    }
  }

  /// Called by the splash every time a van has fully left the screen.
  /// Returns whether the splash should keep playing.
  bool _handleCycleCompleted(int completedCycles) {
    _completedCycles = completedCycles;
    _tryFinish();
    return _showSplash;
  }

  @override
  void dispose() {
    _safetyTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authReady = _isAuthReady(context.watch<AuthBloc>().state);

    // Authentication may finish while a cycle is still playing; the splash
    // then ends at the next cycle boundary. If it finished while the animation
    // was waiting, check again outside the build phase.
    if (authReady && _showSplash) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryFinish());
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        reverseDuration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: <Widget>[
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        ),
        child: _showSplash
            ? SwagSplashScreen(
                key: const ValueKey<String>('swag-splash'),
                onCycleCompleted: _handleCycleCompleted,
              )
            : KeyedSubtree(
                key: const ValueKey<String>('application'),
                child: widget.child,
              ),
      ),
    );
  }
}

/// Premium animated Flutter splash shown after the platform-native splash.
///
/// Deep navy background, the Amazon | Swag lockup and a curved road. A Swag
/// van waits at the centre of the road while a package travels along a curve
/// into its cargo area; the van then follows the road to the right and a new
/// van appears at the same loading position for the next package.
class SwagSplashScreen extends StatefulWidget {
  const SwagSplashScreen({this.onCycleCompleted, super.key});

  /// Reports the number of completed van cycles. Return `false` to freeze the
  /// animation (the splash is about to be dismissed).
  final bool Function(int completedCycles)? onCycleCompleted;

  static const String lockupAsset = 'assets/branding/amazon_swag_splash_logo.png';

  @override
  State<SwagSplashScreen> createState() => _SwagSplashScreenState();
}

class _SwagSplashScreenState extends State<SwagSplashScreen>
    with SingleTickerProviderStateMixin {
  static const _background = Color(0xFF071A33);
  static const _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: _background,
    systemNavigationBarColor: _background,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  late final AnimationController _controller;
  late final CurvedAnimation _introCurve;
  late final Animation<double> _logoScale;
  late final SplashScenePainter _painter;
  late final bool _reducedMotion;

  final List<Timer> _reducedMotionTimers = <Timer>[];
  int _reportedCycles = 0;

  @override
  void initState() {
    super.initState();

    _reducedMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;

    _controller = AnimationController(
      vsync: this,
      duration: SplashTimeline.duration,
    );

    _introCurve = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        0,
        SplashTimeline.logoFadeSeconds / SplashTimeline.totalSeconds,
        curve: Curves.easeOut,
      ),
    );
    _logoScale = Tween<double>(begin: 0.96, end: 1).animate(_introCurve);

    _painter = SplashScenePainter(
      timeline: _controller,
      parked: _reducedMotion,
    );

    if (_reducedMotion) {
      // No travelling vehicles: show the static design and finish quickly.
      _controller.value = 1;
      _reducedMotionTimers
        ..add(Timer(const Duration(milliseconds: 1500), () => _report(2)))
        ..add(Timer(const Duration(milliseconds: 3800), () => _report(3)));
    } else {
      _controller
        ..addListener(_onTick)
        ..addStatusListener(_onStatus)
        ..forward();
    }
  }

  void _onTick() {
    final elapsed = _controller.value * SplashTimeline.totalSeconds;
    _report(SplashTimeline.completedCycles(elapsed));
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _report(SplashTimeline.maximumCycles);
    }
  }

  void _report(int completedCycles) {
    if (!mounted || completedCycles <= _reportedCycles) return;
    _reportedCycles = completedCycles;
    final keepPlaying = widget.onCycleCompleted?.call(completedCycles) ?? true;
    if (!keepPlaying) _controller.stop();
  }

  @override
  void dispose() {
    for (final timer in _reducedMotionTimers) {
      timer.cancel();
    }
    _controller
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus);
    _introCurve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: ColoredBox(
        color: _background,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final logoWidth = (width * 0.751).clamp(0.0, 340.0).toDouble();

            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                // Curved road, packages and van.
                FadeTransition(
                  opacity: _introCurve,
                  child: ExcludeSemantics(
                    child: RepaintBoundary(
                      child: CustomPaint(painter: _painter),
                    ),
                  ),
                ),

                // Amazon | Swag branding in the upper-middle area.
                Positioned(
                  top: height * 0.36,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: FadeTransition(
                      opacity: _introCurve,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: Image.asset(
                          SwagSplashScreen.lockupAsset,
                          width: logoWidth,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          semanticLabel: 'Amazon Swag',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
