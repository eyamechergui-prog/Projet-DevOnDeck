import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { useAuth } from "../context/AuthContext";
import { getMesOffres } from "../services/offreService";
import { getCandidaturesRecues } from "../services/candidatureService";
import { getOrganizationProfile } from "../services/organizationProfileService";
import { getMessagesEnvoyes } from "../services/messageService";
import styles from "./Organization.module.css";

// Tableau de bord de l'organisation : profil, offres, candidatures et messages.
function Organization() {
  // Utilisateur connecté récupéré depuis le contexte d'authentification.
  const { user } = useAuth();
  // États locaux : profil, listes de données et indicateurs de chargement/erreur.
  const [profile, setProfile] = useState(null);
  const [offres, setOffres] = useState([]);
  const [candidatures, setCandidatures] = useState([]);
  const [messages, setMessages] = useState([]);
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");

  // Charge les données du tableau de bord en parallèle au montage du composant.
  useEffect(() => {
    // Drapeau pour ignorer la réponse si le composant est démonté avant la fin.
    let actif = true;
    // Promise.allSettled attend toutes les requêtes sans échouer si l'une échoue.
    Promise.allSettled([
      getOrganizationProfile(),
      getMesOffres(),
      getCandidaturesRecues(),
      getMessagesEnvoyes(),
    ]).then(([profilResult, offresResult, candidaturesResult, messagesResult]) => {
      if (!actif) return;
      // Remplit chaque état avec les données reçues quand la requête correspondante a réussi.
      if (profilResult.status === "fulfilled") setProfile(profilResult.value);
      if (offresResult.status === "fulfilled") setOffres(Array.isArray(offresResult.value.data) ? offresResult.value.data : []);
      if (candidaturesResult.status === "fulfilled") setCandidatures(Array.isArray(candidaturesResult.value.data) ? candidaturesResult.value.data : []);
      if (messagesResult.status === "fulfilled") setMessages(Array.isArray(messagesResult.value.data) ? messagesResult.value.data : []);
      // Affiche un message si au moins une des données principales n'a pas pu être chargée.
      setErreur([profilResult, offresResult, candidaturesResult].some((result) => result.status === "rejected")
        ? "Certaines données du tableau de bord n’ont pas pu être chargées."
        : "");
      // Le chargement est terminé, le tableau de bord peut s'afficher.
      setChargement(false);
    });
    // Nettoyage : signale que le composant est démonté.
    return () => { actif = false; };
  }, []);

  // Rendu : en-tête, statistiques et panneaux du tableau de bord.
  return (
    <div className={styles.container}>
      <header className={styles.header}>
        <div>
          <p className={styles.eyebrow}>Tableau de bord organisation</p>
          <h1 className={styles.title}>{profile?.organizationName || "Votre espace recrutement"}</h1>
        </div>
        <Link to="/organization/offres/ajouter" className={styles.primaryAction}>Publier une offre</Link>
      </header>

      {/* Messages d'erreur et de chargement. */}
      {erreur && <p className={styles.error} role="alert">{erreur}</p>}
      {chargement && <p className={styles.loading}>Chargement du tableau de bord...</p>}

      {/* Le contenu n'est affiché qu'une fois les données chargées. */}
      {!chargement && (
        <>
          {/* Cartes de statistiques : offres, candidatures et messages envoyés. */}
          <section className={styles.stats} aria-label="Résumé">
            <article className={styles.statCard}><span>Offres publiées</span><strong>{offres.length}</strong></article>
            <article className={styles.statCard}><span>Candidatures reçues</span><strong>{candidatures.length}</strong></article>
            <article className={styles.statCard}><span>Messages envoyés</span><strong>{messages.length}</strong></article>
          </section>

          {/* Grille des panneaux : profil, offres, candidatures et accès rapides. */}
          <div className={styles.grid}>
            <section className={styles.panel}>
              <div className={styles.panelHeader}><h2>Profil organisation</h2><Link to="/organization/profil">Gérer</Link></div>
              {profile ? (
                <div className={styles.profileSummary}><div><strong>{profile.organizationName || "Organisation"}</strong><p>{profile.city || profile.country || "Informations à compléter"}</p></div></div>
              ) : <p className={styles.empty}>Complétez le profil de votre organisation.</p>}
              <p className={styles.meta}>{profile?.contactFullName || user?.email}</p>
            </section>

            <section className={styles.panel}>
              <div className={styles.panelHeader}><h2>Offres publiées</h2><Link to="/organization/offres">Gérer</Link></div>
              {offres.length === 0 ? <p className={styles.empty}>Aucune offre publiée pour le moment.</p> : (
                <ul className={styles.list}>
                  {offres.slice(0, 4).map((offre) => (
                    <li key={offre.id}><div><strong>{offre.titre}</strong><span>{offre.datePublication ? `Publiée le ${offre.datePublication}` : "Offre active"}</span></div><Link to={`/organization/candidatures?offreId=${offre.id}`}>Candidatures</Link></li>
                  ))}
                </ul>
              )}
            </section>

            <section className={styles.panel}>
              <div className={styles.panelHeader}><h2>Candidatures récentes</h2><Link to="/organization/candidatures">Voir tout</Link></div>
              {candidatures.length === 0 ? <p className={styles.empty}>Aucune candidature reçue pour le moment.</p> : (
                <ul className={styles.list}>
                  {candidatures.slice(0, 4).map((candidature) => (
                    <li key={candidature.id}><div><strong>{`${candidature.firstName || ""} ${candidature.lastName || ""}`.trim() || candidature.email}</strong><span>{candidature.offreTitre}</span></div><span className={styles.status}>{candidature.statut === "EN_ATTENTE" ? "En attente" : candidature.statut}</span></li>
                  ))}
                </ul>
              )}
            </section>

            <section className={styles.panel}>
              <div className={styles.panelHeader}><h2>Accès rapides</h2></div>
              <div className={styles.quickLinks}>
                <Link to="/organization/developpeurs">Développeurs disponibles</Link>
                <Link to="/organization/recherche">Rechercher par compétences</Link>
                <Link to="/organization/messages">Messages envoyés</Link>
              </div>
            </section>
          </div>
        </>
      )}
    </div>
  );
}

export default Organization;
