import 'package:fluent_ui/fluent_ui.dart' hide Colors;
import 'package:flutter/material.dart' as m;
import 'package:jyotish/jyotish.dart' show MundaneEvent, MundaneService;

import '../../core/ephemeris_manager.dart';
import '../styles.dart';
import '../utils/responsive_helper.dart';
import '../widgets/celestial_widgets.dart';
import 'eclipse_calculations_screen.dart';

/// Mundane Astrology screen presenting Solar Ingresses (12 Sankrantis),
/// Ardra Pravesha, and Chaitra Shukla Pratipada (Lunar New Year).
class MundaneAstrologyScreen extends StatefulWidget {
  const MundaneAstrologyScreen({super.key});

  @override
  State<MundaneAstrologyScreen> createState() => _MundaneAstrologyScreenState();
}

class _MundaneAstrologyScreenState extends State<MundaneAstrologyScreen> {
  int _year = DateTime.now().year;
  Future<List<MundaneEvent>>? _eventsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _eventsFuture = _loadEvents();
    });
  }

  Future<List<MundaneEvent>> _loadEvents() async {
    await EphemerisManager.ensureEphemerisData();
    return MundaneService(EphemerisManager.service).calculateYearEvents(_year);
  }

  String _fmt(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final mo = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final mi = dt.minute.toString().padLeft(2, '0');
    return '$d/$mo/${dt.year} • $h:$mi';
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppStyles.accentOf(context);
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Mundane Astrology'),
        leading: IconButton(
          icon: const Icon(FluentIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
        commandBar: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(FluentIcons.chevron_left),
              onPressed: () {
                _year--;
                _load();
              },
            ),
            Text(
              '$_year',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            IconButton(
              icon: const Icon(FluentIcons.chevron_right),
              onPressed: () {
                _year++;
                _load();
              },
            ),
            const SizedBox(width: 8),
            Button(
              onPressed: () {
                Navigator.push(
                  context,
                  FluentPageRoute(
                    builder: (_) => const EclipseCalculationsScreen(),
                  ),
                );
              },
              child: const Text('Eclipses'),
            ),
          ],
        ),
      ),
      content: Padding(
        padding: ResponsiveHelper.getResponsivePadding(context),
        child: FutureBuilder<List<MundaneEvent>>(
          future: _eventsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: ProgressRing());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text('Failed to calculate ingress dates: ${snapshot.error}'),
              );
            }
            final events = snapshot.data ?? const [];
            if (events.isEmpty) {
              return const Center(child: Text('No mundane events found.'));
            }
            return ListView.builder(
              itemCount: events.length,
              itemBuilder: (context, i) {
                final ev = events[i];
                final badgeColor = ev.category == 'Lunar New Year'
                    ? m.Colors.purple
                    : ev.category == 'Monsoon & Weather'
                    ? m.Colors.teal
                    : accent;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CelestialCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ev.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                ev.detail,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppStyles.mutedTextOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            CelestialBadge(label: ev.category, color: badgeColor),
                            const SizedBox(height: 4),
                            Text(
                              _fmt(ev.dateTime),
                              style: AppStyles.tabularStyle(
                                context,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
