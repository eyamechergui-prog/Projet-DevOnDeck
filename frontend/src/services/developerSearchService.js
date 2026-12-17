import { getCurrentUser } from "./authService";

const API_URL = "http://localhost:8080/api/organisation/recherche";

function authHeaders() {
  const user = getCurrentUser();
  return {
    Authorization: "Bearer " + user?.token,
  };
}

export async function searchDevelopers(filters = {}) {
  const params = new URLSearchParams();

  if (filters.skills && filters.skills.length > 0) {
    params.set("skills", filters.skills.join(","));
  }
  if (filters.query && filters.query.trim()) {
    params.set("q", filters.query.trim());
  }
  if (filters.experienceLevel) {
    params.set("experienceLevel", filters.experienceLevel);
  }
  if (filters.availability) {
    params.set("availability", filters.availability);
  }
  if (filters.matchMode) {
    params.set("matchMode", filters.matchMode);
  }

  const queryString = params.toString();
  const url = queryString
    ? `${API_URL}/developpeurs?${queryString}`
    : `${API_URL}/developpeurs`;

  const response = await fetch(url, {
    method: "GET",
    headers: authHeaders(),
  });

  const data = await response.json().catch(() => ({}));

  if (!response.ok) {
    throw new Error(
      data.message || "Impossible de rechercher les profils développeurs."
    );
  }

  return data;
}

export async function getSkillSuggestions() {
  const response = await fetch(`${API_URL}/competences`, {
    method: "GET",
    headers: authHeaders(),
  });

  const data = await response.json().catch(() => ({}));

  if (!response.ok) {
    throw new Error(
      data.message || "Impossible de charger les suggestions de compétences."
    );
  }

  return data;
}
