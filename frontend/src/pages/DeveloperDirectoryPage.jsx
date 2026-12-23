import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { getAvailableDevelopers } from "../services/developerDirectoryService";
import ContactDeveloperModal from "../components/messages/ContactDeveloperModal";
import styles from "./DeveloperDirectoryPage.module.css";

function DeveloperDirectoryPage() {
  const [developers, setDevelopers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [contactTarget, setContactTarget] = useState(null);

  useEffect(() => {
    let active = true;

    async function loadDevelopers() {
      try {
        const data = await getAvailableDevelopers();
        if (!active) return;
        setDevelopers(Array.isArray(data) ? data : []);
      } catch (err) {
        if (!active) return;
        setError(
          err.message || "Impossible de charger les développeurs disponibles."
        );
      } finally {
        if (active) setLoading(false);
      }
    }

    loadDevelopers();

    return () => {
      active = false;
    };
  }, []);

  return (
    <div className={styles.container}>
      <div className={styles.wrapper}>
        <div className={styles.topNav}>
          <Link to="/organization" className={styles.backLink}>
            ← Retour à l&apos;espace organisation
          </Link>
          <Link to="/organization/recherche" className={styles.actionLink}>
            Rechercher et filtrer par compétences →
          </Link>
        </div>

        <div className={styles.headerCard}>
          <span className={styles.usTag}>Développeurs disponibles</span>
          <div className={styles.headerRow}>
            <div>
              <h1 className={styles.title}>Liste des développeurs disponibles</h1>
              <p className={styles.subtitle}>
                Consultez les profils disponibles sur DevOnDeck afin d&apos;identifier
                rapidement des candidats potentiels.
              </p>
            </div>
            {!loading && !error && (
              <div className={styles.counterBox}>
                <strong>{developers.length}</strong>
                <span>profil(s) disponible(s)</span>
              </div>
            )}
          </div>
        </div>

        {error && <div className={styles.errorBox}>{error}</div>}

        {loading ? (
          <div className={styles.stateCard}>
            Chargement des développeurs disponibles...
          </div>
        ) : developers.length === 0 ? (
          <div className={styles.stateCard}>
            Aucun développeur disponible pour le moment.
          </div>
        ) : (
          <div className={styles.cardsGrid}>
            {developers.map((dev) => (
              <article key={dev.developerId} className={styles.devCard}>
                <div className={styles.cardHeader}>
                  <div className={styles.avatarCircle}>
                    {(dev.firstName?.[0] || "D").toUpperCase()}
                    {(dev.lastName?.[0] || "").toUpperCase()}
                  </div>
                  <div className={styles.identity}>
                    <h2>
                      {dev.firstName} {dev.lastName}
                    </h2>
                    <p className={styles.roleTitle}>
                      {dev.title || "Développeur"}
                    </p>
                  </div>
                  {dev.availability && (
                    <span className={styles.availabilityBadge}>
                      {dev.availability}
                    </span>
                  )}
                </div>

                <div className={styles.metaList}>
                  {(dev.location || dev.country) && (
                    <span>
                      📍 {[dev.location, dev.country].filter(Boolean).join(", ")}
                    </span>
                  )}
                  {dev.experienceLevel && <span>💼 {dev.experienceLevel}</span>}
                  {dev.yearsOfExperience !== null &&
                    dev.yearsOfExperience !== undefined && (
                      <span>⏱️ {dev.yearsOfExperience} an(s) d&apos;exp.</span>
                    )}
                </div>

                {dev.bio && <p className={styles.bio}>{dev.bio}</p>}

                <div className={styles.skillsBlock}>
                  <span className={styles.skillsLabel}>Compétences :</span>
                  {dev.allCompetences && dev.allCompetences.length > 0 ? (
                    <div className={styles.badgesWrap}>
                      {dev.allCompetences.map((comp) => (
                        <span key={comp} className={styles.skillBadge}>
                          {comp}
                        </span>
                      ))}
                    </div>
                  ) : (
                    <span className={styles.noSkills}>Non renseignées</span>
                  )}
                </div>

                <div className={styles.cardFooter}>
                  <span className={styles.emailText}>✉️ {dev.email}</span>
                  <div className={styles.externalLinks}>
                    <button
                      type="button"
                      className={styles.contactBtn}
                      onClick={() => setContactTarget(dev)}
                    >
                      Contacter
                    </button>
                    {dev.githubUrl && (
                      <a
                        href={dev.githubUrl}
                        target="_blank"
                        rel="noreferrer"
                      >
                        GitHub
                      </a>
                    )}
                    {dev.linkedinUrl && (
                      <a
                        href={dev.linkedinUrl}
                        target="_blank"
                        rel="noreferrer"
                      >
                        LinkedIn
                      </a>
                    )}
                    {dev.portfolioUrl && (
                      <a
                        href={dev.portfolioUrl}
                        target="_blank"
                        rel="noreferrer"
                      >
                        Portfolio
                      </a>
                    )}
                  </div>
                </div>
              </article>
            ))}
          </div>
        )}
      </div>

      {contactTarget && (
        <ContactDeveloperModal
          developer={contactTarget}
          onClose={() => setContactTarget(null)}
        />
      )}
    </div>
  );
}

export default DeveloperDirectoryPage;
