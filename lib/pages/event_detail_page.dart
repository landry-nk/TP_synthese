import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/events_provider.dart';
import '../models/sport_event.dart';
import '../utils/formatters.dart';
import 'event_form_page.dart';

class EventDetailPage extends StatelessWidget {
  const EventDetailPage({required this.event, super.key});

  final SportEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = event.type == EventType.match
        ? theme.colorScheme.primary
        : theme.colorScheme.tertiary;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de l’activité'),
        actions: [
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final eventsProvider = context.read<EventsProvider>();
              final updated = await Navigator.of(context).push<SportEvent>(
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider<EventsProvider>.value(
                    value: eventsProvider,
                    child: EventFormPage(event: event),
                  ),
                ),
              );
              if (context.mounted && updated != null) {
                Navigator.pop(context, updated);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Icon(
              event.type == EventType.match
                  ? Icons.emoji_events_outlined
                  : Icons.sports_basketball_outlined,
              size: 78,
              color: accent,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            event.type.name.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            event.title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          _DetailLine(
            icon: Icons.calendar_month_outlined,
            title: longDate(event.startsAt),
            subtitle: timeOfDay(event.startsAt),
          ),
          if (event.location.isNotEmpty) ...[
            const SizedBox(height: 16),
            _DetailLine(
              icon: Icons.place_outlined,
              title: event.location,
              subtitle: 'Lieu',
            ),
          ],
          if (event.notes.isNotEmpty) ...[
            const SizedBox(height: 16),
            _DetailLine(
              icon: Icons.notes_outlined,
              title: event.notes,
              subtitle: 'Notes',
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ],
  );
}
