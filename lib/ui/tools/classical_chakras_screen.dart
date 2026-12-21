import 'package:fluent_ui/fluent_ui.dart' hide Colors;
import 'package:flutter/material.dart' as m;
import 'package:jyotish/core.dart' as j;
import 'package:jyotish/transit.dart'
    show
        ChakraTransitHit,
        ClassicalChakrasService,
        KotaChakraResult,
        KurmaSector,
        SanghattaPair;

import '../../core/ephemeris_manager.dart';
import '../../data/models.dart';
import '../styles.dart';
import '../utils/responsive_helper.dart';
import '../widgets/celestial_widgets.dart';

/// Unified interactive screen for Kota Chakra, Sanghatta Chakra, and Kurma
/// Chakra with search and live transit overlay.
class ClassicalChakrasScreen extends StatefulWidget {
  const ClassicalChakrasScreen({super.key, required this.chartData});
  final CompleteChartData chartData;

  @override
  State<ClassicalChakrasScreen> createState() => _ClassicalChakrasScreenState();
}

class _ClassicalChakrasScreenState extends State<ClassicalChakrasScreen> {
  int _tab = 0; // 0 Kota, 1 Sanghatta, 2 Kurma
  String _search = '';
  bool _includeTransits = true;
  j.VedicChart? _transitChart;
  bool _loadingTransit = false;
  List<ChakraTransitHit> _stambhaHits = const [];
  bool _scanningHits = false;

  Future<void> _scanUpcomingHits() async {
    setState(() => _scanningHits = true);
    try {
      await EphemerisManager.ensureEphemerisData();
      final loc = j.GeographicLocation(
        latitude: widget.chartData.birthData.location.latitude,
        longitude: widget.chartData.birthData.location.longitude,
        altitude: 0,
        timezone: widget.chartData.birthData.timezone.isEmpty
            ? 'Asia/Kolkata'
            : widget.chartData.birthData.timezone,
      );
      final now = DateTime.now();
      final hits = await const ClassicalChakrasService().findKotaStambhaHits(
        natalChart: widget.chartData.baseChart,
        ephemeris: EphemerisManager.service,
        location: loc,
        start: now,
        end: now.add(const Duration(days: 730)),
        stepDays: 7,
      );
      if (mounted) setState(() => _stambhaHits = hits);
    } finally {
      if (mounted) setState(() => _scanningHits = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadTransits();
  }

  Future<void> _loadTransits() async {
    setState(() => _loadingTransit = true);
    try {
      await EphemerisManager.ensureEphemerisData();
      final loc = j.GeographicLocation(
        latitude: widget.chartData.birthData.location.latitude,
        longitude: widget.chartData.birthData.location.longitude,
        altitude: 0,
        timezone: widget.chartData.birthData.timezone.isEmpty
            ? 'Asia/Kolkata'
            : widget.chartData.birthData.timezone,
      );
      final chart = await EphemerisManager.jyotish.calculateVedicChart(
        dateTime: DateTime.now(),
        location: loc,
      );
      if (mounted) setState(() => _transitChart = chart);
    } catch (_) {
      // Fallback to natal-only chakra calculation.
    } finally {
      if (mounted) setState(() => _loadingTransit = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeTransit = _includeTransits ? _transitChart : null;
    const chakraService = ClassicalChakrasService();
    final kota = chakraService.calculateKota(
      widget.chartData.baseChart,
      transitChart: activeTransit,
    );
    final sanghatta = chakraService.calculateSanghatta(
      widget.chartData.baseChart,
      transitChart: activeTransit,
    );
    final kurma = chakraService.calculateKurma(
      transitChart: activeTransit,
    );

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Classical Chakras'),
        leading: IconButton(
          icon: const Icon(FluentIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
        commandBar: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Button(
              onPressed: _scanningHits ? null : _scanUpcomingHits,
              child: Text(_scanningHits ? 'Scanning...' : 'Scan 2yr Stambha Hits'),
            ),
            const SizedBox(width: AppStyles.spacingS),
            ToggleSwitch(
              checked: _includeTransits,
              onChanged: (v) => setState(() => _includeTransits = v),
              content: const Text('Live Transits'),
            ),
          ],
        ),
      ),
      content: Padding(
        padding: ResponsiveHelper.getResponsivePadding(context),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final item in const [
                  (0, 'Kota Chakra'),
                  (1, 'Sanghatta Chakra'),
                  (2, 'Kurma Chakra'),
                ])
                  ToggleButton(
                    checked: _tab == item.$1,
                    onChanged: (v) {
                      if (v) setState(() => _tab = item.$1);
                    },
                    child: Text(item.$2),
                  ),
                SizedBox(
                  width: 220,
                  child: TextBox(
                    placeholder: 'Search nakshatra / planet...',
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(FluentIcons.search, size: 14),
                    ),
                    onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
                  ),
                ),
                if (_loadingTransit) const ProgressRing(strokeWidth: 2),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: switch (_tab) {
                0 => _buildKotaView(context, kota),
                1 => _buildSanghattaView(context, sanghatta),
                _ => _buildKurmaView(context, kurma),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKotaView(BuildContext context, KotaChakraResult kota) {
    final filtered = kota.entries.where((e) {
      if (_search.isEmpty) return true;
      return e.nakshatra.toLowerCase().contains(_search) ||
          e.zone.toLowerCase().contains(_search) ||
          e.transitingPlanets.any((p) => p.displayName.toLowerCase().contains(_search));
    }).toList();

    return ListView(
      children: [
        CelestialCard(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              CelestialBadge(
                label: 'Janma Nakshatra: ${kota.janmaNakshatra}',
                color: AppStyles.accentOf(context),
              ),
              CelestialBadge(
                label: 'Kota Lord: ${kota.kotaLord.displayName}',
                color: AppStyles.lavenderTone,
              ),
              CelestialBadge(
                label: kota.vulnerabilities.isEmpty
                    ? 'Fortress Clear'
                    : '${kota.vulnerabilities.length} Alert(s)',
                color: kota.vulnerabilities.isEmpty
                    ? m.Colors.green
                    : m.Colors.red,
              ),
            ],
          ),
        ),
        if (kota.vulnerabilities.isNotEmpty) ...[
          const SizedBox(height: AppStyles.spacingS),
          InfoBar(
            title: const Text('Stambha Transit Alert'),
            content: Text(kota.vulnerabilities.join('\n')),
            severity: InfoBarSeverity.warning,
          ),
        ],
        const SizedBox(height: AppStyles.spacingM),
        Center(
          child: SizedBox(
            width: 240,
            height: 240,
            child: CustomPaint(
              painter: _KotaWheelPainter(
                kota: kota,
                accent: AppStyles.accentOf(context),
              ),
            ),
          ),
        ),
        if (_stambhaHits.isNotEmpty) ...[
          const SizedBox(height: AppStyles.spacingM),
          CelestialCard(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upcoming 2-Year Stambha Hits (${_stambhaHits.length})',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppStyles.spacingXS),
                for (final h in _stambhaHits.take(12))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${h.date.day.toString().padLeft(2, '0')}/${h.date.month.toString().padLeft(2, '0')}/${h.date.year} — ${h.planet.displayName} enters ${h.nakshatra}',
                      style: AppStyles.tabularStyle(context, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppStyles.spacingM),
        for (final entry in filtered)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CelestialCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 150,
                    child: Text(
                      entry.zone,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: entry.zone.startsWith('Stambha')
                            ? m.Colors.orange
                            : AppStyles.accentOf(context),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.nakshatra} (${entry.direction})',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          entry.significance,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppStyles.mutedTextOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (entry.transitingPlanets.isNotEmpty)
                    Wrap(
                      spacing: 4,
                      children: entry.transitingPlanets
                          .map(
                            (p) => CelestialBadge(
                              label: p.displayName,
                              color: m.Colors.amber,
                            ),
                          )
                          .toList(),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSanghattaView(
    BuildContext context,
    List<SanghattaPair> pairs,
  ) {
    final filtered = pairs.where((p) {
      if (_search.isEmpty) return true;
      return p.nakshatra.toLowerCase().contains(_search) ||
          p.relation.toLowerCase().contains(_search) ||
          p.transitingPlanets.any((pl) => pl.displayName.toLowerCase().contains(_search));
    }).toList();

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, i) {
        final pair = filtered[i];
        final isSensitive = pair.relation.startsWith('Sanghatta');
        final isSupport = pair.relation == 'Supportive';
        final color = isSensitive
            ? m.Colors.red
            : isSupport
            ? m.Colors.green
            : AppStyles.mutedTextOf(context);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: CelestialCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: Text(
                    '#${pair.distance}',
                    style: AppStyles.tabularStyle(
                      context,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pair.nakshatra,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        pair.impact,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppStyles.mutedTextOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
                CelestialBadge(label: pair.relation, color: color),
                if (pair.transitingPlanets.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Wrap(
                    spacing: 4,
                    children: pair.transitingPlanets
                        .map((pl) => CelestialBadge(label: pl.displayName, color: m.Colors.amber))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildKurmaView(BuildContext context, List<KurmaSector> sectors) {
    final filtered = sectors.where((s) {
      if (_search.isEmpty) return true;
      return s.direction.toLowerCase().contains(_search) ||
          s.nakshatras.any((n) => n.toLowerCase().contains(_search)) ||
          s.transitingPlanets.any((p) => p.displayName.toLowerCase().contains(_search));
    }).toList();

    return ListView.builder(
      itemCount: filtered.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppStyles.spacingM),
            child: Center(
              child: SizedBox(
                width: 240,
                height: 240,
                child: CustomPaint(
                  painter: _KurmaWheelPainter(
                    sectors: sectors,
                    accent: AppStyles.accentOf(context),
                  ),
                ),
              ),
            ),
          );
        }
        final s = filtered[i - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: CelestialCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      s.direction,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppStyles.accentOf(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• ${s.bodyPart}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppStyles.mutedTextOf(context),
                      ),
                    ),
                    const Spacer(),
                    if (s.transitingPlanets.isNotEmpty)
                      Wrap(
                        spacing: 4,
                        children: s.transitingPlanets
                            .map((p) => CelestialBadge(label: p.displayName, color: m.Colors.amber))
                            .toList(),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Nakshatras: ${s.nakshatras.join(', ')}'),
                Text(
                  'Rashis: ${s.rashis.map((r) => r.name).join(', ')}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppStyles.mutedTextOf(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _KotaWheelPainter extends CustomPainter {
  const _KotaWheelPainter({required this.kota, required this.accent});
  final KotaChakraResult kota;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.shortestSide / 2 - 8;
    const labels = ['Bahya', 'Prakara', 'Madhya', 'Stambha'];
    final hasAlert = kota.vulnerabilities.isNotEmpty;

    for (var i = 0; i < 4; i++) {
      final r = maxR * (1.0 - i * 0.22);
      final isInner = i == 3;
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isInner ? 2.0 : 1.2
        ..color = isInner && hasAlert
            ? AppStyles.maleficColor
            : accent.withValues(alpha: 0.35 + i * 0.16);
      final fill = Paint()
        ..style = PaintingStyle.fill
        ..color = (isInner && hasAlert ? AppStyles.maleficColor : accent)
            .withValues(alpha: 0.04 + i * 0.03);
      canvas.drawCircle(center, r, fill);
      canvas.drawCircle(center, r, stroke);

      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: isInner ? FontWeight.bold : FontWeight.w500,
            color: isInner && hasAlert ? AppStyles.maleficColor : accent,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - r + 4));
    }

    final axisPaint = Paint()
      ..color = accent.withValues(alpha: 0.28)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(center.dx - maxR, center.dy),
      Offset(center.dx + maxR, center.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - maxR),
      Offset(center.dx, center.dy + maxR),
      axisPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _KotaWheelPainter oldDelegate) =>
      oldDelegate.kota != kota || oldDelegate.accent != accent;
}

class _KurmaWheelPainter extends CustomPainter {
  const _KurmaWheelPainter({required this.sectors, required this.accent});
  final List<KurmaSector> sectors;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.shortestSide / 2 - 8;
    final innerR = outerR * 0.34;
    const dirs = ['E', 'SE', 'S', 'SW', 'W', 'NW', 'N', 'NE'];

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = accent.withValues(alpha: 0.5);

    canvas.drawCircle(center, outerR, borderPaint);
    canvas.drawCircle(center, innerR, borderPaint);

    for (var i = 0; i < 8; i++) {
      final angle = (i * 45.0 - 22.5) * 3.1415926535 / 180.0;
      final midAngle = (i * 45.0) * 3.1415926535 / 180.0;
      final sector = i + 1 < sectors.length ? sectors[i + 1] : null;
      final active = sector != null && sector.transitingPlanets.isNotEmpty;

      if (active) {
        final highlight = Paint()
          ..style = PaintingStyle.fill
          ..color = AppStyles.warningColor.withValues(alpha: 0.22);
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: outerR),
          angle,
          45.0 * 3.1415926535 / 180.0,
          true,
          highlight,
        );
      }

      canvas.drawLine(
        center,
        Offset(
          center.dx + outerR * _cos(angle),
          center.dy + outerR * _sin(angle),
        ),
        borderPaint,
      );

      final labelR = (outerR + innerR) / 2;
      final tp = TextPainter(
        text: TextSpan(
          text: dirs[i],
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: active ? FontWeight.bold : FontWeight.w500,
            color: active ? AppStyles.warningColor : accent,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          center.dx + labelR * _cos(midAngle) - tp.width / 2,
          center.dy + labelR * _sin(midAngle) - tp.height / 2,
        ),
      );
    }

    canvas.drawCircle(
      center,
      innerR,
      Paint()..color = accent.withValues(alpha: 0.12),
    );
    final centerTp = TextPainter(
      text: TextSpan(
        text: 'Center',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: accent,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    centerTp.paint(
      canvas,
      Offset(center.dx - centerTp.width / 2, center.dy - centerTp.height / 2),
    );
  }

  static double _cos(double rad) {
    var x = rad;
    while (x > 3.1415926535) {
      x -= 6.283185307;
    }
    while (x < -3.1415926535) {
      x += 6.283185307;
    }
    return 1 - x * x / 2 + x * x * x * x / 24 - x * x * x * x * x * x / 720;
  }

  static double _sin(double rad) => _cos(rad - 1.57079632675);

  @override
  bool shouldRepaint(covariant _KurmaWheelPainter oldDelegate) =>
      oldDelegate.sectors != sectors || oldDelegate.accent != accent;
}
