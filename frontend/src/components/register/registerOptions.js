export const COUNTRIES = [
  "Tunisie",
  "France",
  "Maroc",
  "Algérie",
  "Belgique",
  "Canada",
  "Suisse",
  "Allemagne",
  "Autre",
];

export const TUNISIA_GOVERNORATES = [
  "Tunis",
  "Ariana",
  "Ben Arous",
  "Manouba",
  "Nabeul",
  "Zaghouan",
  "Bizerte",
  "Béja",
  "Jendouba",
  "Kef",
  "Siliana",
  "Sousse",
  "Monastir",
  "Mahdia",
  "Sfax",
  "Kairouan",
  "Kasserine",
  "Sidi Bouzid",
  "Gabès",
  "Médenine",
  "Tataouine",
  "Gafsa",
  "Tozeur",
  "Kébili",
];

export const SECTORS = [
  "Développement logiciel / IT",
  "Services numériques (ESN)",
  "Fintech / Banque / Assurance",
  "E-commerce / Retail",
  "Télécommunications",
  "Intelligence Artificielle / Data",
  "Cybersécurité",
  "Santé / Biotech",
  "Éducation / EdTech",
  "Industrie / Ingénierie",
  "Autre",
];

export const COMPANY_SIZES = [
  "1 - 10 employés",
  "11 - 50 employés",
  "51 - 200 employés",
  "201 - 500 employés",
  "500+ employés",
];

export const EXPERIENCE_LEVELS = [
  "Junior (0 - 2 ans)",
  "Confirmé (2 - 5 ans)",
  "Senior (5 - 8 ans)",
  "Lead / Architecte (8+ ans)",
  "Étudiant / Stagiaire",
];

export const AVAILABILITIES = [
  "Immédiate",
  "Sous 15 jours",
  "Sous 1 mois",
  "Sous 3 mois",
  "À l'écoute d'opportunités",
];

export const MAX_IMAGE_SIZE = 5 * 1024 * 1024;
export const MAX_RESUME_SIZE = 10 * 1024 * 1024;

export function isValidEmail(value) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value.trim());
}

export function isValidOptionalUrl(value) {
  const trimmed = value.trim();
  if (!trimmed) {
    return true;
  }
  try {
    const parsed = new URL(trimmed);
    return parsed.protocol === "http:" || parsed.protocol === "https:";
  } catch {
    return false;
  }
}

export function isValidImageFile(file) {
  if (!file) {
    return true;
  }
  const allowedTypes = ["image/png", "image/jpeg", "image/webp"];
  return allowedTypes.includes(file.type) && file.size <= MAX_IMAGE_SIZE;
}

export function isValidResumeFile(file) {
  if (!file) {
    return true;
  }
  const lowerName = file.name.toLowerCase();
  const hasValidExt =
    lowerName.endsWith(".pdf") ||
    lowerName.endsWith(".doc") ||
    lowerName.endsWith(".docx");
  return hasValidExt && file.size <= MAX_RESUME_SIZE;
}
