
import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { getNombreNonLus } from "../services/messageService";
import { useAuth } from "../context/AuthContext";
import styles from "./Developer.module.css";

function Developer() {
  const { user, logout } = useAuth();
  const [nonLus, setNonLus] = useState(0);

  // US-17 : nombre de messages non lus (silencieux en cas d'erreur)
  useEffect(() => {
    getNombreNonLus()
      .then((response) => setNonLus(response.data.count))
      .catch(() => setNonLus(0));
  }, []);

  return (
    <div className={styles.container}>
      <div className={styles.intro}>
        <h1 className={styles.title}>Espace Développeur</h1>

        <p className={styles.info}>
          Bienvenue sur DevOnDeck !
        </p>

        <p className={styles.info}>
          Email : {user?.email}
        </p>

        <p className={styles.info}>
          Rôle : {user?.role}
        </p>

      </div>

      <div className={styles.actions}>
        <div className={styles.navigation}>
          <Link to="/profile" className={styles.navigationButton}>
            Mon profil
          </Link>

          <Link to="/developer/messages" className={styles.navigationButton}>
            Mes messages{nonLus > 0 ? ` (${nonLus})` : ""}
          </Link>

          <Link
            to="/profile/frameworks"
            className={styles.navigationButton}
          >
            Mes frameworks et bibliothèques
          </Link>
        </div>

        <button
          className={styles.logoutButton}
          onClick={logout}
        >
          Se déconnecter
        </button>
      </div>
    </div>
  );
}

export default Developer;

