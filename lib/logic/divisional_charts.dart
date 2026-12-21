import 'package:jyotish/analysis.dart';
import 'package:jyotish/core.dart';
import '../data/models.dart';

/// Thin adapter delegating Divisional Chart (Varga) calculation and Amsha
/// deity lookup directly to `package:jyotish`'s [DivisionalChartService].
class DivisionalCharts {
  static DivisionalChartService? _service;

  /// Calculate all divisional charts supported by `DivisionalChartType`
  /// (including D-1..D-60, D-81, D-108, D-150, and D-249).
  static Map<String, DivisionalChartData> calculateAllCharts(
    VedicChart chart, {
    VargaConfiguration? config,
  }) {
    _service ??= DivisionalChartService();

    final result = <String, DivisionalChartData>{};
    for (final type in DivisionalChartType.values) {
      final code = type.code.toUpperCase().replaceFirst('D', 'D-');
      final dChart = _service!.calculateDivisionalChart(
        chart,
        type,
        config: config,
      );
      result[code] = _mapToData(dChart, type);
    }
    return result;
  }

  static DivisionalChartData _mapToData(
    VedicChart dChart,
    DivisionalChartType type,
  ) {
    final positions = <String, double>{};
    dChart.planets.forEach((planet, info) {
      final planetName = planet.toString().split('.').last;
      final formattedName =
          planetName[0].toUpperCase() + planetName.substring(1);
      positions[formattedName] = info.longitude;
    });
    positions['Rahu'] = dChart.rahu.longitude;
    positions['Ketu'] = dChart.ketu.longitude;

    return DivisionalChartData(
      code: type.code.toUpperCase().replaceFirst('D', 'D-'),
      name: type.name,
      description: type.significance,
      positions: positions,
      ascendantSign: (dChart.ascendant / 30).floor(),
    );
  }

  /// Delegates Amsha / presiding deity lookup to [DivisionalChartService.getAmshaInfo].
  static String getAmshaDeity(String code, double longitude) {
    _service ??= DivisionalChartService();
    final normalized = code.replaceAll('-', '').toUpperCase();
    for (final type in DivisionalChartType.values) {
      if (type.code.toUpperCase() == normalized) {
        return _service!.getAmshaInfo(type, longitude).deity;
      }
    }
    return _service!.getAmshaInfo(DivisionalChartType.d9, longitude).deity;
  }

  /// Calculates side-by-side method variants for a supported varga code.
  static Map<String, DivisionalChartData> calculateVariants(
    VedicChart chart,
    String code,
  ) {
    _service ??= DivisionalChartService();
    final out = <String, DivisionalChartData>{};

    DivisionalChartData build(
      DivisionalChartType type,
      VargaConfiguration cfg,
    ) => _mapToData(
      _service!.calculateDivisionalChart(chart, type, config: cfg),
      type,
    );

    switch (code) {
      case 'D-2':
        for (final m in HoraMethod.values) {
          out[m.name] = build(
            DivisionalChartType.d2,
            VargaConfiguration(horaMethod: m),
          );
        }
      case 'D-3':
        for (final m in DrekkanaMethod.values) {
          out[m.name] = build(
            DivisionalChartType.d3,
            VargaConfiguration(drekkanaMethod: m),
          );
        }
      case 'D-9':
        for (final m in NavamshaMethod.values) {
          out[m.name] = build(
            DivisionalChartType.d9,
            VargaConfiguration(navamshaMethod: m),
          );
        }
      case 'D-10':
        for (final m in DashamshaMethod.values) {
          out[m.name] = build(
            DivisionalChartType.d10,
            VargaConfiguration(dashamshaMethod: m),
          );
        }
      default:
        break;
    }
    return out;
  }

  /// Get zodiac sign name from index (0-11).
  static String getSignName(int sign) => AstrologyConstants.getSignName(sign);

  /// Get sign lord.
  static String getSignLord(int sign) =>
      AstrologyConstants.getSignLord(sign).displayName;
}
