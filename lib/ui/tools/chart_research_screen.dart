import 'package:fluent_ui/fluent_ui.dart' hide Colors;
import 'package:flutter/material.dart' as m;
import 'package:flutter/services.dart' show rootBundle;
import 'package:jyotish/analysis.dart'
    show
        BatchResearchReport,
        BatchResearchService,
        NamedVedicChart,
        YogaRule,
        YogaRuleEngine;
import 'package:jyotish/core.dart' as j;

import '../../core/ephemeris_manager.dart';
import '../../core/saved_charts_helper.dart';
import '../../data/models.dart';
import '../chart_screen.dart';
import '../styles.dart';
import '../utils/responsive_helper.dart';
import '../widgets/celestial_widgets.dart';

/// Research Mode: delegates batch Yoga, planet-in-house, and planet-in-sign
/// queries across saved charts directly to `package:jyotish`'s
/// [BatchResearchService] and [YogaRuleEngine] (637 JSON classical rules).
class ChartResearchScreen extends StatefulWidget {
  const ChartResearchScreen({super.key, this.activeChart});
  final CompleteChartData? activeChart;

  @override
  State<ChartResearchScreen> createState() => _ChartResearchScreenState();
}

class _ChartResearchScreenState extends State<ChartResearchScreen> {
  String _mode = 'Yoga'; // Yoga, Planet in House, Planet in Sign
  String _selectedRuleId = 'gajakesari';
  String _selectedPlanet = 'Jupiter';
  int _selectedHouse = 1;
  int _selectedSign = 0;
  bool _running = false;
  List<YogaRule> _catalog = YogaRuleEngine.defaultClassicalRules;
  Map<String, BirthData> _birthDataById = const {};
  BatchResearchReport? _report;

  static const _planets = [
    'Sun',
    'Moon',
    'Mars',
    'Mercury',
    'Jupiter',
    'Venus',
    'Saturn',
  ];

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    try {
      final raw = await rootBundle.loadString(
        'assets/data/classical_yoga_rules.json',
      );
      final parsed = YogaRuleEngine.parseCatalog(raw);
      if (mounted && parsed.isNotEmpty) {
        setState(() {
          _catalog = parsed;
          if (!_catalog.any((r) => r.id == _selectedRuleId)) {
            _selectedRuleId = _catalog.first.id;
          }
        });
      }
    } catch (_) {
      // Fallback to defaultClassicalRules built into jyotish.
    }
  }

  YogaRule _buildActiveRule() {
    if (_mode == 'Yoga') {
      return _catalog.firstWhere(
        (r) => r.id == _selectedRuleId,
        orElse: () => _catalog.first,
      );
    }
    if (_mode == 'Planet in House') {
      return YogaRule(
        id: 'custom_p_in_h',
        name: '$_selectedPlanet in House $_selectedHouse',
        category: 'Custom',
        sourceText: 'Query',
        description: '$_selectedPlanet occupies house $_selectedHouse.',
        condition: {
          'type': 'planetInHouse',
          'planet': _selectedPlanet.toLowerCase(),
          'houses': [_selectedHouse],
        },
      );
    }
    final signName = AstrologyConstants.getSignName(_selectedSign);
    return YogaRule(
      id: 'custom_p_in_s',
      name: '$_selectedPlanet in $signName',
      category: 'Custom',
      sourceText: 'Query',
      description: '$_selectedPlanet occupies $signName.',
      condition: {
        'type': 'planetInSign',
        'planet': _selectedPlanet.toLowerCase(),
        'signs': [signName.toLowerCase()],
      },
    );
  }

  Future<void> _runResearch() async {
    setState(() {
      _running = true;
      _report = null;
    });
    try {
      await EphemerisManager.ensureEphemerisData();
      final saved = await SavedChartsHelper.loadCharts();
      final candidates = <BirthData>[...saved];
      if (candidates.isEmpty && widget.activeChart != null) {
        candidates.add(widget.activeChart!.birthData);
      }

      final namedCharts = <NamedVedicChart>[];
      final birthMap = <String, BirthData>{};
      for (final bd in candidates) {
        final loc = j.GeographicLocation(
          latitude: bd.location.latitude,
          longitude: bd.location.longitude,
          altitude: 0,
          timezone: bd.timezone.isEmpty ? 'Asia/Kolkata' : bd.timezone,
        );
        final chart = await EphemerisManager.jyotish.calculateVedicChart(
          dateTime: bd.dateTime,
          location: loc,
        );
        final dateLabel =
            '${bd.dateTime.day.toString().padLeft(2, '0')}/${bd.dateTime.month.toString().padLeft(2, '0')}/${bd.dateTime.year}';
        final id = '${bd.name}_$dateLabel';
        birthMap[id] = bd;
        namedCharts.add(
          NamedVedicChart(
            id: id,
            label: '${bd.name} ($dateLabel)',
            chart: chart,
          ),
        );
      }

      final report = const BatchResearchService().evaluateRule(
        namedCharts,
        _buildActiveRule(),
      );
      if (mounted) {
        setState(() {
          _birthDataById = birthMap;
          _report = report;
        });
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Chart Research Mode'),
        leading: IconButton(
          icon: const Icon(FluentIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      content: Padding(
        padding: ResponsiveHelper.getResponsivePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CelestialCard(
              padding: const EdgeInsets.all(AppStyles.spacingM),
              child: Wrap(
                spacing: AppStyles.spacingM,
                runSpacing: AppStyles.spacingS,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ComboBox<String>(
                    value: _mode,
                    items: const [
                      ComboBoxItem(value: 'Yoga', child: Text('Classical Yoga')),
                      ComboBoxItem(
                        value: 'Planet in House',
                        child: Text('Planet in House'),
                      ),
                      ComboBoxItem(
                        value: 'Planet in Sign',
                        child: Text('Planet in Sign'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _mode = v);
                    },
                  ),
                  if (_mode == 'Yoga')
                    SizedBox(
                      width: 280,
                      child: ComboBox<String>(
                        isExpanded: true,
                        value: _selectedRuleId,
                        items: _catalog
                            .map(
                              (r) => ComboBoxItem(
                                value: r.id,
                                child: Text(
                                  r.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedRuleId = v);
                        },
                      ),
                    )
                  else ...[
                    ComboBox<String>(
                      value: _selectedPlanet,
                      items: _planets
                          .map((p) => ComboBoxItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedPlanet = v);
                      },
                    ),
                    if (_mode == 'Planet in House')
                      ComboBox<int>(
                        value: _selectedHouse,
                        items: List.generate(
                          12,
                          (i) => ComboBoxItem(
                            value: i + 1,
                            child: Text('House ${i + 1}'),
                          ),
                        ),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedHouse = v);
                        },
                      )
                    else
                      ComboBox<int>(
                        value: _selectedSign,
                        items: List.generate(
                          12,
                          (i) => ComboBoxItem(
                            value: i,
                            child: Text(AstrologyConstants.getSignName(i)),
                          ),
                        ),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedSign = v);
                        },
                      ),
                  ],
                  FilledButton(
                    onPressed: _running ? null : _runResearch,
                    child: Text(
                      _running
                          ? 'Scanning...'
                          : 'Run (${_catalog.length} rules ready)',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppStyles.spacingM),
            if (_running)
              const Expanded(child: Center(child: ProgressRing()))
            else if (report == null)
              const Expanded(
                child: Center(
                  child: Text(
                    'Select a classical Yoga or placement and run it across your saved charts.',
                  ),
                ),
              )
            else ...[
              CelestialCard(
                padding: const EdgeInsets.all(AppStyles.spacingM),
                child: Row(
                  children: [
                    CelestialBadge(
                      label:
                          'Matches: ${report.matchCount} / ${report.totalCharts}',
                      color: report.matchCount > 0
                          ? AppStyles.beneficColor
                          : AppStyles.mutedTextOf(context),
                    ),
                    const SizedBox(width: AppStyles.spacingS),
                    Text(
                      '${report.occurrencePercent.toStringAsFixed(1)}% occurrence rate',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: AppStyles.spacingL),
                    Expanded(
                      child: ProgressBar(value: report.occurrencePercent),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppStyles.spacingM),
              Expanded(
                child: ListView.builder(
                  itemCount: report.entries.length,
                  itemBuilder: (context, i) {
                    final r = report.entries[i];
                    final bd = _birthDataById[r.id];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppStyles.spacingS),
                      child: CelestialCard(
                        onPressed: bd == null
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  FluentPageRoute(
                                    builder: (_) => ChartScreen(birthData: bd),
                                  ),
                                );
                              },
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppStyles.spacingM,
                          vertical: AppStyles.spacingS,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              r.matched
                                  ? FluentIcons.completed_solid
                                  : FluentIcons.circle_ring,
                              color: r.matched
                                  ? m.Colors.green
                                  : AppStyles.mutedTextOf(context),
                              size: 16,
                            ),
                            const SizedBox(width: AppStyles.spacingS),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    r.explanation,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppStyles.mutedTextOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (bd != null)
                              Icon(
                                FluentIcons.open_in_new_window,
                                size: 13,
                                color: AppStyles.mutedTextOf(context),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
