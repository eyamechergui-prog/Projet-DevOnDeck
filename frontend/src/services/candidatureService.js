import axios from "axios";
import { getCurrentUser } from "./authService";

// Candidatures reçues : routes réservées aux organisations (voir SecurityConfig).
const API_URL = "http://localhost:8080/api/organisation";

const getConfig = () => {
  const user = getCurrentUser();
  return {
    headers: { Authorization: "Bearer " + user?.token },
  };
};

// Message lisible à partir d'une erreur axios : {"message": "..."} renvoyé par le backend
export function getCandidatureError(error) {
  const status = error.response?.status;
  const serverMessage = error.response?.data?.message;

  if (serverMessage) return serverMessage;
  if (status === 401) return "Session expirée. Veuillez vous reconnecter.";
  if (status === 403) return "Accès refusé.";
  if (status === 404) return "Offre introuvable.";
  if (!error.response) return "Impossible de contacter le serveur.";
  return "Impossible de charger les candidatures reçues.";
}

// Toutes les candidatures reçues par l'organisation connectée
export const getCandidaturesRecues = () => {
  return axios.get(`${API_URL}/candidatures`, getConfig());
};

// Candidatures reçues pour une offre précise de l'organisation connectée
export const getCandidaturesOffre = (offreId) => {
  return axios.get(`${API_URL}/offres/${offreId}/candidatures`, getConfig());
};
