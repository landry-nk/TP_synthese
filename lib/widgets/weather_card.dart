import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/weather_snapshot.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    final city = context.watch<SettingsProvider>().city;
    final weather = context.watch<WeatherProvider>();
    final future = weather.load(city);
    return FutureBuilder<WeatherSnapshot>(
      future: future,
      builder: (context, snapshot) {
        return Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: snapshot.hasError
                ? _WeatherError(onRetry: weather.refresh)
                : snapshot.hasData
                ? _WeatherContent(snapshot.data!)
                : const _WeatherLoading(),
          ),
        );
      },
    );
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent(this.weather);

  final WeatherSnapshot weather;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimaryContainer;
    return Row(
      children: [
        Icon(_weatherIcon(weather.weatherCode), size: 38, color: color),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Météo à ${weather.city}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${weather.description}  ·  Vent ${weather.windSpeedKmh.round()} km/h',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
        Text(
          '${weather.temperatureC.round()}°',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _WeatherLoading extends StatelessWidget {
  const _WeatherLoading();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      SizedBox(width: 12),
      Text('Chargement de la météo…'),
    ],
  );
}

class _WeatherError extends StatelessWidget {
  const _WeatherError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.cloud_off_outlined),
      const SizedBox(width: 10),
      const Expanded(child: Text('Météo indisponible pour le moment.')),
      TextButton(onPressed: onRetry, child: const Text('Réessayer')),
    ],
  );
}

IconData _weatherIcon(int code) {
  if (code == 0) return Icons.wb_sunny_outlined;
  if (code <= 3) return Icons.cloud_queue;
  if (code >= 95) return Icons.thunderstorm_outlined;
  if ((code >= 71 && code <= 77)) return Icons.ac_unit;
  if (code >= 51 && code <= 82) return Icons.umbrella_outlined;
  return Icons.cloud_outlined;
}
