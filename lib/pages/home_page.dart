import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/sport_event.dart';
import '../providers/events_provider.dart';
import '../utils/formatters.dart';
import '../widgets/section_title.dart';
import '../widgets/weather_card.dart';
import 'event_detail_page.dart';
import 'event_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final query = context.read<EventsProvider>().searchQuery;
    if (_searchController.text != query) _searchController.text = query;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addEvent() async {
    final eventsProvider = context.read<EventsProvider>();
    final event = await Navigator.of(context).push<SportEvent>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider<EventsProvider>.value(
          value: eventsProvider,
          child: const EventFormPage(),
        ),
      ),
    );
    if (!mounted || event == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${event.title} ajouté à ton agenda')),
    );
  }

  Future<void> _openEvent(SportEvent event) async {
    final eventsProvider = context.read<EventsProvider>();
    await Navigator.of(context).push<SportEvent>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider<EventsProvider>.value(
          value: eventsProvider,
          child: EventDetailPage(event: event),
        ),
      ),
    );
  }

  Future<void> _deleteEvent(SportEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet événement ?'),
        content: Text('« ${event.title} » sera retiré de ton agenda.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Garder'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final provider = context.read<EventsProvider>();
    try {
      await provider.deleteEvent(event);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Événement supprimé'),
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () => provider.restoreEvent(event),
          ),
        ),
      );
    } catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('La suppression a échoué.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventsProvider>();
    final today = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('HoopsLife'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: const Icon(Icons.person_outline),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-event',
        onPressed: _addEvent,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          Text(
            weekdayGreeting(today),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ton jeu commence\nbien avant le terrain.',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800, height: 1.12),
          ),
          const SizedBox(height: 20),
          const WeatherCard(),
          const SizedBox(height: 24),
          SectionTitle(
            'La semaine',
            trailing: Text(
              '${provider.filteredEvents.length} rendez-vous',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 12),
          SearchBar(
            controller: _searchController,
            hintText: 'Rechercher un match, un lieu…',
            leading: const Icon(Icons.search),
            trailing: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  tooltip: 'Effacer',
                  onPressed: () {
                    _searchController.clear();
                    provider.setSearchQuery('');
                  },
                  icon: const Icon(Icons.close),
                ),
            ],
            onChanged: provider.setSearchQuery,
          ),
          const SizedBox(height: 16),
          FutureBuilder<void>(
            future: provider.loadFuture,
            builder: (context, snapshot) {
              if (provider.isLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              if (provider.error != null) {
                return _ErrorPanel(
                  message: provider.error!,
                  onRetry: provider.retry,
                );
              }
              if (provider.filteredEvents.isEmpty) {
                return _EmptyEvents(
                  isSearching: provider.searchQuery.isNotEmpty,
                  onAdd: _addEvent,
                );
              }
              return Column(
                children: provider.filteredEvents.map((event) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _EventCard(
                      event: event,
                      onTap: () => _openEvent(event),
                      onDelete: () => _deleteEvent(event),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.onTap,
    required this.onDelete,
  });

  final SportEvent event;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = switch (event.type) {
      EventType.entrainement => const Color(0xFF276A58),
      EventType.match => const Color(0xFFF06B3C),
      EventType.ecole => const Color(0xFF5569A8),
    };
    final typeName = switch (event.type) {
      EventType.entrainement => 'ENTRAÎNEMENT',
      EventType.match => 'MATCH',
      EventType.ecole => 'ÉCOLE',
    };
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 50,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      typeName,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${shortDate(event.startsAt)} · ${timeOfDay(event.startsAt)}'
                      '${event.location.isEmpty ? '' : ' · ${event.location}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Supprimer',
                onPressed: onDelete,
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents({required this.isSearching, required this.onAdd});

  final bool isSearching;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 38),
    child: Column(
      children: [
        const Icon(Icons.sports_basketball_outlined, size: 44),
        const SizedBox(height: 12),
        Text(isSearching ? 'Aucun résultat trouvé.' : 'Ton agenda est vide.'),
        if (!isSearching) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Planifier une activité'),
          ),
        ],
      ],
    ),
  );
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      children: [
        const Icon(Icons.error_outline, size: 38),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    ),
  );
}
