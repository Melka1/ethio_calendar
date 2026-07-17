import 'package:ethio_greg_dual_calendar/src/app_date.dart';
import 'package:ethio_greg_dual_calendar/src/config.dart';
import 'package:flutter/widgets.dart';

/// Injects an [EthioCalendarConfig] into a widget subtree, overriding the
/// global `AppDate.config` for this package's widgets below it.
///
/// Without a scope, widgets fall back to the global configuration, so most
/// apps never need this. Use it to render part of the tree in a different
/// calendar or language — e.g. both systems side by side:
///
/// ```dart
/// Row(children: [
///   EthioCalendarScope(
///     config: const EthioCalendarConfig(),
///     child: MonthCalendar(...),
///   ),
///   EthioCalendarScope(
///     config: const EthioCalendarConfig(
///       calendar: CalendarSystem.ethiopian,
///       l10n: CalendarL10n.am,
///     ),
///     child: MonthCalendar(...),
///   ),
/// ])
/// ```
class EthioCalendarScope extends InheritedWidget {
  /// Provides [config] to descendants.
  const EthioCalendarScope({
    required this.config,
    required super.child,
    super.key,
  });

  /// The configuration for this subtree.
  final EthioCalendarConfig config;

  /// The nearest enclosing scope's configuration, or the global
  /// `AppDate.config` when there is none.
  ///
  /// Note: reads of the global fallback are not reactive — hosts change
  /// `AppDate.config` on a settings update and rebuild the tree, per the
  /// package's runtime-switching model.
  static EthioCalendarConfig of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<EthioCalendarScope>()
          ?.config ??
      AppDate.config;

  @override
  bool updateShouldNotify(EthioCalendarScope oldWidget) =>
      config != oldWidget.config;
}
