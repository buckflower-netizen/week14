import 'package:flutter/material.dart';

/// Wraps [child] in a fixed-ratio (`390:844`) smartphone bezel on wide screens.
class MobileFrame extends StatelessWidget {
  const MobileFrame({super.key, required this.child});

  /// Logical phone viewport width (iPhone 14/15 proportion).
  static const double phoneWidth = 390;

  /// Logical phone viewport height (iPhone 14/15 proportion).
  static const double phoneHeight = 844;

  static const double _desktopBreakpoint = 500;
  static const double _bezelPadding = 12;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= _desktopBreakpoint) {
          return child;
        }

        final mediaQuery = MediaQuery.of(context);

        return ColoredBox(
          color: const Color(0xFFE8EEF5),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FittedBox(
                fit: BoxFit.contain,
                child: Container(
                  width: phoneWidth + _bezelPadding * 2,
                  height: phoneHeight + _bezelPadding * 2,
                  padding: const EdgeInsets.all(_bezelPadding),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(46),
                    border: Border.all(
                      color: const Color(0xFF334155),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.24),
                        blurRadius: 32,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: SizedBox(
                      width: phoneWidth,
                      height: phoneHeight,
                      child: Stack(
                        children: [
                          MediaQuery(
                            data: mediaQuery.copyWith(
                              size: const Size(phoneWidth, phoneHeight),
                              padding: const EdgeInsets.only(
                                top: 32,
                                bottom: 14,
                              ),
                            ),
                            child: child,
                          ),
                          const _DynamicIsland(),
                          const _HomeIndicator(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DynamicIsland extends StatelessWidget {
  const _DynamicIsland();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 8,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            width: 96,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 6,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            width: 116,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}
