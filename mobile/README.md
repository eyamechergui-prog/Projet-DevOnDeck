# DevOnDeck – application mobile (Flutter)

Application mobile de DevOnDeck. Elle utilise **le backend Spring Boot et la base
PostgreSQL existants** (aucun serveur n'est créé côté mobile).

## Authentification (US-20 à US-23)

- Inscription développeur : `POST /api/auth/register/developer` (multipart)
- Inscription organisation : `POST /api/auth/register/organization` (multipart)
- Connexion : `POST /api/auth/login` → `{token, email, role}`
- Vérification de session : `GET /api/auth/me`
- Le JWT est enregistré avec `flutter_secure_storage` (Keystore Android),
  jamais le mot de passe.

## Matching des offres

Depuis « Mes offres », une organisation peut ouvrir « Voir les profils
compatibles » pour consulter les développeurs correspondants à une offre.
L'écran appelle `GET /api/organisation/offres/{id}/matching` avec le JWT de la
session courante.

### Organisation du code

| Dossier | Rôle |
|---|---|
| `lib/config/` | `api_config.dart` (adresse du backend), couleurs, listes de choix |
| `lib/models/` | `AuthSession` (token, email, rôle), `SelectedFile` |
| `lib/services/` | `auth_service.dart` (appels HTTP), `session_storage.dart` (stockage sécurisé) |
| `lib/providers/` | `auth_provider.dart` (connexion, session, déconnexion) |
| `lib/screens/` | `login_screen`, `register_screen`, `auth_gate`, `home_shell` |
| `lib/widgets/` | champs, boutons et formulaires d'inscription |
| `lib/utils/` | validations, lecture de l'expiration du JWT, choix de fichiers |

## Lancer le projet

1. Démarrer PostgreSQL puis le backend (`backend/`) : `./mvnw spring-boot:run`
2. Dans `mobile/` :

```bash
flutter pub get

# Émulateur Android (10.0.2.2 = votre ordinateur, déjà configuré par défaut)
flutter run

# Téléphone physique : mettez l'IP locale de votre ordinateur (même Wi-Fi)
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
```

Sur un téléphone physique, le pare-feu de l'ordinateur doit autoriser le port 8080.

## Vérifications

```bash
flutter analyze
flutter test
```
