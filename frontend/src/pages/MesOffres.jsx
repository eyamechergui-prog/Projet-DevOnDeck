
import { useState, useEffect } from "react";
import { Link } from "react-router-dom";

import {
  getMesOffres,
  supprimerOffre
} from "../services/offreService";

// Imports du matching
import { getMatching } from "../services/matchingService";
import MatchingResults from "../components/MatchingResults";

import styles from "./MesOffres.module.css";

function MesOffres() {

  const [offres, setOffres] = useState([]);
  const [message, setMessage] = useState("");

  // États du matching
  const [matchingResults, setMatchingResults] = useState({});
  const [matchingLoading, setMatchingLoading] = useState({});
  const [matchingErrors, setMatchingErrors] = useState({});
  const [matchingVisible, setMatchingVisible] = useState({});

  // Récupération des offres
  useEffect(() => {
    getMesOffres()
      .then((response) => {
        setOffres(response.data);
      })
      .catch(() => {
        setMessage("Impossible de charger les offres");
      });
  }, []);

  // Suppression d'une offre
  const handleSupprimer = async (id) => {

    if (!window.confirm(
      "Voulez-vous vraiment supprimer cette offre ?"
    )) {
      return;
    }

    try {

      await supprimerOffre(id);

      setOffres((anciennes) =>
        anciennes.filter((offre) => offre.id !== id)
      );

      setMessage("");

    } catch (error) {

      if (error.response?.status === 404) {

        setMessage("Cette offre n'existe plus.");

        setOffres((anciennes) =>
          anciennes.filter((offre) => offre.id !== id)
        );

      } else {
        setMessage("Impossible de supprimer l'offre");
      }
    }
  };

  // Récupération des résultats du matching
  const handleMatching = async (offreId) => {

    // Masquer les résultats s'ils sont déjà visibles
    if (matchingVisible[offreId]) {

      setMatchingVisible((prev) => ({
        ...prev,
        [offreId]: false
      }));

      return;
    }

    // Afficher la section matching
    setMatchingVisible((prev) => ({
      ...prev,
      [offreId]: true
    }));

    // Activer le chargement
    setMatchingLoading((prev) => ({
      ...prev,
      [offreId]: true
    }));

    // Réinitialiser les erreurs
    setMatchingErrors((prev) => ({
      ...prev,
      [offreId]: ""
    }));

    try {

      const response = await getMatching(offreId);

      setMatchingResults((prev) => ({
        ...prev,
        [offreId]: response.data
      }));

    } catch (error) {

      let erreur = "Impossible de charger le matching.";

      if (error.response?.status === 401) {
        erreur = "Session expirée. Veuillez vous reconnecter.";
      } else if (error.response?.status === 403) {
        erreur = "Accès refusé.";
      } else if (error.response?.status === 404) {
        erreur = "Offre introuvable.";
      }

      setMatchingErrors((prev) => ({
        ...prev,
        [offreId]: erreur
      }));

    } finally {

      setMatchingLoading((prev) => ({
        ...prev,
        [offreId]: false
      }));

    }
  };

  return (

    <div className={styles.container}>

      <h2>Mes offres</h2>

      <Link to="/organization/offres/ajouter">
        <button>Ajouter un poste</button>
      </Link>

      {message && (
        <p className={styles.erreur}>{message}</p>
      )}

      {offres.length === 0 && !message && (
        <p>Aucune offre publiée pour le moment.</p>
      )}

      {offres.map((offre) => (

        <div
          key={offre.id}
          className={styles.carteOffre}
        >

          <h3>{offre.titre}</h3>

          <p>{offre.description}</p>

          <p>
            <b>Compétences :</b>{" "}
            {offre.competences.join(", ")}
          </p>

          <p>
            Publiée le : {offre.datePublication}
          </p>

          <div className={styles.actions}>

            {/* Bouton matching */}
            <button
              type="button"
              className={styles.matching}
              onClick={() => handleMatching(offre.id)}
              disabled={matchingLoading[offre.id]}
            >
              {matchingLoading[offre.id]
                ? "Chargement..."
                : matchingVisible[offre.id]
                  ? "Masquer les résultats"
                  : "Voir les profils compatibles"}
            </button>

            {/* Candidatures reçues pour cette offre */}
            <Link
              to={`/organization/candidatures?offreId=${offre.id}`}
              className={styles.candidatures}
            >
              Voir les candidatures
            </Link>

            {/* Bouton de suppression existant */}
            <button
              type="button"
              className={styles.supprimer}
              onClick={() => handleSupprimer(offre.id)}
            >
              Supprimer
            </button>

          </div>

          {/* Affichage des résultats du matching */}
          {matchingVisible[offre.id] && (

            <div>

              {matchingLoading[offre.id] && (
                <p>Calcul du matching en cours...</p>
              )}

              {matchingErrors[offre.id] && (
                <p className={styles.erreur}>
                  {matchingErrors[offre.id]}
                </p>
              )}

              {!matchingLoading[offre.id] &&
                !matchingErrors[offre.id] &&
                matchingResults[offre.id] && (

                  <MatchingResults
                    results={matchingResults[offre.id]}
                  />

              )}

            </div>

          )}

        </div>

      ))}

    </div>

  );
}

export default MesOffres;
