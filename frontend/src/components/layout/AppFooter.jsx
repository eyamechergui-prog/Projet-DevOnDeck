import { Link } from "react-router-dom";
import { useAuth } from "../../context/AuthContext";
import styles from "./AppLayout.module.css";

const CURRENT_YEAR = new Date().getFullYear();

function AppFooter() {
  const { user } = useAuth();
  const isDeveloper = user?.role === "DEVELOPPEUR";
  const isOrganization = user?.role === "ORGANISATION";

  const platformLinks = user
    ? isDeveloper
      ? [
          { to: "/developer", label: "Espace développeur" },
          { to: "/developer/offres", label: "Offres disponibles" },
          { to: "/developer/messages", label: "Mes messages" },
        ]
      : isOrganization
        ? [
            { to: "/organization", label: "Espace organisation" },
            { to: "/organization/offres", label: "Mes offres" },
            { to: "/organization/messages", label: "Messages envoyés" },
            {
              to: "/organization/offres/ajouter",
              label: "Ajouter un poste",
            },
          ]
        : []
    : [
        { to: "/login", label: "Connexion" },
        { to: "/register", label: "Créer un compte" },
      ];

  const accountLinks = user
    ? isDeveloper
      ? [
          { to: "/profile", label: "Mon profil" },
          {
            to: "/profile/frameworks",
            label: "Mes frameworks et bibliothèques",
          },
        ]
      : isOrganization
        ? [{ to: "/organization", label: "Espace organisation" }]
        : []
    : [
        { to: "/login", label: "Connexion" },
        { to: "/register", label: "Créer un compte" },
      ];

  function renderLink({ to, label }) {
    return (
      <li key={to}>
        <Link to={to}>{label}</Link>
      </li>
    );
  }

  return (
    <footer className={styles.footer}>
      <div className={styles.footerInner}>
        <div className={styles.footerColumns}>
          <section className={styles.footerBrand}>
            <Link
              to={
                isDeveloper
                  ? "/developer"
                  : isOrganization
                    ? "/organization"
                    : "/login"
              }
              className={styles.footerLogo}
            >
              DevOnDeck
            </Link>
            <p className={styles.footerTagline}>
              Le recrutement tech, pensé autrement.
            </p>
            <p className={styles.footerDescription}>
              La plateforme qui met en relation développeurs et organisations.
            </p>
          </section>

          <nav aria-label="Liens de la plateforme">
            <h2 className={styles.footerHeading}>Plateforme</h2>
            <ul className={styles.footerLinks}>{platformLinks.map(renderLink)}</ul>
          </nav>

          <nav aria-label="Liens du compte">
            <h2 className={styles.footerHeading}>Mon compte</h2>
            <ul className={styles.footerLinks}>{accountLinks.map(renderLink)}</ul>
          </nav>
        </div>

        <div className={styles.copyright}>
          © {CURRENT_YEAR} DevOnDeck. Tous droits réservés.
        </div>
      </div>
    </footer>
  );
}

export default AppFooter;
