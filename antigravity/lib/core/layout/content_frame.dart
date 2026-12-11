import 'package:flutter/material.dart';

import 'breakpoints.dart';

/// Centers content within a responsive max width and Material 3 margins:
/// - padding: 16dp on compact, 24dp from medium, 32dp from large
/// - [wideMaxWidth] (1200dp) for grids and dashboards
/// - [narrowMaxWidth] (840dp) for single-column text, forms, and detail views
class ContentFrame extends StatelessWidget {
  static const double wideMaxWidth = 1200;
  static const double narrowMaxWidth = 840;

  /// Target max width for body copy, descriptions, and card subtitles so lines
  /// remain within roughly 40–60 characters across wide viewports.
  static const double readableTextMaxWidth = 460;

  final Widget child;
  final double maxWidth;
  final double verticalPadding;

  const ContentFrame({
    super.key,
    required this.child,
    this.maxWidth = wideMaxWidth,
    this.verticalPadding = 0,
  });

  const ContentFrame.wide({
    super.key,
    required this.child,
    this.verticalPadding = 0,
  }) : maxWidth = wideMaxWidth;

  const ContentFrame.narrow({
    super.key,
    required this.child,
    this.verticalPadding = 0,
  }) : maxWidth = narrowMaxWidth;

  @override
  Widget build(BuildContext context) {
    return BreakpointBuilder(
      builder: (context, sizeClass) {
        return Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: sizeClass.horizontalPadding,
              vertical: verticalPadding,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: SizedBox(
                width: double.infinity,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Constrains body copy, descriptions, and subtitles to ~40–60 characters
/// per line on wide screens without altering the Material 3 type scale.
class ReadableText extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ReadableText({
    super.key,
    required this.child,
    this.maxWidth = ContentFrame.readableTextMaxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
  }
}
