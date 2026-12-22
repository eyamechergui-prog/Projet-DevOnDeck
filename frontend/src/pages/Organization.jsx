import { Link } from "react-router-dom";
import { useAuth } from "../context/AuthContext";
import styles from "./Organization.module.css";

function Organization() {
  const { user, logout } = useAuth();

  return (
    <div className={styles.container}>
      <div className={styles.card}>
        <h1 className={styles.title}>Espace Organisation</h1>

        <p className={styles.info}>
          Bienvenue sur DevOnDeck !
        </p>

        <p className={styles.info}>
          Email : {user.email}
        </p>

        <p className={styles.info}>
          Rôle : {user.role}
        </p>
        <div className={styles.featureActions}>
          <Link to="/organization/profil" className={styles.featureLink}>
            Mon profil
          </Link>
          <Link to="/organization/offres" className={styles.featureLink}>
            Mes offres
          </Link>
          <Link to="/organization/developpeurs" className={styles.featureLink}>
            Développeurs disponibles
          </Link>
          <Link to="/organization/recherche" className={styles.featureLink}>
            Rechercher par compétences
          </Link>
          <Link to="/organization/messages" className={styles.featureLink}>
            Messages envoyés
          </Link>
        </div>
        <button className={styles.logoutButton} onClick={logout}>
          Se déconnecter
        </button>
      </div>
    </div>
  );
}

export default Organization;
