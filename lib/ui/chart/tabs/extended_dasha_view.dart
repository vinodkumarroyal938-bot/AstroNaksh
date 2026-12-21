import 'package:fluent_ui/fluent_ui.dart' hide Colors;
import 'package:flutter/material.dart' as m;
import 'package:jyotish/systems.dart'
    show ExtendedDashaPeriod, ExtendedDashaService;

import '../../../data/models.dart';
import '../../styles.dart';

/// Two-column desktop split view (with stacked mobile fallback) displaying
/// any of the 9 extended classical Nakshatra Dasha systems with full
/// Maha → Antar → Pratyantar → Sookshma drill-down.
class ExtendedDashaView extends StatefulWidget {
  const ExtendedDashaView({
    super.key,
    required this.systemName,
    required this.chartData,
  });

  final String systemName;
  final CompleteChartData chartData;

  @override
  State<ExtendedDashaView> createState() => _ExtendedDashaViewState();
}

class _ExtendedDashaViewState extends State<ExtendedDashaView> {
  int _selectedMahaIdx = 0;
  int? _expandedAntarIdx;
  int? _expandedPratyanIdx;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final result = ExtendedDashaService.calculateSystem(
      widget.systemName,
      widget.chartData.baseChart,
    );
    final now = DateTime.now();
    final accent = FluentTheme.of(context).accentColor;
    final isWide = MediaQuery.sizeOf(context).width >= 860;
    final safeIdx = _selectedMahaIdx.clamp(0, result.periods.length - 1);
    final selectedMaha = result.periods[safeIdx];

    final mahaList = ListView.builder(
      shrinkWrap: !isWide,
      physics: isWide ? null : const NeverScrollableScrollPhysics(),
      itemCount: result.periods.length,
      itemBuilder: (context, i) {
        final p = result.periods[i];
        final isActive = p.isActiveOn(now);
        final isSelected = i == safeIdx;
        final totalMs = p.endDate.difference(p.startDate).inMilliseconds;
        final elapsedMs = now.difference(p.startDate).inMilliseconds;
        final pct = totalMs > 0 ? (elapsedMs / totalMs).clamp(0.0, 1.0) : 0.0;

        return Padding(
          padding: const EdgeInsets.only(bottom: AppStyles.spacingS),
          child: HoverButton(
            onPressed: () => setState(() {
              _selectedMahaIdx = i;
              _expandedAntarIdx = null;
              _expandedPratyanIdx = null;
            }),
            builder: (context, states) => Container(
              padding: const EdgeInsets.all(AppStyles.spacingM),
              decoration: BoxDecoration(
                color: isSelected
                    ? accent.withValues(alpha: 0.16)
                    : isActive
                    ? AppStyles.beneficColor.withValues(alpha: 0.1)
                    : FluentTheme.of(context).cardColor,
                borderRadius: BorderRadius.circular(AppStyles.radiusXLarge),
                border: Border.all(
                  color: isSelected
                      ? accent
                      : isActive
                      ? AppStyles.beneficColor
                      : FluentTheme.of(context)
                            .resources
                            .dividerStrokeColorDefault,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${p.lord} (${p.formattedDuration})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      if (isActive)
                        const Text(
                          'RUNNING',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppStyles.beneficColor,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppStyles.spacingXS),
                  Text(
                    '${_fmt(p.startDate)} – ${_fmt(p.endDate)}',
                    style: const TextStyle(fontSize: 11.5, color: m.Colors.grey),
                  ),
                  if (isActive) ...[
                    const SizedBox(height: AppStyles.spacingS),
                    ProgressBar(value: pct * 100),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );

    final antarList = Card(
      child: Padding(
        padding: const EdgeInsets.all(AppStyles.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${selectedMaha.lord} Antardashas (tap to drill to Pratyantar → Sookshma)',
              style: FluentTheme.of(context).typography.bodyStrong,
            ),
            const SizedBox(height: AppStyles.spacingS),
            for (var aIdx = 0; aIdx < selectedMaha.subPeriods.length; aIdx++)
              _buildAntarNode(
                context,
                selectedMaha.lord,
                selectedMaha.subPeriods[aIdx],
                aIdx,
                now,
                accent,
              ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(AppStyles.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            backgroundColor: accent.withAlpha(18),
            child: Padding(
              padding: const EdgeInsets.all(AppStyles.spacingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${result.systemName} Dasha (${result.totalYears.toInt()} years)',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppStyles.spacingXXS),
                  Text(
                    'Applicability: ${result.applicability}',
                    style: const TextStyle(fontSize: 12, color: m.Colors.grey),
                  ),
                  Text(
                    'Birth Lord: ${result.birthLord} • Balance: ${result.balanceYears.toStringAsFixed(2)} yrs',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppStyles.spacingM),
          Expanded(
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: mahaList),
                      const SizedBox(width: AppStyles.spacingM),
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(child: antarList),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        mahaList,
                        const SizedBox(height: AppStyles.spacingM),
                        antarList,
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAntarNode(
    BuildContext context,
    String mahaLord,
    ExtendedDashaPeriod antar,
    int aIdx,
    DateTime now,
    Color accent,
  ) {
    final isExpanded = _expandedAntarIdx == aIdx;
    final pratyans = isExpanded
        ? ExtendedDashaService.calculateSubPeriods(
            systemName: widget.systemName,
            parent: antar,
          )
        : const <ExtendedDashaPeriod>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HoverButton(
          onPressed: () => setState(() {
            _expandedAntarIdx = isExpanded ? null : aIdx;
            _expandedPratyanIdx = null;
          }),
          builder: (context, states) => Container(
            padding: const EdgeInsets.symmetric(
              vertical: AppStyles.spacingS,
              horizontal: AppStyles.spacingM,
            ),
            margin: const EdgeInsets.only(bottom: AppStyles.spacingXS),
            decoration: BoxDecoration(
              color: antar.isActiveOn(now)
                  ? accent.withValues(alpha: 0.14)
                  : isExpanded
                  ? AppStyles.elevatedSurfaceOf(context)
                  : m.Colors.transparent,
              borderRadius: BorderRadius.circular(AppStyles.radiusLarge),
            ),
            child: Row(
              children: [
                Icon(
                  isExpanded
                      ? FluentIcons.chevron_down
                      : FluentIcons.chevron_right,
                  size: 11,
                ),
                const SizedBox(width: AppStyles.spacingS),
                SizedBox(
                  width: 110,
                  child: Text(
                    '$mahaLord–${antar.lord}',
                    style: TextStyle(
                      fontWeight: antar.isActiveOn(now)
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  antar.formattedDuration,
                  style: const TextStyle(fontSize: 12, color: m.Colors.grey),
                ),
                const Spacer(),
                Text(
                  '${_fmt(antar.startDate)} – ${_fmt(antar.endDate)}',
                  style: const TextStyle(fontSize: 11.5),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(
              left: AppStyles.spacingL,
              bottom: AppStyles.spacingS,
            ),
            child: Column(
              children: [
                for (var pIdx = 0; pIdx < pratyans.length; pIdx++)
                  _buildPratyanNode(
                    context,
                    pratyans[pIdx],
                    pIdx,
                    now,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPratyanNode(
    BuildContext context,
    ExtendedDashaPeriod pratyan,
    int pIdx,
    DateTime now,
  ) {
    final isExpanded = _expandedPratyanIdx == pIdx;
    final sookshmas = isExpanded
        ? ExtendedDashaService.calculateSubPeriods(
            systemName: widget.systemName,
            parent: pratyan,
          )
        : const <ExtendedDashaPeriod>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HoverButton(
          onPressed: () => setState(() {
            _expandedPratyanIdx = isExpanded ? null : pIdx;
          }),
          builder: (context, states) => Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppStyles.spacingXS,
              horizontal: AppStyles.spacingS,
            ),
            child: Row(
              children: [
                Icon(
                  isExpanded
                      ? FluentIcons.chevron_down
                      : FluentIcons.chevron_right,
                  size: 10,
                ),
                const SizedBox(width: AppStyles.spacingXS),
                Text(
                  'PD: ${pratyan.lord}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: pratyan.isActiveOn(now)
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: pratyan.isActiveOn(now)
                        ? AppStyles.beneficColor
                        : null,
                  ),
                ),
                const SizedBox(width: AppStyles.spacingS),
                Text(
                  pratyan.formattedDuration,
                  style: const TextStyle(fontSize: 11, color: m.Colors.grey),
                ),
                const Spacer(),
                Text(
                  '${_fmt(pratyan.startDate)} – ${_fmt(pratyan.endDate)}',
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(
              left: AppStyles.spacingL,
              bottom: AppStyles.spacingXS,
            ),
            child: Column(
              children: [
                for (final s in sookshmas)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppStyles.spacingXXS,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'SD: ${s.lord}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: s.isActiveOn(now)
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: s.isActiveOn(now)
                                ? AppStyles.warningColor
                                : m.Colors.grey,
                          ),
                        ),
                        const SizedBox(width: AppStyles.spacingS),
                        Text(
                          s.formattedDuration,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: m.Colors.grey,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_fmt(s.startDate)} – ${_fmt(s.endDate)}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: m.Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
