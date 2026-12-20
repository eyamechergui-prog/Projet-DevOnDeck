import axios from "axios";
import { getCurrentUser } from "./authService";

// US-17 : mêmes routes que l'application mobile (backend Spring Boot partagé).
// /api/organisation/** : réservé aux organisations, /api/developpeur/** : aux développeurs.
const ORG_URL = "http://localhost:8080/api/organisation/messages";
const DEV_URL = "http://localhost:8080/api/developpeur/messages";

export const MESSAGE_MAX_LENGTH = 2000;

const getConfig = () => {
  const user = getCurrentUser();
  return {
    headers: { Authorization: "Bearer " + user?.token },
  };
};

// Message lisible à partir d'une erreur axios : {"message": "..."} renvoyé par le backend
export function getMessageError(error) {
  const status = error.response?.status;
  const serverMessage = error.response?.data?.message;

  if (serverMessage) return serverMessage;
  if (status === 401) return "Session expirée. Veuillez vous reconnecter.";
  if (status === 403) return "Accès refusé.";
  if (!error.response) return "Impossible de contacter le serveur.";
  return "Une erreur est survenue. Réessayez plus tard.";
}

// Organisation : envoyer un message à un développeur
export const envoyerMessage = (recipientId, content) => {
  return axios.post(ORG_URL, { recipientId, content }, getConfig());
};

// Organisation : messages envoyés
export const getMessagesEnvoyes = () => {
  return axios.get(ORG_URL, getConfig());
};

// Développeur : boîte de réception
export const getMessagesRecus = () => {
  return axios.get(DEV_URL, getConfig());
};

// Développeur : nombre de messages non lus
export const getNombreNonLus = () => {
  return axios.get(`${DEV_URL}/unread-count`, getConfig());
};

// Développeur : marquer un message comme lu
export const marquerCommeLu = (id) => {
  return axios.put(`${DEV_URL}/${id}/read`, null, getConfig());
};
