import 'package:flutter/material.dart';

/// Material 3 window size classes:
/// - compact: < 600dp
/// - medium: 600..839dp
/// - expanded: 840..1199dp
/// - large: 1200..1599dp
/// - extraLarge: >= 1600dp
enum WindowSizeClass {
  compact,
  medium,
  expanded,
  large,
  extraLarge;

  static WindowSizeClass fromWidth(double width) {
    if (width < 600) return WindowSizeClass.compact;
    if (width < 840) return WindowSizeClass.medium;
    if (width < 1200) return WindowSizeClass.expanded;
    if (width < 1600) return WindowSizeClass.large;
    return WindowSizeClass.extraLarge;
  }

  bool get isCompact => this == WindowSizeClass.compact;
  bool get isMediumOrLarger => this != WindowSizeClass.compact;
  bool get isExpandedOrLarger =>
      this == WindowSizeClass.expanded ||
      this == WindowSizeClass.large ||
      this == WindowSizeClass.extraLarge;

  int get gridColumns => switch (this) {
        WindowSizeClass.compact => 2,
        WindowSizeClass.medium => 3,
        WindowSizeClass.expanded => 4,
        WindowSizeClass.large || WindowSizeClass.extraLarge => 5,
      };

  double get horizontalPadding => switch (this) {
        WindowSizeClass.compact => 16.0,
        WindowSizeClass.medium || WindowSizeClass.expanded => 24.0,
        WindowSizeClass.large || WindowSizeClass.extraLarge => 32.0,
      };
}

/// Top-level convenience alias for [WindowSizeClass.fromWidth].
WindowSizeClass fromWidth(double width) => WindowSizeClass.fromWidth(width);

/// Reads the [WindowSizeClass] from [LayoutBuilder] constraints.
class BreakpointBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, WindowSizeClass sizeClass)
      builder;

  const BreakpointBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        return builder(context, WindowSizeClass.fromWidth(width));
      },
    );
  }
}
