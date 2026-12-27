import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { getMessagesRecus, getNombreNonLus } from "../services/messageService";
import { getOffresDisponibles } from "../services/offreDeveloppeurService";
import { getMyProfile } from "../profile/services/profileService";
import { useAuth } from "../context/AuthContext";
import styles from "./Developer.module.css";

function Developer() {
  const { user } = useAuth();
  const [nonLus, setNonLus] = useState(0);
  const [offres, setOffres] = useState([]);
  const [messages, setMessages] = useState([]);
  const [profile, setProfile] = useState(null);
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");

  useEffect(() => {
    let actif = true;

    Promise.allSettled([
      getMyProfile(),
      getOffresDisponibles(),
      getMessagesRecus(),
      getNombreNonLus(),
    ]).then(([profilResult, offresResult, messagesResult, unreadResult]) => {
      if (!actif) return;
      if (profilResult.status === "fulfilled") setProfile(profilResult.value);
      if (offresResult.status === "fulfilled") {
        setOffres(Array.isArray(offresResult.value.data) ? offresResult.value.data : []);
      }
      if (messagesResult.status === "fulfilled") {
        setMessages(Array.isArray(messagesResult.value.data) ? messagesResult.value.data : []);
      }
      if (unreadResult.status === "fulfilled") {
        setNonLus(unreadResult.value.data?.count ?? 0);
      }
      setErreur([profilResult, offresResult, messagesResult].some((result) => result.status === "rejected")
        ? "Certaines données du tableau de bord n’ont pas pu être chargées."
        : "");
      setChargement(false);
    });

    return () => { actif = false; };
  }, []);

  const candidatures = offres.filter((offre) => offre.dejaPostule);
  const nom = [profile?.firstName, profile?.lastName].filter(Boolean).join(" ");

  return (
    <div className={styles.container}>
      <header className={styles.header}>
        <div>
          <p className={styles.eyebrow}>Tableau de bord développeur</p>
          <h1 className={styles.title}>Bonjour{nom ? `, ${nom}` : ""}</h1>
        </div>
        <Link to="/profile" className={styles.primaryAction}>Modifier mon profil</Link>
      </header>

      {erreur && <p className={styles.error} role="alert">{erreur}</p>}
      {chargement && <p className={styles.loading}>Chargement du tableau de bord...</p>}

      {!chargement && (
        <>
          <section className={styles.stats} aria-label="Résumé">
            <article className={styles.statCard}><span>Candidatures envoyées</span><strong>{candidatures.length}</strong></article>
            <article className={styles.statCard}><span>Offres disponibles</span><strong>{offres.length}</strong></article>
            <article className={styles.statCard}><span>Messages non lus</span><strong>{nonLus}</strong></article>
          </section>

          <div className={styles.grid}>
            <section className={styles.panel}>
              <div className={styles.panelHeader}><h2>Mon profil</h2><Link to="/profile">Voir le profil</Link></div>
              {profile ? (
                <div className={styles.profileSummary}>
                  <div><strong>{profile.title || "Développeur"}</strong>{profile.location && <p>{profile.location}</p>}</div>
                  {profile.availability && <span className={styles.badge}>{profile.availability}</span>}
                </div>
              ) : <p className={styles.empty}>Complétez votre profil pour valoriser vos candidatures.</p>}
              <p className={styles.meta}>Compte : {user?.email}</p>
            </section>

            <section className={styles.panel}>
              <div className={styles.panelHeader}><h2>Mes candidatures</h2><Link to="/developer/offres">Voir les offres</Link></div>
              {candidatures.length === 0 ? <p className={styles.empty}>Vous n’avez encore postulé à aucune offre.</p> : (
                <ul className={styles.list}>
                  {candidatures.slice(0, 4).map((offre) => (
                    <li key={offre.id}><div><strong>{offre.titre}</strong><span>{offre.organisation || "Organisation"}</span></div><span className={styles.status}>En attente</span></li>
                  ))}
                </ul>
              )}
            </section>

            <section className={styles.panel}>
              <div className={styles.panelHeader}><h2>Messages récents</h2><Link to="/developer/messages">Voir la messagerie</Link></div>
              {messages.length === 0 ? <p className={styles.empty}>Aucun message reçu pour le moment.</p> : (
                <ul className={styles.list}>
                  {messages.slice(0, 4).map((message) => (
                    <li key={message.id}><div><strong>{message.senderName}</strong><span>{message.content}</span></div>{!message.read && <span className={styles.status}>Nouveau</span>}</li>
                  ))}
                </ul>
              )}
            </section>

            <section className={styles.panel}>
              <div className={styles.panelHeader}><h2>Dernières offres</h2><Link to="/developer/offres">Toutes les offres</Link></div>
              {offres.length === 0 ? <p className={styles.empty}>Aucune offre disponible pour le moment.</p> : (
                <ul className={styles.list}>
                  {offres.slice(0, 4).map((offre) => (
                    <li key={offre.id}><div><strong>{offre.titre}</strong><span>{offre.organisation}</span></div>{offre.dejaPostule && <span className={styles.status}>Postulée</span>}</li>
                  ))}
                </ul>
              )}
            </section>
          </div>
        </>
      )}
    </div>
  );
}

export default Developer;
