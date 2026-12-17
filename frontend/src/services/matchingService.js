import axios from "axios";
import { getCurrentUser } from "./authService";

const API_URL = "http://localhost:8080/api/organisation/offres";

const getConfig = () => {
  const user = getCurrentUser();

  return {
    headers: {
      Authorization: "Bearer " + user?.token,
    },
  };
};

export const getMatching = (offreId) => {
  return axios.get(
    `${API_URL}/${offreId}/matching`,
    getConfig()
  );
};