import { useEffect, useState } from "react";
import { Link, useSearchParams } from "react-router-dom";
import ContactDeveloperModal from "../components/messages/ContactDeveloperModal";
import {
  getCandidatureError,
  getCandidaturesOffre,
  getCandidaturesRecues,
} from "../services/candidatureService";
import styles from "./CandidaturesRecues.module.css";

function formaterDate(valeur) {
  if (!valeur) return "";
  const texte = String(valeur);
  const match = texte.match(/^(\d{4})-(\d{2})-(\d{2})/);
  if (match) return `${match[3]}/${match[2]}/${match[1]}`;
  const date = new Date(texte);
  if (Number.isNaN(date.getTime())) return texte;
  return date.toLocaleDateString("fr-FR", { dateStyle: "long" });
}

function formaterStatut(statut) {
  if (statut === "EN_ATTENTE") return "En attente";
  return statut || "";
}

function initiales(candidature) {
  const prenom = (candidature.firstName || "").trim();
  const nom = (candidature.lastName || "").trim();
  const lettres = `${prenom[0] || ""}${nom[0] || ""}`.toUpperCase();
  return lettres || "D";
}

// Candidatures reçues : l'organisation consulte les développeurs qui ont
// postulé à ses offres (même structure et même thème que les autres pages
// de l'espace organisation).
function CandidaturesRecues() {
  const [searchParams] = useSearchParams();
  const offreIdParam = searchParams.get("offreId");
  const filtreOffreId =
    offreIdParam && /^\d+$/.test(offreIdParam) ? Number(offreIdParam) : null;

  const [candidatures, setCandidatures] = useState([]);
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");
  const [contactTarget, setContactTarget] = useState(null);
  const [rafraichissement, setRafraichissement] = useState(0);

  useEffect(() => {
    let actif = true;

    const requete = filtreOffreId
      ? getCandidaturesOffre(filtreOffreId)
      : getCandidaturesRecues();

    requete
      .then((response) => {
        if (!actif) return;
        setCandidatures(Array.isArray(response.data) ? response.data : []);
        setErreur("");
      })
      .catch((error) => {
        if (!actif) return;
        setCandidatures([]);
        setErreur(getCandidatureError(error));
      })
      .finally(() => {
        if (actif) setChargement(false);
      });

    return () => {
      actif = false;
    };
  }, [filtreOffreId, rafraichissement]);

  const recharger = () => {
    setChargement(true);
    setErreur("");
    setRafraichissement((valeur) => valeur + 1);
  };

  const offreTitre =
    candidatures.length > 0 && candidatures[0].offreTitre
      ? candidatures[0].offreTitre
      : filtreOffreId
        ? `Offre #${filtreOffreId}`
        : "";

  return (
    <div className={styles.page}>
      <div className={styles.container}>
        <div className={styles.navigation}>
          <Link to="/organization/offres" className={styles.retour}>
            ← Retour à mes offres
          </Link>
          {filtreOffreId && (
            <Link
              to="/organization/candidatures"
              className={styles.lien}
              onClick={() => {
                setChargement(true);
                setErreur("");
              }}
            >
              Voir toutes les candidatures
            </Link>
          )}
        </div>

        <header className={styles.entete}>
          <div className={styles.enteteTexte}>
            <span className={styles.eyebrow}>Espace organisation</span>
            <h2 className={styles.titre}>Candidatures reçues</h2>
            <p className={styles.sousTitre}>
              {filtreOffreId
                ? `Candidatures reçues pour l'offre « ${offreTitre} ».`
                : "Retrouvez les développeurs qui ont postulé à vos offres et contactez-les directement."}
            </p>
          </div>

          <div className={styles.enteteActions}>
            <span className={styles.compteur}>
              {chargement
                ? "Chargement..."
                : `${candidatures.length} candidature(s)`}
            </span>
            <button
              type="button"
              className={styles.actualiser}
              onClick={recharger}
              disabled={chargement}
            >
              Actualiser
            </button>
          </div>
        </header>

        {erreur && (
          <p className={styles.erreur} role="alert">
            {erreur}
          </p>
        )}

        {chargement && (
          <p className={styles.vide}>Chargement des candidatures...</p>
        )}

        {!chargement && !erreur && candidatures.length === 0 && (
          <p className={styles.vide}>
            Aucune candidature reçue pour le moment.
          </p>
        )}

        {!chargement && candidatures.length > 0 && (
          <div className={styles.liste}>
            {candidatures.map((candidature) => {
              const localisation = [
                candidature.location,
                candidature.country,
              ]
                .filter((valeur) => valeur && valeur.trim())
                .join(", ");

              return (
                <article key={candidature.id} className={styles.carte}>
                  <div className={styles.carteEntete}>
                    <span className={styles.avatar}>
                      {initiales(candidature)}
                    </span>
                    <div className={styles.identite}>
                      <h3>
                        {candidature.firstName} {candidature.lastName}
                      </h3>
                      <p>{candidature.title || "Développeur"}</p>
                    </div>
                    {candidature.availability && (
                      <span className={styles.badgeDispo}>
                        {candidature.availability}
                      </span>
                    )}
                  </div>

                  <div className={styles.meta}>
                    {candidature.email && (
                      <span>Email : {candidature.email}</span>
                    )}
                    {localisation && (
                      <span>Localisation : {localisation}</span>
                    )}
                    {candidature.experienceLevel && (
                      <span>Expérience : {candidature.experienceLevel}</span>
                    )}
                    {candidature.yearsOfExperience !== null &&
                      candidature.yearsOfExperience !== undefined && (
                        <span>
                          {candidature.yearsOfExperience} an(s) d&apos;expérience
                        </span>
                      )}
                  </div>

                  {candidature.bio && (
                    <p className={styles.bio}>{candidature.bio}</p>
                  )}

                  <div className={styles.competencesBloc}>
                    <span className={styles.competencesLabel}>
                      Compétences :
                    </span>
                    {candidature.competences &&
                    candidature.competences.length > 0 ? (
                      <div className={styles.competences}>
                        {candidature.competences.map((competence) => (
                          <span key={competence} className={styles.badge}>
                            {competence}
                          </span>
                        ))}
                      </div>
                    ) : (
                      <span className={styles.aucune}>
                        Non renseignées
                      </span>
                    )}
                  </div>

                  <div className={styles.offreInfo}>
                    <span>
                      Offre : <strong>{candidature.offreTitre}</strong>
                    </span>
                    <span>
                      Postulé le {formaterDate(candidature.datePostulation)}
                    </span>
                    <span className={styles.statut}>
                      {formaterStatut(candidature.statut)}
                    </span>
                  </div>

                  <div className={styles.pied}>
                    <button
                      type="button"
                      className={styles.contact}
                      onClick={() => setContactTarget(candidature)}
                    >
                      Contacter
                    </button>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </div>

      {contactTarget && (
        <ContactDeveloperModal
          developer={{
            developerId: contactTarget.developerId,
            firstName: contactTarget.firstName,
            lastName: contactTarget.lastName,
            title: contactTarget.title,
          }}
          onClose={() => setContactTarget(null)}
        />
      )}
    </div>
  );
}

export default CandidaturesRecues;
