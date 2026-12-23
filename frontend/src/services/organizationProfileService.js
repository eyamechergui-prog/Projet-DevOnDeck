const API_URL = (
  import.meta.env.VITE_API_BASE_URL ?? "http://localhost:8080"
).replace(/\/$/, "");

export class ApiError extends Error {
  constructor(message, status) {
    super(message);
    this.status = status;
  }
}

function getToken() {
  return localStorage.getItem("token");
}

async function request(path, { method = "GET", body, isFormData = false } = {}) {
  const headers = {};
  if (!isFormData) {
    headers["Content-Type"] = "application/json";
  }
  const token = getToken();
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  let response;
  try {
    response = await fetch(`${API_URL}${path}`, {
      method,
      headers,
      body: isFormData ? body : body ? JSON.stringify(body) : undefined,
    });
  } catch {
    throw new ApiError("Impossible de joindre le serveur.", 0);
  }

  const data = await response.json().catch(() => ({}));

  if (!response.ok) {
    throw new ApiError(
      data.message || messageForStatus(response.status),
      response.status
    );
  }

  return data;
}

function messageForStatus(status) {
  switch (status) {
    case 400:
      return "Données invalides.";
    case 401:
      return "Session expirée, veuillez vous reconnecter.";
    case 403:
      return "Accès refusé.";
    case 404:
      return "Profil introuvable.";
    default:
      return "Erreur serveur, réessayez plus tard.";
  }
}

export function getOrganizationProfile() {
  return request("/api/organisation/me/profile");
}

export function updateOrganizationProfile(formData) {
  return request("/api/organisation/me/profile", {
    method: "PUT",
    body: formData,
    isFormData: true,
  });
}

export function changeOrganizationPassword(payload) {
  return request("/api/organisation/me/profile/password", {
    method: "PUT",
    body: payload,
  });
}

export function getAssetUrl(path) {
  if (!path) {
    return null;
  }
  if (/^https?:\/\//i.test(path)) {
    return path;
  }
  return `${API_URL}${path.startsWith("/") ? "" : "/"}${path}`;
}
