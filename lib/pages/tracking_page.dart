import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/tracking_provider.dart';
import '../utils/formatters.dart';
import '../widgets/section_title.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key});

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  double _sleepDraft = 8;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final tracking = context.watch<TrackingProvider>();
    final settings = context.watch<SettingsProvider>();
    if (!tracking.isLoading && !_initialized) {
      _sleepDraft = tracking.log.sleepHours;
      _initialized = true;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Suivi du jour')),
      body: FutureBuilder<void>(
        future: tracking.loadFuture,
        builder: (context, snapshot) {
          if (tracking.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (tracking.error != null) {
            return _TrackingError(
              message: tracking.error!,
              onRetry: tracking.retry,
            );
          }
          final log = tracking.log;
          final waterProgress =
              (log.waterMl / settings.dailyWaterTarget).clamp(0, 1).toDouble();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                longDate(DateTime.now()),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Récupération = performance.',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 22),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Hydratation'),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${log.waterMl}',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8, left: 4),
                            child: Text('ml'),
                          ),
                          const Spacer(),
                          Text('Objectif ${settings.dailyWaterTarget} ml'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: waterProgress,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            try {
                              await tracking.addWater(250);
                            } catch (exception) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Impossible d’enregistrer l’eau.',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Ajouter un verre  ·  250 ml'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Sommeil'),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _sleepDraft.toStringAsFixed(1),
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8, left: 5),
                            child: Text('heures'),
                          ),
                          const Spacer(),
                          const Text('Cible : 8 h'),
                        ],
                      ),
                      Slider(
                        value: _sleepDraft.clamp(0, 12).toDouble(),
                        min: 0,
                        max: 12,
                        divisions: 24,
                        label: '${_sleepDraft.toStringAsFixed(1)} h',
                        onChanged: (value) =>
                            setState(() => _sleepDraft = value),
                        onChangeEnd: (value) async {
                          try {
                            await tracking.setSleepHours(value);
                          } catch (exception) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Impossible d’enregistrer le sommeil.',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                      const Text(
                        'Un bon sommeil aide ton corps à récupérer entre les entraînements.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: const Padding(
                  padding: EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(Icons.tips_and_updates_outlined),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Les données sont personnelles : écoute ton corps et ajuste tes objectifs avec ton entraîneur.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TrackingError extends StatelessWidget {
  const _TrackingError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    ),
  );
}
