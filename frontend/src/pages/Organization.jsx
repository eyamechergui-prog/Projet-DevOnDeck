import { Link } from "react-router-dom";
import { useAuth } from "../context/AuthContext";
import styles from "./Organization.module.css";

function Organization() {
  const { user, logout } = useAuth();

  return (
    <div className={styles.container}>
      <aside className={styles.sidebar}>
        <span className={styles.brandLabel}>
          DevOnDeck · Espace Organisation
        </span>

        <div className={styles.intro}>
          <h1 className={styles.title}>
            Recrutez les talents tech qui vous correspondent.
          </h1>

          <p className={styles.description}>
            Gérez vos offres et trouvez les développeurs
            adaptés à vos besoins.
          </p>
        </div>

        <div className={styles.account}>
          <span className={styles.accountLabel}>
            Compte connecté
          </span>

          <p>{user?.email}</p>
          <p>Rôle : Organisation</p>
        </div>
      </aside>

      <section className={styles.content}>
        <div className={styles.card}>
          <h2 className={styles.heading}>
            Bienvenue sur DevOnDeck
          </h2>

          <p className={styles.subtitle}>
            Votre espace de recrutement
          </p>

          <div className={styles.featureActions}>
            <Link
              to="/organization/profil"
              className={styles.featureLink}
            >
              <div>
                <h3>Mon profil</h3>
                <p>
                  Consultez et mettez à jour les informations de votre
                  organisation.
                </p>
              </div>
              <span className={styles.arrow} aria-hidden="true">
                →
              </span>
            </Link>

            <Link
              to="/organization/offres"
              className={styles.featureLink}
            >
              <div>
                <h3>Mes offres</h3>
                <p>
                  Gérez vos offres et consultez les résultats
                  du matching.
                </p>
              </div>
              <span className={styles.arrow} aria-hidden="true">
                →
              </span>
            </Link>

            <Link
              to="/organization/candidatures"
              className={styles.featureLink}
            >
              <div>
                <h3>Candidatures reçues</h3>
                <p>
                  Consultez les développeurs qui ont postulé à vos offres.
                </p>
              </div>
              <span className={styles.arrow} aria-hidden="true">
                →
              </span>
            </Link>

            <Link
              to="/organization/developpeurs"
              className={styles.featureLink}
            >
              <div>
                <h3>Développeurs disponibles</h3>
                <p>
                  Découvrez les profils des développeurs
                  disponibles.
                </p>
              </div>
              <span className={styles.arrow} aria-hidden="true">
                →
              </span>
            </Link>

            <Link
              to="/organization/recherche"
              className={styles.featureLink}
            >
              <div>
                <h3>Rechercher par compétences</h3>
                <p>
                  Trouvez les développeurs possédant
                  les compétences recherchées.
                </p>
              </div>
              <span className={styles.arrow} aria-hidden="true">
                →
              </span>
            </Link>

            <Link
              to="/organization/messages"
              className={styles.featureLink}
            >
              <div>
                <h3>Messages envoyés</h3>
                <p>
                  Retrouvez les échanges avec les développeurs contactés.
                </p>
              </div>
              <span className={styles.arrow} aria-hidden="true">
                →
              </span>
            </Link>
          </div>

          <button
            type="button"
            className={styles.logoutButton}
            onClick={logout}
          >
            Se déconnecter
          </button>
        </div>
      </section>
    </div>
  );
}

export default Organization;