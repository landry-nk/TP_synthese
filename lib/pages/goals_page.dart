import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/player_goal.dart';
import '../providers/goals_provider.dart';
import '../utils/formatters.dart';
import '../widgets/section_title.dart';

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  Future<void> _addGoal(BuildContext context) async {
    final goal = await showDialog<PlayerGoal>(
      context: context,
      builder: (_) => const _GoalDialog(),
    );
    if (goal == null || !context.mounted) return;
    try {
      await context.read<GoalsProvider>().saveGoal(goal);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Objectif « ${goal.title} » ajouté')),
        );
      }
    } catch (exception) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible d’enregistrer cet objectif.'),
          ),
        );
      }
    }
  }

  Future<void> _deleteGoal(BuildContext context, PlayerGoal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet objectif ?'),
        content: Text('« ${goal.title} » sera supprimé définitivement.'),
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
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<GoalsProvider>().deleteGoal(goal);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Objectif supprimé')));
      }
    } catch (exception) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La suppression a échoué.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalsProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes objectifs'),
        actions: [
          IconButton(
            tooltip: 'Ajouter un objectif',
            onPressed: () => _addGoal(context),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: provider.loadFuture,
        builder: (context, snapshot) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(provider.error!),
                  TextButton(
                    onPressed: provider.retry,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Petits progrès,\ngrandes saisons.',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Choisis une cible et suis ta progression, une séance à la fois.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 22),
              SectionTitle(
                'En cours',
                trailing: Text('${provider.goals.length} objectifs'),
              ),
              const SizedBox(height: 12),
              if (provider.goals.isEmpty)
                _EmptyGoals(onAdd: () => _addGoal(context))
              else
                ...provider.goals.map(
                  (goal) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _GoalCard(
                      goal: goal,
                      onDelete: () => _deleteGoal(context, goal),
                      onProgress: () async {
                        final increment = goal.unit == '%' ? 5.0 : 1.0;
                        final updated = goal.copyWith(
                          currentValue: (goal.currentValue + increment)
                              .clamp(0, goal.targetValue)
                              .toDouble(),
                        );
                        try {
                          await context.read<GoalsProvider>().saveGoal(updated);
                        } catch (exception) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Impossible de mettre à jour.'),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-goal',
        onPressed: () => _addGoal(context),
        tooltip: 'Ajouter un objectif',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.onDelete,
    required this.onProgress,
  });

  final PlayerGoal goal;
  final VoidCallback onDelete;
  final VoidCallback onProgress;

  @override
  Widget build(BuildContext context) {
    final completed = goal.progress >= 1;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    goal.title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Text(
              'Échéance : ${shortDate(goal.dueDate)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: goal.progress,
              minHeight: 9,
              borderRadius: BorderRadius.circular(9),
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Text(
                  '${goal.currentValue.toStringAsFixed(0)} / '
                  '${goal.targetValue.toStringAsFixed(0)} ${goal.unit}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const Spacer(),
                Text('${(goal.progress * 100).round()} %'),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: completed ? null : onProgress,
                icon: Icon(completed ? Icons.check_circle : Icons.add),
                label: Text(completed ? 'Atteint !' : 'Ajouter un progrès'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyGoals extends StatelessWidget {
  const _EmptyGoals({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      children: [
        const Icon(Icons.track_changes, size: 44),
        const SizedBox(height: 12),
        const Text('Pas encore d’objectif.'),
        TextButton(onPressed: onAdd, child: const Text('Créer mon premier')),
      ],
    ),
  );
}

class _GoalDialog extends StatefulWidget {
  const _GoalDialog();

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _target = TextEditingController();
  String _unit = '%';
  final DateTime _dueDate = DateTime.now().add(const Duration(days: 30));

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nouvel objectif'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Ex. Lancers francs',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Écris un titre.'
                  : null,
            ),
            TextFormField(
              controller: _target,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Valeur cible'),
              validator: (value) {
                final number = double.tryParse(value ?? '');
                return number == null || number <= 0
                    ? 'Entre une valeur supérieure à 0.'
                    : null;
              },
            ),
            DropdownButtonFormField<String>(
              initialValue: _unit,
              decoration: const InputDecoration(labelText: 'Unité'),
              items: const [
                DropdownMenuItem(value: '%', child: Text('Pourcentage (%)')),
                DropdownMenuItem(value: 'fois', child: Text('Répétitions')),
                DropdownMenuItem(value: 'cm', child: Text('Centimètres (cm)')),
                DropdownMenuItem(value: 'kg', child: Text('Kilogrammes (kg)')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _unit = value);
              },
            ),
            const SizedBox(height: 8),
            Text('Échéance : ${shortDate(_dueDate)}'),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(
            context,
            PlayerGoal(
              id: 0,
              title: _title.text.trim(),
              currentValue: 0,
              targetValue: double.parse(_target.text),
              unit: _unit,
              dueDate: _dueDate,
            ),
          );
        },
        child: const Text('Créer'),
      ),
    ],
  );
}
