import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/section_title.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _cityController;
  int? _waterDraft;

  @override
  void initState() {
    super.initState();
    _cityController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = context.read<SettingsProvider>();
    if (_cityController.text.isEmpty) _cityController.text = settings.city;
    _waterDraft ??= settings.dailyWaterTarget;
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
          'Tu devras te reconnecter pour accéder à ton espace.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<AuthProvider>().logout();
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de fermer la session.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final user = context.watch<AuthProvider>().user!;
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Ton espace, tes habitudes.',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          const SectionTitle('Mon compte'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(user.displayName.characters.first.toUpperCase()),
              ),
              title: Text(user.displayName),
              subtitle: Text(user.email),
              trailing: IconButton(
                tooltip: 'Se déconnecter',
                onPressed: _logout,
                icon: const Icon(Icons.logout),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Apparence'),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              secondary: Icon(
                settings.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              ),
              title: const Text('Thème sombre'),
              subtitle: const Text('Choisis le thème qui te convient'),
              value: settings.isDarkMode,
              onChanged: settings.toggleTheme,
            ),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Objectif quotidien'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.water_drop_outlined),
                      const SizedBox(width: 10),
                      const Expanded(child: Text('Hydratation')),
                      Text('${_waterDraft ?? settings.dailyWaterTarget} ml'),
                    ],
                  ),
                  Slider(
                    value: (_waterDraft ?? settings.dailyWaterTarget)
                        .toDouble(),
                    min: 500,
                    max: 5000,
                    divisions: 18,
                    onChanged: (value) =>
                        setState(() => _waterDraft = value.round()),
                    onChangeEnd: (value) async {
                      try {
                        await settings.updateWaterTarget(value.round());
                      } catch (exception) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Impossible de sauvegarder.'),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  const Text(
                    'Cet objectif sert à calculer ta progression dans le suivi du jour.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Météo des entraînements'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'La météo en direct est chargée par Open-Meteo. '
                    'Indique une ville pour voir les conditions locales.',
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _cityController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Ville',
                      hintText: 'Ex. Montréal',
                      prefixIcon: Icon(Icons.location_city_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: () async {
                        try {
                          await settings.updateCity(_cityController.text);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Ville enregistrée'),
                              ),
                            );
                          }
                        } catch (exception) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Entre un nom de ville valide.'),
                              ),
                            );
                          }
                        }
                      },
                      child: const Text('Enregistrer la ville'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Center(child: Text('HoopsLife · Ton quotidien, ton jeu.')),
        ],
      ),
    );
  }
}
