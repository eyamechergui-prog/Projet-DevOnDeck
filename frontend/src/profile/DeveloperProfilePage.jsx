import { Link } from "react-router-dom";
import useProfile from "./hooks/useProfile";
import PersonalInfoForm from "./components/profile/PersonalInfoForm";
import LanguageSelector from "./components/profile/LanguageSelector";
import StatusMessage from "./components/common/StatusMessage";
import FrameworksSkills from "../components/FrameworksSkills";
import "./profile.css";

function DeveloperProfilePage() {
  const { profile, isLoading, error } = useProfile();

  return (
    <main className="profile-page">
      <div className="profile-back">
        <Link to="/developer">
          ← Retour à l'espace développeur
        </Link>
      </div>

      <header className="profile-header">
        <p className="profile-eyebrow">DevOnDeck</p>
        <h1>Mon profil développeur</h1>
        <p>Mettez à jour vos informations et votre expertise.</p>
      </header>

      {error && (
        <StatusMessage
          type="error"
          message={`${error} Les compétences restent disponibles ci-dessous.`}
        />
      )}

      <div className="profile-layout">
        <div className="profile-column">
          {isLoading && (
            <p className="page-message">Chargement du profil...</p>
          )}

          {!isLoading && (
            <>
              <PersonalInfoForm initialData={profile ?? {}} />
              <LanguageSelector initialLanguages={profile?.languages ?? []} />
            </>
          )}
        </div>

        <section className="profile-skills-section">
          <h2>Frameworks et bibliothèques</h2>
          <FrameworksSkills />
        </section>
      </div>
    </main>
  );
}

export default DeveloperProfilePage;
