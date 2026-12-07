# HoopsLife

HoopsLife est une application Flutter de gestion personnelle pour les basketteurs.
Elle réunit l'agenda scolaire et sportif, le suivi quotidien du sommeil et de
l'hydratation, des objectifs mesurables, ainsi qu'une météo en direct pour
planifier les activités extérieures.

## Fonctionnalités

- Créer, modifier, consulter et supprimer des entraînements, matchs et événements scolaires.
- Rechercher un événement par titre, lieu ou type; la dernière recherche est mémorisée.
- Suivre l'hydratation et le sommeil de la journée.
- Créer des objectifs de progression et ajouter des progrès.
- Créer un compte local, se connecter et se déconnecter.
- Afficher la météo actuelle par ville avec un service météo public.
- Changer le thème clair/sombre et la cible quotidienne d'hydratation.
- Confirmer les suppressions; restaurer un événement supprimé depuis le SnackBar.

Les comptes et les données de l'agenda, des objectifs et du suivi restent dans
SQLite sur l'appareil. Les mots de passe sont stockés sous forme de dérivés
PBKDF2 avec un sel aléatoire, jamais en clair. Les données sportives sont liées
au compte connecté. La session et les réglages sont conservés avec
`shared_preferences`. Les comptes ne sont pas synchronisés entre appareils.

## Architecture

```text
Pages / Widgets
      ↓ Provider (ChangeNotifier)
Services abstraits ← get_it (enregistrement centralisé)
      ↓
SQLite / shared_preferences / API Open-Meteo
      ↓
Modèles Dart
```

- `models/` contient les modèles typés et leur conversion SQLite.
- `services/` contient l'interface et l'implémentation SQLite, le service de
  préférences ainsi que l'interface et le client HTTP météo.
- `providers/` porte l'état observable et les opérations asynchrones.
- `pages/` contient l'agenda, le formulaire, le détail, le suivi, les objectifs
  et les réglages.
- `widgets/` contient les éléments réutilisables de l'interface.
- `locator.dart` enregistre les services une seule fois. La base, les
  préférences et le client HTTP sont des singletons paresseux, car ils sont
  partagés et leur initialisation est différée.

## Données et préférences

### SQLite

- `events(id, title, type, starts_at, location, notes)`
- `daily_logs(date, sleep_hours, water_ml)`
- `goals(id, title, current_value, target_value, unit, due_date)`
- `accounts(id, display_name, email, password_hash, salt)`

Les tables `events`, `daily_logs` et `goals` contiennent aussi un `owner_id`
pour isoler les données de chaque compte.

### Préférences conservées

- `dark_mode` : thème clair ou sombre.
- `last_search` : dernier terme recherché dans l'agenda.
- `city` : ville utilisée pour demander la météo.
- `daily_water_target` : cible quotidienne d'hydratation en millilitres.
- `auth_user_id`, `auth_user_name`, `auth_user_email` : session locale actuelle.

### API météo

Open-Meteo, API publique sans clé :

- Géocodage : `https://geocoding-api.open-meteo.com/v1/search`
- Conditions actuelles : `https://api.open-meteo.com/v1/forecast`
- Champs affichés : température, code météo et vitesse du vent.

Les erreurs réseau et les villes introuvables sont présentées dans l'interface
avec une action de réessai.

## Lancer le projet

```sh
flutter pub get
flutter run
```

Le projet cible Android et le Web. Sur le Web, SQLite utilise WebAssembly et
IndexedDB grâce à `sqflite_common_ffi_web`.

Si tu régénères les fichiers de plateforme web, recrée les fichiers SQLite requis :

```sh
dart run sqflite_common_ffi_web:setup
```

## Tests

```sh
flutter test
flutter test --coverage
flutter analyze
```

Les tests de l'API utilisent un faux client HTTP; les tests des Providers et de
l'interface utilisent de faux services. Aucun test ne doit appeler Internet ni
ouvrir une vraie base de données.
