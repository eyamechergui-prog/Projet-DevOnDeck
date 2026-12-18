// Listes de choix des formulaires d'inscription.
// Copie exacte de registerOptions.js (version web).
const List<String> countries = [
  'Tunisie',
  'France',
  'Maroc',
  'Algérie',
  'Belgique',
  'Canada',
  'Suisse',
  'Allemagne',
  'Autre',
];

const List<String> tunisiaGovernorates = [
  'Tunis',
  'Ariana',
  'Ben Arous',
  'Manouba',
  'Nabeul',
  'Zaghouan',
  'Bizerte',
  'Béja',
  'Jendouba',
  'Kef',
  'Siliana',
  'Sousse',
  'Monastir',
  'Mahdia',
  'Sfax',
  'Kairouan',
  'Kasserine',
  'Sidi Bouzid',
  'Gabès',
  'Médenine',
  'Tataouine',
  'Gafsa',
  'Tozeur',
  'Kébili',
];

const List<String> sectors = [
  'Développement logiciel / IT',
  'Services numériques (ESN)',
  'Fintech / Banque / Assurance',
  'E-commerce / Retail',
  'Télécommunications',
  'Intelligence Artificielle / Data',
  'Cybersécurité',
  'Santé / Biotech',
  'Éducation / EdTech',
  'Industrie / Ingénierie',
  'Autre',
];

const List<String> companySizes = [
  '1 - 10 employés',
  '11 - 50 employés',
  '51 - 200 employés',
  '201 - 500 employés',
  '500+ employés',
];

const List<String> experienceLevels = [
  'Junior (0 - 2 ans)',
  'Confirmé (2 - 5 ans)',
  'Senior (5 - 8 ans)',
  'Lead / Architecte (8+ ans)',
  'Étudiant / Stagiaire',
];

const List<String> availabilities = [
  'Immédiate',
  'Sous 15 jours',
  'Sous 1 mois',
  'Sous 3 mois',
  "À l'écoute d'opportunités",
];

/// Tailles maximales acceptées par le backend (FileStorageService).
const int maxImageSize = 5 * 1024 * 1024;
const int maxResumeSize = 10 * 1024 * 1024;
