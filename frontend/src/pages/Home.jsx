import { useState } from "react";
import { Link, Navigate } from "react-router-dom";
import { useAuth } from "../context/AuthContext";
import styles from "./Home.module.css";

// Routes réelles de l'application (voir App.jsx)
const CURRENT_YEAR = new Date().getFullYear();
const REGISTER_DEV = "/register?type=DEVELOPPEUR";
const REGISTER_ORG = "/register?type=ORGANISATION";

// Liens de navigation : ancres vers les sections de cette page
const NAV_LINKS = [
  { href: "#accueil", label: "Accueil" },
  { href: "#developpeurs", label: "Développeurs" },
  { href: "#organisations", label: "Organisations" },
  { href: "#a-propos", label: "À propos" },
];

/* ---------- Icônes simples (trait fin, couleur du texte) ---------- */
function Icon({ children }) {
  return (
    <svg
      className={styles.icon}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.5"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      {children}
    </svg>
  );
}

const IconProfile = () => (
  <Icon>
    <circle cx="12" cy="8" r="3.5" />
    <path d="M5 20c0-3.6 3.1-6 7-6s7 2.4 7 6" />
  </Icon>
);
const IconMatch = () => (
  <Icon>
    <circle cx="10.5" cy="10.5" r="6" />
    <path d="m15 15 5 5" />
    <path d="m8 10.5 1.8 1.8L13 9" />
  </Icon>
);
const IconChat = () => (
  <Icon>
    <path d="M4 5h16v11H9l-5 4z" />
  </Icon>
);
const IconOffer = () => (
  <Icon>
    <rect x="3.5" y="7" width="17" height="12" rx="1.5" />
    <path d="M9 7V5h6v2M3.5 12.5h17" />
  </Icon>
);
const IconCode = () => (
  <Icon>
    <path d="m8 8-4 4 4 4M16 8l4 4-4 4M13.5 6l-3 12" />
  </Icon>
);

/* ---------- Page ---------- */
function Home() {
  const { user } = useAuth();
  const [menuOpen, setMenuOpen] = useState(false);

  // Un utilisateur déjà connecté va directement à son espace
  if (user) {
    return (
      <Navigate
        to={user.role === "DEVELOPPEUR" ? "/developer" : "/organization"}
        replace
      />
    );
  }

  const closeMenu = () => setMenuOpen(false);

  return (
    <div className={styles.page} id="accueil">
      {/* ===== A. Navigation ===== */}
      <header className={styles.header}>
        <div className={styles.headerInner}>
          <a href="#accueil" className={styles.brand} aria-label="DevOnDeck, accueil">
            DevOnDeck
          </a>

          <button
            type="button"
            className={styles.menuButton}
            aria-expanded={menuOpen}
            aria-controls="home-nav"
            onClick={() => setMenuOpen((open) => !open)}
          >
            {menuOpen ? "Fermer" : "Menu"}
          </button>

          <nav
            id="home-nav"
            className={`${styles.nav} ${menuOpen ? styles.navOpen : ""}`}
            aria-label="Navigation principale"
          >
            <ul className={styles.navLinks}>
              {NAV_LINKS.map((link) => (
                <li key={link.href}>
                  <a href={link.href} onClick={closeMenu}>
                    {link.label}
                  </a>
                </li>
              ))}
            </ul>
            <div className={styles.navActions}>
              <Link to="/login" className={styles.btnOutline} onClick={closeMenu}>
                Connexion
              </Link>
              <Link to="/register" className={styles.btnPrimary} onClick={closeMenu}>
                Créer un compte
              </Link>
            </div>
          </nav>
        </div>
      </header>

      <main>
        {/* ===== B. Hero ===== */}
        <section className={styles.hero}>
          <div className={styles.heroInner}>
            <div className={styles.heroText}>
              <p className={styles.eyebrow}>Le recrutement tech, pensé autrement.</p>
              <h1>Le talent tech mérite les bonnes opportunités.</h1>
              <p className={styles.lead}>
                DevOnDeck connecte les développeurs qualifiés aux organisations qui
                recherchent les compétences nécessaires pour construire leurs projets.
              </p>
              <div className={styles.heroActions}>
                <Link to={REGISTER_DEV} className={styles.btnPrimary}>
                  Découvrir les opportunités
                </Link>
                <Link to={REGISTER_ORG} className={styles.btnOutline}>
                  Trouver des talents
                </Link>
              </div>
            </div>

            {/* Composition visuelle : exemple d'une offre, d'un profil et d'un message */}
            <div className={styles.showcase} aria-hidden="true">
              <p className={styles.showcaseTag}>Aperçu de la plateforme · exemple</p>

              <div className={styles.showCard}>
                <span className={styles.showLabel}>Offre</span>
                <strong>Développeur Back-End</strong>
                <div className={styles.chips}>
                  <span>Java</span>
                  <span>Spring</span>
                  <span>SQL</span>
                </div>
              </div>

              <div className={styles.showCard}>
                <span className={styles.showLabel}>Profil développeur</span>
                <strong>Développeur Full-Stack</strong>
                <div className={styles.chips}>
                  <span className={styles.chipMatch}>Java</span>
                  <span className={styles.chipMatch}>SQL</span>
                  <span>React</span>
                </div>
                <div className={styles.matchRow}>
                  <span>Matching</span>
                  <div className={styles.matchBar}>
                    <div className={styles.matchFill} />
                  </div>
                </div>
              </div>

              <div className={`${styles.showCard} ${styles.showMessage}`}>
                <span className={styles.showLabel}>Message</span>
                <p>Bonjour, votre profil nous intéresse.</p>
              </div>
            </div>
          </div>
        </section>

        {/* ===== C. Les deux espaces ===== */}
        <section className={styles.spaces} aria-labelledby="spaces-title">
          <div className={styles.sectionInner}>
            <h2 id="spaces-title" className={styles.sectionTitle}>
              Deux façons de faire avancer vos projets
            </h2>
            <p className={styles.sectionLead}>
              Que vous cherchiez une opportunité ou un talent, DevOnDeck vous donne
              un espace dédié.
            </p>

            <div className={styles.spaceGrid}>
              <article className={styles.spaceCard} id="developpeurs">
                <p className={styles.spaceLabel}>
                  <IconCode /> Espace Développeur
                </p>
                <h3>Faites évoluer votre carrière.</h3>
                <p className={styles.spaceText}>
                  Présentez vos compétences, valorisez vos projets et découvrez des
                  opportunités professionnelles adaptées à votre profil.
                </p>
                <ul className={styles.spaceList}>
                  <li>Langages, frameworks et bibliothèques</li>
                  <li>Bio et profil modifiables à tout moment</li>
                  <li>Candidature aux offres publiées</li>
                  <li>Messages reçus des organisations</li>
                </ul>
                <Link to={REGISTER_DEV} className={styles.btnPrimary}>
                  Créer un compte Développeur
                </Link>
              </article>

              <article className={styles.spaceCard} id="organisations">
                <p className={styles.spaceLabel}>
                  <IconOffer /> Espace Organisation
                </p>
                <h3>Trouvez les talents qui feront la différence.</h3>
                <p className={styles.spaceText}>
                  Publiez vos offres d&apos;emploi, identifiez les profils adaptés et
                  échangez directement avec les développeurs.
                </p>
                <ul className={styles.spaceList}>
                  <li>Publication et gestion de vos offres</li>
                  <li>Recherche et filtres par compétences</li>
                  <li>Matching entre profils et poste</li>
                  <li>Contact direct avec les candidats</li>
                </ul>
                <Link to={REGISTER_ORG} className={styles.btnPrimary}>
                  Créer un compte Organisation
                </Link>
              </article>
            </div>
          </div>
        </section>

        {/* ===== D. Comment ça marche ===== */}
        <section className={styles.how} id="a-propos" aria-labelledby="how-title">
          <div className={styles.sectionInner}>
            <h2 id="how-title" className={styles.sectionTitle}>
              Comment fonctionne DevOnDeck
            </h2>
            <ol className={styles.steps}>
              <li>
                <span className={styles.stepNumber}>01</span>
                <IconProfile />
                <h3>Créez votre profil</h3>
                <p>Développeurs et organisations rejoignent la plateforme.</p>
              </li>
              <li>
                <span className={styles.stepNumber}>02</span>
                <IconMatch />
                <h3>Trouvez votre correspondance</h3>
                <p>Découvrez des profils et des opportunités adaptés.</p>
              </li>
              <li>
                <span className={styles.stepNumber}>03</span>
                <IconChat />
                <h3>Entrez en contact</h3>
                <p>Échangez directement et faites avancer vos projets.</p>
              </li>
            </ol>
          </div>
        </section>

        {/* ===== E. Avantages ===== */}
        <section className={styles.features} aria-labelledby="features-title">
          <div className={styles.sectionInner}>
            <h2 id="features-title" className={styles.sectionTitle}>
              Ce que DevOnDeck vous apporte
            </h2>
            <div className={styles.featureGrid}>
              <div>
                <IconCode />
                <h3>Profils et compétences</h3>
                <p>Langages, frameworks et bibliothèques, présentés clairement.</p>
              </div>
              <div>
                <IconOffer />
                <h3>Offres d&apos;emploi</h3>
                <p>Publiez un poste avec les compétences recherchées.</p>
              </div>
              <div>
                <IconMatch />
                <h3>Matching</h3>
                <p>Comparaison automatique entre les profils et un poste.</p>
              </div>
              <div>
                <IconChat />
                <h3>Messagerie directe</h3>
                <p>Les organisations écrivent directement aux développeurs.</p>
              </div>
            </div>
          </div>
        </section>

        {/* ===== F. Appel à l'action final ===== */}
        <section className={styles.finalCta} aria-labelledby="final-title">
          <div className={styles.sectionInner}>
            <h2 id="final-title">Votre prochaine opportunité commence ici.</h2>
            <div className={styles.finalActions}>
              <Link to={REGISTER_DEV} className={styles.btnLight}>
                Rejoindre en tant que développeur
              </Link>
              <Link to={REGISTER_ORG} className={styles.btnLight}>
                Rejoindre en tant qu&apos;organisation
              </Link>
            </div>
          </div>
        </section>
      </main>

      {/* ===== G. Pied de page ===== */}
      <footer className={styles.footer}>
        <div className={styles.footerInner}>
          <a href="#accueil" className={styles.brand}>
            DevOnDeck
          </a>
          <ul className={styles.footerLinks}>
            {NAV_LINKS.map((link) => (
              <li key={link.href}>
                <a href={link.href}>{link.label}</a>
              </li>
            ))}
            <li>
              <Link to="/login">Connexion</Link>
            </li>
            <li>
              <Link to="/register">Créer un compte</Link>
            </li>
          </ul>
          <p className={styles.copyright}>
            © {CURRENT_YEAR} DevOnDeck. Tous droits réservés.
          </p>
        </div>
      </footer>
    </div>
  );
}

export default Home;
