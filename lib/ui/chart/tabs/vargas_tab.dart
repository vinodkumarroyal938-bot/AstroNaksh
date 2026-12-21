import 'package:fluent_ui/fluent_ui.dart';

import '../../../core/chart_customization.dart';
import '../../../core/constants.dart';
import '../../../data/models.dart';
import '../../../logic/divisional_charts.dart';
import '../../styles.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/celestial_widgets.dart';
import '../../widgets/chart_widget.dart';
import '../chart_helpers.dart';
import '../widgets/house_details_panel.dart';

enum _VargasViewMode { study, grid, variant }

class VargasTab extends StatefulWidget {
  const VargasTab({
    super.key,
    required this.data,
    required this.selectedDivisionalChart,
    required this.style,
    required this.onDivisionalChartChanged,
  });

  final CompleteChartData data;
  final String selectedDivisionalChart;
  final ChartStyle style;
  final ValueChanged<String> onDivisionalChartChanged;

  @override
  State<VargasTab> createState() => _VargasTabState();
}

class _VargasTabState extends State<VargasTab> {
  _VargasViewMode _mode = _VargasViewMode.study;

  static const List<String> _allCodes = [
    'D-1',
    'D-2',
    'D-3',
    'D-4',
    'D-7',
    'D-9',
    'D-10',
    'D-12',
    'D-16',
    'D-20',
    'D-24',
    'D-27',
    'D-30',
    'D-40',
    'D-45',
    'D-60',
    'D-81',
    'D-108',
    'D-150',
    'D-249',
  ];

  static const List<String> _variantCodes = ['D-2', 'D-3', 'D-9', 'D-10'];

  @override
  Widget build(BuildContext context) {
    final accent = AppStyles.accentOf(context);
    return SingleChildScrollView(
      padding: ResponsiveHelper.getResponsivePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Divisional Charts (Vargas up to D-108)',
                style: FluentTheme.of(context).typography.subtitle,
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppStyles.surfaceOf(context),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppStyles.borderOf(context)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _modePill(context, 'Study', _VargasViewMode.study, accent),
                    _modePill(context, 'Grid', _VargasViewMode.grid, accent),
                    _modePill(context, 'Variant', _VargasViewMode.variant, accent),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppStyles.spacingL),

          if (_mode != _VargasViewMode.grid) ...[
            SizedBox(
              height: ResponsiveHelper.useMobileLayout(context) ? 50 : 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: (_mode == _VargasViewMode.variant
                        ? _variantCodes
                        : _allCodes)
                    .map(
                      (code) => Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ToggleButton(
                          checked: widget.selectedDivisionalChart == code,
                          onChanged: (selected) {
                            if (selected) {
                              widget.onDivisionalChartChanged(code);
                            }
                          },
                          child: Text(code),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: AppStyles.spacingL),
          ],

          switch (_mode) {
            _VargasViewMode.study => _buildStudyView(
              context,
              widget.data,
              widget.selectedDivisionalChart,
            ),
            _VargasViewMode.grid => _buildGridView(context, widget.data),
            _VargasViewMode.variant => _buildVariantView(context, widget.data),
          },
        ],
      ),
    );
  }

  Widget _modePill(
    BuildContext context,
    String label,
    _VargasViewMode mode,
    Color accent,
  ) {
    final active = _mode == mode;
    return GestureDetector(
      onTap: () {
        setState(() {
          _mode = mode;
          if (mode == _VargasViewMode.variant &&
              !_variantCodes.contains(widget.selectedDivisionalChart)) {
            widget.onDivisionalChartChanged('D-9');
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: active ? accent.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? accent : AppStyles.mutedTextOf(context),
          ),
        ),
      ),
    );
  }

  Widget _buildStudyView(
    BuildContext context,
    CompleteChartData data,
    String code,
  ) {
    final chart = data.divisionalCharts[code];
    final isWide = MediaQuery.sizeOf(context).width >= 960;
    final chartSize = isWide
        ? 360.0
        : ResponsiveHelper.getChartSize(context).clamp(240.0, 380.0);

    if (chart == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Chart data not available'),
        ),
      );
    }

    final chartWidget = Column(
      children: [
        Text(
          '${chart.name} (${chart.code})',
          style: FluentTheme.of(context).typography.subtitle,
        ),
        const SizedBox(height: 4),
        Text(
          chart.description,
          style: FluentTheme.of(context).typography.caption,
          textAlign: TextAlign.center,
        ),
        if (chart.ascendantSign != null) ...[
          const SizedBox(height: 6),
          CelestialBadge(
            label:
                'Ascendant: ${ChartHelpers.getSignName(chart.ascendantSign! + 1)}',
            color: AppStyles.accentOf(context),
          ),
        ],
        const SizedBox(height: AppStyles.spacingL),
        ChartWidget(
          planetsBySign: ChartHelpers.getDivisionalPlanetsMap(chart),
          ascendantSign: (chart.ascendantSign ?? 0) + 1,
          style: widget.style,
          size: chartSize,
          completeData: data,
          divisionalChart: chart,
          onHouseTapped: (houseIndex) {
            showHouseDetailsPanel(
              context: context,
              houseIndex: houseIndex,
              data: data,
              divisionalChart: chart,
            );
          },
        ),
      ],
    );

    final tableWidget = _buildDivisionalPlanetPositionsTable(context, chart);

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CelestialCard(
            padding: const EdgeInsets.all(16),
            child: SizedBox(width: chartSize + 20, child: chartWidget),
          ),
          const SizedBox(width: 16),
          Expanded(child: tableWidget),
        ],
      );
    }

    return CelestialCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          chartWidget,
          const SizedBox(height: 16),
          tableWidget,
        ],
      ),
    );
  }

  Widget _buildGridView(BuildContext context, CompleteChartData data) {
    final available = _allCodes
        .where((c) => data.divisionalCharts.containsKey(c))
        .toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 1150
            ? 4
            : constraints.maxWidth >= 820
            ? 3
            : constraints.maxWidth >= 520
            ? 2
            : 1;
        const spacing = 12.0;
        final cardW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        final miniSize = (cardW - 28).clamp(180.0, 260.0);

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: available.map((code) {
            final chart = data.divisionalCharts[code]!;
            return SizedBox(
              width: cardW,
              child: CelestialCard(
                onPressed: () {
                  widget.onDivisionalChartChanged(code);
                  setState(() => _mode = _VargasViewMode.study);
                },
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          code,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppStyles.accentOf(context),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            chart.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ChartWidget(
                      planetsBySign: ChartHelpers.getDivisionalPlanetsMap(chart),
                      ascendantSign: (chart.ascendantSign ?? 0) + 1,
                      style: widget.style,
                      size: miniSize,
                      completeData: data,
                      divisionalChart: chart,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildVariantView(BuildContext context, CompleteChartData data) {
    final code = _variantCodes.contains(widget.selectedDivisionalChart)
        ? widget.selectedDivisionalChart
        : 'D-9';
    final variants = DivisionalCharts.calculateVariants(data.baseChart, code);

    if (variants.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No alternate calculation variants for this varga.'),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900 ? 2 : 1;
        const spacing = 14.0;
        final cardW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        final chartSize = (cardW - 40).clamp(220.0, 320.0);

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: variants.entries.map((entry) {
            final chart = entry.value;
            return SizedBox(
              width: cardW,
              child: CelestialCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$code • ',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppStyles.accentOf(context),
                          ),
                        ),
                        Text(
                          entry.key,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ChartWidget(
                      planetsBySign: ChartHelpers.getDivisionalPlanetsMap(chart),
                      ascendantSign: (chart.ascendantSign ?? 0) + 1,
                      style: widget.style,
                      size: chartSize,
                      completeData: data,
                      divisionalChart: chart,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildDivisionalPlanetPositionsTable(
    BuildContext context,
    DivisionalChartData chart,
  ) {
    final positions = chart.positions;
    const nakshatras = AppConstants.nakshatras;

    return SizedBox(
      width: double.infinity,
      child: CelestialCard(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Planet Positions & Amsha Deities (${chart.code})',
              style: FluentTheme.of(context).typography.subtitle,
            ),
            const SizedBox(height: AppStyles.spacingL),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.2),
                1: FlexColumnWidth(1.1),
                2: FlexColumnWidth(1.2),
                3: FlexColumnWidth(1.3),
                4: FlexColumnWidth(0.55),
                5: FlexColumnWidth(1.3),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: FluentTheme.of(
                          context,
                        ).resources.dividerStrokeColorDefault,
                      ),
                    ),
                  ),
                  children: const [
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Planet',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Sign',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Degrees',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Nakshatra',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'P',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Amsha / Deity',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                ...positions.entries.map((entry) {
                  final planetName = entry.key;
                  final longitude = entry.value;
                  final signIndex = (longitude / 30).floor() % 12;
                  final signName = ChartHelpers.getSignName(signIndex + 1);
                  final degInSign = longitude % 30;
                  final degrees = degInSign.floor();
                  final minutes = ((degInSign - degrees) * 60).floor();
                  final seconds =
                      (((degInSign - degrees) * 60 - minutes) * 60).round();
                  final degStr =
                      '${degrees.toString().padLeft(2, '0')}°${minutes.toString().padLeft(2, '0')}\'${seconds.toString().padLeft(2, '0')}"';
                  final nakIdx = (longitude / 13.333333).floor() % 27;
                  final pada = ((longitude % 13.333333) / 3.333333).floor() + 1;
                  final deity = DivisionalCharts.getAmshaDeity(
                    chart.code,
                    longitude,
                  );

                  return TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          planetName.substring(0, 1).toUpperCase() +
                              planetName.substring(1),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(signName),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          degStr,
                          style: AppStyles.tabularStyle(context, fontSize: 12),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(nakshatras[nakIdx]),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text('$pada'),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          deity,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppStyles.accentOf(context),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
