import { getCurrentUser } from "./authService";

const API_URL = "http://localhost:8080/api/organisation/developpeurs";

export async function getAvailableDevelopers() {
  const user = getCurrentUser();

  const response = await fetch(API_URL, {
    method: "GET",
    headers: {
      Authorization: "Bearer " + user?.token,
    },
  });

  const data = await response.json().catch(() => ({}));

  if (!response.ok) {
    throw new Error(
      data.message || "Impossible de charger la liste des développeurs disponibles."
    );
  }

  return data;
}
