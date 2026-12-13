import 'dart:io';

import 'package:ethio_greg_dual_calendar/conversion.dart' as conversion;
import 'package:ethio_greg_dual_calendar/formatting.dart' as formatting;
import 'package:ethio_greg_dual_calendar/holidays.dart' as holidays;
import 'package:ethio_greg_dual_calendar/widgets.dart' as widgets;
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_test/flutter_test.dart';

/// The package's files, keyed by path under lib/, with what each imports and
/// exports, resolved to other paths under lib/ (or kept as `package:` URIs
/// for other packages).
class _Graph {
  _Graph() {
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final path = f.path.substring('lib/'.length);
      final source = f.readAsStringSync();
      imports[path] = _uris(source, 'import', path);
      exports[path] = _uris(source, 'export', path);
    }
  }

  final imports = <String, Set<String>>{};
  final exports = <String, Set<String>>{};

  static Set<String> _uris(String source, String keyword, String from) {
    final found = RegExp("^$keyword '([^']+)'", multiLine: true)
        .allMatches(source)
        .map((m) => m[1]!);
    return {for (final uri in found) _resolve(uri, from)};
  }

  static String _resolve(String uri, String from) {
    const own = 'package:ethio_greg_dual_calendar/';
    if (uri.startsWith(own)) return uri.substring(own.length);
    if (uri.startsWith('package:') || uri.startsWith('dart:')) return uri;
    final dir =
        from.contains('/') ? from.substring(0, from.lastIndexOf('/')) : '';
    return Uri.parse(dir.isEmpty ? uri : '$dir/$uri').normalizePath().path;
  }

  /// Every file [entry] depends on, through imports and exports alike.
  Set<String> reachable(String entry) {
    final seen = <String>{};
    void visit(String path) {
      if (!seen.add(path)) return;
      for (final next in {...?imports[path], ...?exports[path]}) {
        visit(next);
      }
    }

    visit(entry);
    return seen;
  }

  /// The source files whose declarations [entry] makes public.
  Set<String> exported(String entry) {
    final out = <String>{};
    void visit(String path) {
      for (final next in exports[path] ?? const <String>{}) {
        if (next.startsWith('src/')) {
          out.add(next);
        } else {
          visit(next);
        }
      }
    }

    visit(entry);
    return out;
  }
}

void main() {
  final graph = _Graph();

  group('pure-Dart layers never reach Flutter', () {
    // The point of these entry points: a host that only needs dates or
    // holidays can see, and rely on, the fact that none of it is UI code.
    for (final entry in [
      'conversion.dart',
      'formatting.dart',
      'holidays.dart'
    ]) {
      test(entry, () {
        final flutter = graph
            .reachable(entry)
            .where((uri) => uri.startsWith('package:flutter'));
        expect(flutter, isEmpty);
      });
    }
  });

  test('the main import still exports everything it did in 0.1.x', () {
    final everySource = graph.imports.keys
        .where((p) => p.startsWith('src/'))
        // Internal JDN helpers have never been public.
        .where((p) => p != 'src/julian_day.dart')
        .toSet();
    expect(graph.exported('ethio_greg_dual_calendar.dart'), everySource);
  });

  test(
      'the four layers together cover the main import, without overlap '
      'beyond the documented re-exports', () {
    final layers = {
      for (final l in ['conversion', 'formatting', 'holidays', 'widgets'])
        l: graph.exported('$l.dart'),
    };
    expect(
      layers.values.expand((s) => s).toSet(),
      graph.exported('ethio_greg_dual_calendar.dart'),
    );
    // formatting re-exports conversion; widgets re-exports formatting.
    expect(layers['formatting']!.containsAll(layers['conversion']!), isTrue);
    expect(layers['widgets']!.containsAll(layers['formatting']!), isTrue);
    expect(layers['holidays']!.intersection(layers['widgets']!), isEmpty);
  });

  test('each layer exposes its headline types', () {
    // Compiles only if the names are exported where the docs say.
    expect(
      conversion.EthiopianDate.fromGregorian(DateTime(2024, 9, 11)),
      const conversion.EthiopianDate(2017, 1, 1),
    );
    expect(conversion.GeezNumerals.parse('፳፻፲፮'), 2016);
    expect(conversion.CalendarSystem.fromString('ethiopian'),
        conversion.CalendarSystem.ethiopian);

    const config = formatting.EthioCalendarConfig(
      calendar: formatting.CalendarSystem.ethiopian,
      l10n: formatting.CalendarL10n.am,
    );
    expect(config.monthYear(DateTime(2024, 9, 11)), 'መስከረም 2017');

    expect(
      holidays.EthiopianHolidays.statutory.isWorkFree(DateTime(2026, 9, 11)),
      isTrue,
    );

    const scope = widgets.EthioCalendarScope(config: config, child: SizedBox());
    expect(scope.config, config);
  });
}
