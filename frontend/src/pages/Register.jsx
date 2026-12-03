import { useState } from "react";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import styles from "./Register.module.css";
import DeveloperRegisterForm from "../components/register/DeveloperRegisterForm";
import OrganizationRegisterForm from "../components/register/OrganizationRegisterForm";
import { registerDeveloper, registerOrganization } from "../services/authService";

const PROFILE_META = {
  ORGANISATION: {
    badge: "Espace Recruteur & Entreprise",
    title: "Créer un compte Organisation",
    subtitle: "Publiez vos offres tech et trouvez les meilleurs profils.",
    benefitsTitle: "Pourquoi recruter sur DevOnDeck ?",
    benefits: [
      "Publiez vos offres d'emploi et précisez les stacks recherchées.",
      "Consultez des profils de développeurs qualifiés et vérifiés.",
      "Recevez et gérez les candidatures depuis un tableau de bord dédié.",
      "Mettez en avant votre culture technique et vos projets.",
    ],
    switchPrompt: "Vous êtes développeur à la recherche d'opportunités ?",
    switchLabel: "Passer à l'inscription Développeur",
    otherType: "DEVELOPPEUR",
  },
  DEVELOPPEUR: {
    badge: "Espace Développeur",
    title: "Créer un compte Développeur",
    subtitle: "Valorisez vos compétences et postulez aux meilleures offres tech.",
    benefitsTitle: "Pourquoi rejoindre DevOnDeck ?",
    benefits: [
      "Mettez en valeur vos compétences, frameworks et projets GitHub.",
      "Importez votre CV et indiquez votre disponibilité en un clic.",
      "Découvrez des offres tech adaptées à votre niveau d'expérience.",
      "Postulez directement auprès d'organisations qui recrutent.",
    ],
    switchPrompt: "Vous recrutez pour une entreprise ou une organisation ?",
    switchLabel: "Passer à l'inscription Organisation",
    otherType: "ORGANISATION",
  },
};

function Register() {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();

  const initialParam = (searchParams.get("type") || searchParams.get("role") || "").toUpperCase();
  const initialType =
    initialParam === "ORGANISATION" || initialParam === "ORGANIZATION"
      ? "ORGANISATION"
      : "DEVELOPPEUR";

  const [accountType, setAccountType] = useState(initialType);
  const [loading, setLoading] = useState(false);
  const [success, setSuccess] = useState("");

  const meta = PROFILE_META[accountType];

  function handleSwitchType(nextType) {
    if (loading || nextType === accountType) {
      return;
    }
    setAccountType(nextType);
    setSuccess("");
  }

  async function handleOrganizationSubmit(formData) {
    setLoading(true);
    setSuccess("");
    try {
      const response = await registerOrganization(formData);
      setSuccess(response.message || "Compte organisation créé ! Redirection vers la connexion...");
      setTimeout(() => {
        navigate("/login");
      }, 1500);
    } finally {
      setLoading(false);
    }
  }

  async function handleDeveloperSubmit(formData) {
    setLoading(true);
    setSuccess("");
    try {
      const response = await registerDeveloper(formData);
      setSuccess(response.message || "Compte développeur créé ! Redirection vers la connexion...");
      setTimeout(() => {
        navigate("/login");
      }, 1500);
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className={styles.container}>
      <div className={styles.pageWrapper}>
        <div className={styles.switcherBar} role="tablist" aria-label="Type de profil">
          <button
            type="button"
            role="tab"
            aria-selected={accountType === "DEVELOPPEUR"}
            className={`${styles.switcherTab} ${
              accountType === "DEVELOPPEUR" ? styles.switcherTabActive : ""
            }`}
            onClick={() => handleSwitchType("DEVELOPPEUR")}
            disabled={loading}
          >
            <span className={styles.switcherTitle}>Développeur</span>
            <span className={styles.switcherSub}>Un emploi / Opportunités tech</span>
          </button>

          <button
            type="button"
            role="tab"
            aria-selected={accountType === "ORGANISATION"}
            className={`${styles.switcherTab} ${
              accountType === "ORGANISATION" ? styles.switcherTabActive : ""
            }`}
            onClick={() => handleSwitchType("ORGANISATION")}
            disabled={loading}
          >
            <span className={styles.switcherTitle}>Organisation</span>
            <span className={styles.switcherSub}>À publier des annonces / Recruter</span>
          </button>
        </div>

        <div className={styles.layout}>
          <aside className={styles.sidebar}>
            <div className={styles.brandBlock}>
              <h1 className={styles.logo}>DevOnDeck</h1>
              <p className={styles.slogan}>Le recrutement tech, pensé autrement.</p>
            </div>

            <div className={styles.benefitsBox}>
              <span className={styles.profileBadge}>{meta.badge}</span>
              <h2 className={styles.benefitsHeading}>{meta.benefitsTitle}</h2>
              <ul className={styles.benefitsList}>
                {meta.benefits.map((item) => (
                  <li key={item}>{item}</li>
                ))}
              </ul>
            </div>

            <div className={styles.switchProfileBox}>
              <p>{meta.switchPrompt}</p>
              <button
                type="button"
                className={styles.switchLinkButton}
                onClick={() => handleSwitchType(meta.otherType)}
                disabled={loading}
              >
                {meta.switchLabel}
              </button>
            </div>

            <p className={styles.footer}>
              Vous avez déjà un compte ? <Link to="/login">Se connecter</Link>
            </p>
          </aside>

          <main className={styles.card}>
            <h2 className={styles.title}>{meta.title}</h2>
            <p className={styles.subtitle}>{meta.subtitle}</p>

            {success ? (
              <div className={styles.success}>{success}</div>
            ) : accountType === "ORGANISATION" ? (
              <OrganizationRegisterForm
                key="org-form"
                onSubmit={handleOrganizationSubmit}
                loading={loading}
              />
            ) : (
              <DeveloperRegisterForm
                key="dev-form"
                onSubmit={handleDeveloperSubmit}
                loading={loading}
              />
            )}
          </main>
        </div>
      </div>
    </div>
  );
}

export default Register;
