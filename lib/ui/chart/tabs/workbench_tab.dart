import 'package:fluent_ui/fluent_ui.dart' hide Colors;
import 'package:flutter/material.dart' as m;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jyotish/systems.dart'
    show
        ExtendedDashaPeriod,
        ExtendedDashaService,
        SphutaReport,
        SphutaService;

import '../../../core/chart_customization.dart';
import '../../../core/saved_charts_helper.dart';
import '../../../core/settings_provider.dart';
import '../../../data/models.dart';
import '../../chart_screen.dart';
import '../../styles.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/celestial_widgets.dart';
import '../../widgets/chart_widget.dart';
import '../chart_helpers.dart';
import '../widgets/house_details_panel.dart';

/// Unified Karmachitra-style single-screen Desktop Workbench displaying
/// D-1 Rashi, a swappable divisional chart (D-9 default), active Dasha
/// tree down to Sookshma, key Sphutas, and planetary degrees simultaneously.
class WorkbenchTab extends ConsumerStatefulWidget {
  const WorkbenchTab({
    super.key,
    required this.data,
    required this.style,
    required this.onJumpToDestination,
  });

  final CompleteChartData data;
  final ChartStyle style;
  final ValueChanged<String> onJumpToDestination;

  @override
  ConsumerState<WorkbenchTab> createState() => _WorkbenchTabState();
}

class _WorkbenchTabState extends ConsumerState<WorkbenchTab> {
  String _secondaryVarga = 'D-9';
  List<BirthData> _savedCharts = const [];

  @override
  void initState() {
    super.initState();
    SavedChartsHelper.loadCharts().then((charts) {
      if (mounted) setState(() => _savedCharts = charts);
    });
  }

  String get _ephemerisBadgeLabel {
    final y = widget.data.birthData.dateTime.year;
    if (y >= 1800 && y <= 2400) {
      return 'SWIEPH .se1 (1800–2400)';
    }
    return 'Extended / Moshier';
  }
  static const List<String> _vargaOptions = [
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
    'D-30',
    'D-60',
    'D-81',
    'D-108',
  ];

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final chartSettings =
        ref.watch(settingsProvider).asData?.value.chartSettings ??
        ChartCustomization();
    final planetsMap = ChartHelpers.getPlanetsMap(
      widget.data.baseChart,
      chartSettings,
    );
    final ascSign = ChartHelpers.getAscendantSignInt(widget.data.baseChart);
    final ascSignName = ChartHelpers.getAscendantSign(widget.data.baseChart);
    final secondaryChart = widget.data.divisionalCharts[_secondaryVarga];
    final sphutaReport = const SphutaService().calculate(widget.data.baseChart);
    final accent = AppStyles.accentOf(context);
    final now = DateTime.now();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 1120;
        final isMedium = constraints.maxWidth >= 780;
        final pad = ResponsiveHelper.getResponsivePadding(context);

        return SingleChildScrollView(
          padding: pad,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Compact header strip
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jyotish Workbench',
                        style: AppStyles.displayStyle(
                          context,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${widget.data.birthData.name} • Lagna: $ascSignName • '
                        'Prarabdha: ${sphutaReport.prarabdhaGraha.displayName}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppStyles.mutedTextOf(context),
                        ),
                      ),
                      const SizedBox(height: AppStyles.spacingXS),
                      CelestialBadge(
                        label: _ephemerisBadgeLabel,
                        icon: FluentIcons.shield_solid,
                        color: widget.data.birthData.dateTime.year >= 1800 &&
                                widget.data.birthData.dateTime.year <= 2400
                            ? AppStyles.beneficColor
                            : AppStyles.warningColor,
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (_savedCharts.length > 1)
                        ComboBox<int>(
                          placeholder: const Text('Switch Chart'),
                          items: List.generate(
                            _savedCharts.length,
                            (i) => ComboBoxItem(
                              value: i,
                              child: Text(_savedCharts[i].name),
                            ),
                          ),
                          onChanged: (idx) {
                            if (idx != null) {
                              Navigator.pushReplacement(
                                context,
                                FluentPageRoute(
                                  builder: (_) => ChartScreen(
                                    birthData: _savedCharts[idx],
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      Button(
                        onPressed: () =>
                            widget.onJumpToDestination('comparison'),
                        child: const Text('Compare'),
                      ),
                      Button(
                        onPressed: () =>
                            widget.onJumpToDestination('classical-chakras'),
                        child: const Text('Chakras'),
                      ),
                      Button(
                        onPressed: () =>
                            widget.onJumpToDestination('chart-research'),
                        child: const Text('Research'),
                      ),
                      Button(
                        onPressed: () =>
                            widget.onJumpToDestination('yoga-dosha'),
                        child: const Text('Yogas'),
                      ),
                      Button(
                        onPressed: () => widget.onJumpToDestination('mundane'),
                        child: const Text('Mundane'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Main 3-pane desktop workbench (or responsive wrap)
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: _buildD1Card(context, planetsMap, ascSign, 310),
                    ),
                    const SizedBox(width: AppStyles.spacingM),
                    Expanded(
                      flex: 4,
                      child: _buildSecondaryVargaCard(
                        context,
                        secondaryChart,
                        310,
                      ),
                    ),
                    const SizedBox(width: AppStyles.spacingM),
                    Expanded(
                      flex: 4,
                      child: _buildLiveDashaAndSphutaCard(
                        context,
                        now,
                        sphutaReport,
                        accent,
                      ),
                    ),
                  ],
                )
              else if (isMedium)
                Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildD1Card(
                            context,
                            planetsMap,
                            ascSign,
                            290,
                          ),
                        ),
                        const SizedBox(width: AppStyles.spacingM),
                        Expanded(
                          child: _buildSecondaryVargaCard(
                            context,
                            secondaryChart,
                            290,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppStyles.spacingM),
                    _buildLiveDashaAndSphutaCard(
                      context,
                      now,
                      sphutaReport,
                      accent,
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildD1Card(context, planetsMap, ascSign, 280),
                    const SizedBox(height: 12),
                    _buildSecondaryVargaCard(context, secondaryChart, 280),
                    const SizedBox(height: 12),
                    _buildLiveDashaAndSphutaCard(
                      context,
                      now,
                      sphutaReport,
                      accent,
                    ),
                  ],
                ),

              const SizedBox(height: 16),
              ChartHelpers.buildPlanetPositionsTable(
                data: widget.data,
                context: context,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildD1Card(
    BuildContext context,
    Map<int, List<String>> planetsMap,
    int ascSign,
    double size,
  ) {
    return CelestialCard(
      accentBorder: true,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Rashi (D-1)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const Spacer(),
              CelestialBadge(
                label: ChartHelpers.getAscendantSign(widget.data.baseChart),
                color: AppStyles.accentOf(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: ChartWidget(
              planetsBySign: planetsMap,
              ascendantSign: ascSign,
              style: widget.style,
              size: size,
              completeData: widget.data,
              onHouseTapped: (houseIndex) {
                showHouseDetailsPanel(
                  context: context,
                  houseIndex: houseIndex,
                  data: widget.data,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryVargaCard(
    BuildContext context,
    DivisionalChartData? chart,
    double size,
  ) {
    return CelestialCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  chart != null
                      ? '${chart.name} (${chart.code})'
                      : _secondaryVarga,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppStyles.spacingS),
              ComboBox<String>(
                value: _secondaryVarga,
                items: _vargaOptions
                    .map((c) => ComboBoxItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _secondaryVarga = v);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (chart != null)
            Center(
              child: ChartWidget(
                planetsBySign: ChartHelpers.getDivisionalPlanetsMap(chart),
                ascendantSign: (chart.ascendantSign ?? 0) + 1,
                style: widget.style,
                size: size,
                completeData: widget.data,
                divisionalChart: chart,
                onHouseTapped: (houseIndex) {
                  showHouseDetailsPanel(
                    context: context,
                    houseIndex: houseIndex,
                    data: widget.data,
                    divisionalChart: chart,
                  );
                },
              ),
            )
          else
            SizedBox(
              height: size,
              child: const Center(child: Text('Varga unavailable')),
            ),
        ],
      ),
    );
  }

  Widget _buildLiveDashaAndSphutaCard(
    BuildContext context,
    DateTime now,
    SphutaReport sphutaReport,
    Color accent,
  ) {
    final v = widget.data.dashaData.vimshottari;
    Mahadasha? maha;
    Antardasha? antar;
    Pratyantardasha? pratyan;
    ExtendedDashaPeriod? sookshma;

    for (final mItem in v.mahadashas) {
      if (now.isAfter(mItem.startDate) && now.isBefore(mItem.endDate)) {
        maha = mItem;
        break;
      }
    }
    if (maha != null) {
      for (final aItem in maha.antardashas) {
        if (now.isAfter(aItem.startDate) && now.isBefore(aItem.endDate)) {
          antar = aItem;
          break;
        }
      }
    }
    if (antar != null) {
      for (final pItem in antar.pratyantardashas) {
        if (now.isAfter(pItem.startDate) && now.isBefore(pItem.endDate)) {
          pratyan = pItem;
          break;
        }
      }
    }
    if (pratyan != null) {
      final sList = ExtendedDashaService.calculateVimshottariSookshma(
        pratyantardashaLord: pratyan.lord,
        startDate: pratyan.startDate,
        endDate: pratyan.endDate,
        periodYears: pratyan.periodYears,
      );
      for (final s in sList) {
        if (s.isActiveOn(now)) {
          sookshma = s;
          break;
        }
      }
    }

    final keySphutas = sphutaReport.points.take(5).toList();

    return CelestialCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(FluentIcons.timer, size: 16, color: accent),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Running Vimshottari (to Sookshma)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (maha != null) ...[
            _dashaRow(context, 'Maha', maha.lord, maha.startDate, maha.endDate, accent),
            if (antar != null)
              _dashaRow(context, 'Antar', antar.lord, antar.startDate, antar.endDate, AppStyles.lavenderTone),
            if (pratyan != null)
              _dashaRow(context, 'Pratyan', pratyan.lord, pratyan.startDate, pratyan.endDate, m.Colors.teal),
            if (sookshma != null)
              _dashaRow(context, 'Sookshma', sookshma.lord, sookshma.startDate, sookshma.endDate, m.Colors.orange),
          ] else
            const Text('Dasha timeline unavailable'),
          const SizedBox(height: AppStyles.spacingM),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(FluentIcons.compass_n_w, size: 15, color: accent),
              const SizedBox(width: 6),
              const Text(
                'Key Sphutas',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final sp in keySphutas)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      sp.name,
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${sp.rashi.name} ${sp.formattedDegree}',
                    style: AppStyles.tabularStyle(
                      context,
                      fontSize: 11,
                      color: AppStyles.mutedTextOf(context),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _dashaRow(
    BuildContext context,
    String level,
    String lord,
    DateTime start,
    DateTime end,
    Color color,
  ) {
    final total = end.difference(start).inMilliseconds;
    final elapsed = DateTime.now().difference(start).inMilliseconds;
    final progress = total > 0 ? (elapsed / total).clamp(0.0, 1.0) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 64,
                child: Text(
                  level,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppStyles.mutedTextOf(context),
                  ),
                ),
              ),
              Text(
                lord,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const Spacer(),
              Text(
                '${_fmtDate(start)} – ${_fmtDate(end)}',
                style: AppStyles.tabularStyle(context, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: AppStyles.spacingXS),
          ProgressBar(value: progress * 100),
        ],
      ),
    );
  }
}
