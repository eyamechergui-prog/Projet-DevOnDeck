import { useState } from "react";
import styles from "../../pages/Register.module.css";
import {
  AVAILABILITIES,
  COUNTRIES,
  EXPERIENCE_LEVELS,
  isValidEmail,
  isValidImageFile,
  isValidOptionalUrl,
  isValidResumeFile,
} from "./registerOptions";

const INITIAL_FORM = {
  email: "",
  firstName: "",
  lastName: "",
  password: "",
  confirmPassword: "",
  phone: "",
  country: "Tunisie",
  location: "",
  headline: "",
  experienceLevel: "",
  yearsOfExperience: "",
  githubUrl: "",
  linkedinUrl: "",
  portfolioUrl: "",
  availability: "",
  bio: "",
  acceptTerms: false,
};

function DeveloperRegisterForm({ onSubmit, loading }) {
  const [form, setForm] = useState(INITIAL_FORM);
  const [skills, setSkills] = useState([]);
  const [skillInput, setSkillInput] = useState("");
  const [avatar, setAvatar] = useState(null);
  const [resumeFile, setResumeFile] = useState(null);
  const [showPassword, setShowPassword] = useState(false);
  const [fieldErrors, setFieldErrors] = useState({});
  const [formError, setFormError] = useState("");

  function handleChange(e) {
    const { name, value, type, checked } = e.target;
    const nextValue = type === "checkbox" ? checked : value;

    setForm((prev) => ({
      ...prev,
      [name]: nextValue,
    }));

    setFieldErrors((prev) => ({ ...prev, [name]: "" }));
    setFormError("");
  }

  function addSkillsFromText(rawText) {
    const parts = rawText
      .split(",")
      .map((item) => item.trim())
      .filter(Boolean);

    if (parts.length === 0) {
      return;
    }

    setSkills((prev) => {
      const next = [...prev];
      const existingLower = new Set(prev.map((s) => s.toLowerCase()));
      for (const part of parts) {
        if (part.length <= 40 && next.length < 30 && !existingLower.has(part.toLowerCase())) {
          existingLower.add(part.toLowerCase());
          next.push(part);
        }
      }
      return next;
    });
    setFieldErrors((prev) => ({ ...prev, skills: "" }));
  }

  function handleSkillKeyDown(e) {
    if (e.key === "Enter" || e.key === ",") {
      e.preventDefault();
      if (skillInput.trim()) {
        addSkillsFromText(skillInput);
        setSkillInput("");
      }
    }
  }

  function handleAddSkillClick() {
    if (skillInput.trim()) {
      addSkillsFromText(skillInput);
      setSkillInput("");
    }
  }

  function handleRemoveSkill(skillToRemove) {
    setSkills((prev) => prev.filter((item) => item !== skillToRemove));
  }

  function handleAvatarChange(e) {
    const file = e.target.files?.[0] || null;
    if (file && !isValidImageFile(file)) {
      setAvatar(null);
      setFieldErrors((prev) => ({
        ...prev,
        avatar: "Image PNG, JPG ou WEBP uniquement (max 5 Mo).",
      }));
      return;
    }
    setAvatar(file);
    setFieldErrors((prev) => ({ ...prev, avatar: "" }));
    setFormError("");
  }

  function handleResumeChange(e) {
    const file = e.target.files?.[0] || null;
    if (file && !isValidResumeFile(file)) {
      setResumeFile(null);
      setFieldErrors((prev) => ({
        ...prev,
        resumeFile: "CV au format PDF, DOC ou DOCX uniquement (max 10 Mo).",
      }));
      return;
    }
    setResumeFile(file);
    setFieldErrors((prev) => ({ ...prev, resumeFile: "" }));
    setFormError("");
  }

  function computeEffectiveSkills() {
    if (!skillInput.trim()) {
      return skills;
    }
    const extra = skillInput
      .split(",")
      .map((s) => s.trim())
      .filter(Boolean);
    const merged = [...skills];
    const seen = new Set(skills.map((s) => s.toLowerCase()));
    for (const item of extra) {
      if (item.length <= 40 && merged.length < 30 && !seen.has(item.toLowerCase())) {
        seen.add(item.toLowerCase());
        merged.push(item);
      }
    }
    return merged;
  }

  function validate(effectiveSkills) {
    const errors = {};

    if (!form.email.trim()) {
      errors.email = "L'adresse email est obligatoire.";
    } else if (!isValidEmail(form.email)) {
      errors.email = "Adresse email invalide.";
    }

    if (!form.firstName.trim()) {
      errors.firstName = "Le prénom est obligatoire.";
    }

    if (!form.lastName.trim()) {
      errors.lastName = "Le nom est obligatoire.";
    }

    if (!form.password) {
      errors.password = "Le mot de passe est obligatoire.";
    } else if (form.password.length < 8) {
      errors.password = "Minimum 8 caractères requis.";
    }

    if (!form.confirmPassword) {
      errors.confirmPassword = "Veuillez confirmer le mot de passe.";
    } else if (form.password !== form.confirmPassword) {
      errors.confirmPassword = "Les mots de passe ne correspondent pas.";
    }

    if (!form.phone.trim()) {
      errors.phone = "Le numéro de téléphone est obligatoire.";
    }

    if (!form.country.trim()) {
      errors.country = "Le pays est obligatoire.";
    }

    if (!form.location.trim()) {
      errors.location = "La ville ou l'adresse est obligatoire.";
    }

    if (!form.headline.trim()) {
      errors.headline = "Le titre du profil est obligatoire.";
    }

    if (!form.experienceLevel.trim()) {
      errors.experienceLevel = "Le niveau d'expérience est obligatoire.";
    }

    if (form.yearsOfExperience !== "") {
      const years = Number(form.yearsOfExperience);
      if (Number.isNaN(years) || years < 0 || years > 70) {
        errors.yearsOfExperience = "Valeur entre 0 et 70.";
      }
    }

    if (effectiveSkills.length === 0) {
      errors.skills = "Ajoutez au moins une compétence technique.";
    }

    if (!isValidOptionalUrl(form.githubUrl)) {
      errors.githubUrl = "URL GitHub invalide (ex: https://github.com/username).";
    }

    if (!isValidOptionalUrl(form.linkedinUrl)) {
      errors.linkedinUrl = "URL LinkedIn invalide (ex: https://linkedin.com/in/username).";
    }

    if (!isValidOptionalUrl(form.portfolioUrl)) {
      errors.portfolioUrl = "URL Portfolio invalide (ex: https://mon-site.dev).";
    }

    if (avatar && !isValidImageFile(avatar)) {
      errors.avatar = "Image PNG, JPG ou WEBP uniquement (max 5 Mo).";
    }

    if (resumeFile && !isValidResumeFile(resumeFile)) {
      errors.resumeFile = "CV au format PDF, DOC ou DOCX uniquement (max 10 Mo).";
    }

    if (!form.acceptTerms) {
      errors.acceptTerms = "Vous devez accepter les conditions d'utilisation.";
    }

    setFieldErrors(errors);
    return Object.keys(errors).length === 0;
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setFormError("");

    const effectiveSkills = computeEffectiveSkills();
    if (effectiveSkills.length !== skills.length) {
      setSkills(effectiveSkills);
      setSkillInput("");
    }

    if (!validate(effectiveSkills)) {
      setFormError("Veuillez corriger les champs signalés avant de valider.");
      return;
    }

    const formData = new FormData();
    formData.append("role", "DEVELOPPEUR");
    formData.append("email", form.email.trim());
    formData.append("firstName", form.firstName.trim());
    formData.append("lastName", form.lastName.trim());
    formData.append("password", form.password);
    formData.append("confirmPassword", form.confirmPassword);
    formData.append("phone", form.phone.trim());
    formData.append("country", form.country);
    formData.append("location", form.location.trim());
    formData.append("headline", form.headline.trim());
    formData.append("experienceLevel", form.experienceLevel);
    if (form.yearsOfExperience !== "") {
      formData.append("yearsOfExperience", String(form.yearsOfExperience));
    }
    formData.append("skills", effectiveSkills.join(","));
    formData.append("githubUrl", form.githubUrl.trim());
    formData.append("linkedinUrl", form.linkedinUrl.trim());
    formData.append("portfolioUrl", form.portfolioUrl.trim());
    formData.append("availability", form.availability);
    formData.append("bio", form.bio.trim());
    formData.append("acceptTerms", String(form.acceptTerms));

    if (avatar) {
      formData.append("avatar", avatar);
    }
    if (resumeFile) {
      formData.append("resumeFile", resumeFile);
    }

    try {
      await onSubmit(formData);
    } catch (err) {
      setFormError(err.message || "Impossible de créer le compte développeur.");
    }
  }

  return (
    <form onSubmit={handleSubmit} className={styles.form} noValidate>
      <div className={styles.sectionBlock}>
        <h3 className={styles.sectionHeading}>Identité & Accès</h3>

        <div className={styles.formGroup}>
          <label htmlFor="dev-email">
            Email <span className={styles.required}>*</span>
          </label>
          <input
            id="dev-email"
            type="email"
            name="email"
            value={form.email}
            onChange={handleChange}
            placeholder="prenom.nom@email.com"
            disabled={loading}
          />
          {fieldErrors.email && <span className={styles.fieldError}>{fieldErrors.email}</span>}
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="dev-firstName">
              Prénom <span className={styles.required}>*</span>
            </label>
            <input
              id="dev-firstName"
              type="text"
              name="firstName"
              value={form.firstName}
              onChange={handleChange}
              placeholder="Oussema"
              disabled={loading}
            />
            {fieldErrors.firstName && (
              <span className={styles.fieldError}>{fieldErrors.firstName}</span>
            )}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="dev-lastName">
              Nom <span className={styles.required}>*</span>
            </label>
            <input
              id="dev-lastName"
              type="text"
              name="lastName"
              value={form.lastName}
              onChange={handleChange}
              placeholder="Rouahi"
              disabled={loading}
            />
            {fieldErrors.lastName && (
              <span className={styles.fieldError}>{fieldErrors.lastName}</span>
            )}
          </div>
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="dev-password">
              Mot de passe <span className={styles.required}>*</span>
            </label>
            <input
              id="dev-password"
              type={showPassword ? "text" : "password"}
              name="password"
              value={form.password}
              onChange={handleChange}
              placeholder="Minimum 8 caractères"
              disabled={loading}
            />
            {fieldErrors.password && <span className={styles.fieldError}>{fieldErrors.password}</span>}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="dev-confirmPassword">
              Confirmer le mot de passe <span className={styles.required}>*</span>
            </label>
            <input
              id="dev-confirmPassword"
              type={showPassword ? "text" : "password"}
              name="confirmPassword"
              value={form.confirmPassword}
              onChange={handleChange}
              placeholder="Confirmez le mot de passe"
              disabled={loading}
            />
            {fieldErrors.confirmPassword && (
              <span className={styles.fieldError}>{fieldErrors.confirmPassword}</span>
            )}
          </div>
        </div>

        <label className={styles.showPassword}>
          <input
            type="checkbox"
            checked={showPassword}
            onChange={() => setShowPassword(!showPassword)}
            disabled={loading}
          />
          Afficher les mots de passe
        </label>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="dev-phone">
              Numéro de téléphone <span className={styles.required}>*</span>
            </label>
            <input
              id="dev-phone"
              type="tel"
              name="phone"
              value={form.phone}
              onChange={handleChange}
              placeholder="+216 20 000 000"
              disabled={loading}
            />
            {fieldErrors.phone && <span className={styles.fieldError}>{fieldErrors.phone}</span>}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="dev-avatar">Photo de profil / Avatar (PNG, JPG, WEBP)</label>
            <input
              id="dev-avatar"
              type="file"
              accept="image/png,image/jpeg,image/webp"
              onChange={handleAvatarChange}
              disabled={loading}
            />
            {avatar && <span className={styles.fileHint}>Photo : {avatar.name}</span>}
            {fieldErrors.avatar && <span className={styles.fieldError}>{fieldErrors.avatar}</span>}
          </div>
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="dev-country">
              Pays <span className={styles.required}>*</span>
            </label>
            <select
              id="dev-country"
              name="country"
              value={form.country}
              onChange={handleChange}
              disabled={loading}
            >
              {COUNTRIES.map((country) => (
                <option key={country} value={country}>
                  {country}
                </option>
              ))}
            </select>
            {fieldErrors.country && <span className={styles.fieldError}>{fieldErrors.country}</span>}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="dev-location">
              Ville / Adresse <span className={styles.required}>*</span>
            </label>
            <input
              id="dev-location"
              type="text"
              name="location"
              value={form.location}
              onChange={handleChange}
              placeholder="Tunis, Ariana..."
              disabled={loading}
            />
            {fieldErrors.location && <span className={styles.fieldError}>{fieldErrors.location}</span>}
          </div>
        </div>
      </div>

      <div className={styles.sectionBlock}>
        <h3 className={styles.sectionHeading}>Profil technique & Expérience</h3>

        <div className={styles.formGroup}>
          <label htmlFor="dev-headline">
            Titre du profil / Poste recherché <span className={styles.required}>*</span>
          </label>
          <input
            id="dev-headline"
            type="text"
            name="headline"
            value={form.headline}
            onChange={handleChange}
            placeholder="Développeur Full-Stack React / Spring Boot"
            disabled={loading}
          />
          {fieldErrors.headline && <span className={styles.fieldError}>{fieldErrors.headline}</span>}
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="dev-experienceLevel">
              Niveau d&apos;expérience <span className={styles.required}>*</span>
            </label>
            <select
              id="dev-experienceLevel"
              name="experienceLevel"
              value={form.experienceLevel}
              onChange={handleChange}
              disabled={loading}
            >
              <option value="">Sélectionnez votre niveau</option>
              {EXPERIENCE_LEVELS.map((level) => (
                <option key={level} value={level}>
                  {level}
                </option>
              ))}
            </select>
            {fieldErrors.experienceLevel && (
              <span className={styles.fieldError}>{fieldErrors.experienceLevel}</span>
            )}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="dev-yearsOfExperience">Années d&apos;expérience</label>
            <input
              id="dev-yearsOfExperience"
              type="number"
              name="yearsOfExperience"
              min={0}
              max={70}
              value={form.yearsOfExperience}
              onChange={handleChange}
              placeholder="Ex: 2"
              disabled={loading}
            />
            {fieldErrors.yearsOfExperience && (
              <span className={styles.fieldError}>{fieldErrors.yearsOfExperience}</span>
            )}
          </div>
        </div>

        <div className={styles.formGroup}>
          <label htmlFor="dev-skills">
            Compétences techniques <span className={styles.required}>*</span>
          </label>
          <div className={styles.skillInputRow}>
            <input
              id="dev-skills"
              type="text"
              value={skillInput}
              onChange={(e) => {
                setSkillInput(e.target.value);
                setFieldErrors((prev) => ({ ...prev, skills: "" }));
              }}
              onKeyDown={handleSkillKeyDown}
              placeholder="Tapez une compétence puis Entrée (ou séparez par des virgules : React, Java, SQL)"
              disabled={loading}
            />
            <button
              type="button"
              className={styles.addTagButton}
              onClick={handleAddSkillClick}
              disabled={loading || !skillInput.trim()}
            >
              Ajouter
            </button>
          </div>

          {skills.length > 0 && (
            <div className={styles.tagsList}>
              {skills.map((skill) => (
                <span key={skill} className={styles.tagChip}>
                  {skill}
                  <button
                    type="button"
                    className={styles.tagRemove}
                    onClick={() => handleRemoveSkill(skill)}
                    aria-label={`Supprimer ${skill}`}
                    disabled={loading}
                  >
                    ×
                  </button>
                </span>
              ))}
            </div>
          )}
          {fieldErrors.skills && <span className={styles.fieldError}>{fieldErrors.skills}</span>}
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="dev-availability">Disponibilité</label>
            <select
              id="dev-availability"
              name="availability"
              value={form.availability}
              onChange={handleChange}
              disabled={loading}
            >
              <option value="">Sélectionnez votre disponibilité</option>
              {AVAILABILITIES.map((item) => (
                <option key={item} value={item}>
                  {item}
                </option>
              ))}
            </select>
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="dev-resumeFile">CV (PDF, DOC ou DOCX)</label>
            <input
              id="dev-resumeFile"
              type="file"
              accept=".pdf,.doc,.docx,application/pdf,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document"
              onChange={handleResumeChange}
              disabled={loading}
            />
            {resumeFile && <span className={styles.fileHint}>CV : {resumeFile.name}</span>}
            {fieldErrors.resumeFile && (
              <span className={styles.fieldError}>{fieldErrors.resumeFile}</span>
            )}
          </div>
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="dev-githubUrl">Lien GitHub</label>
            <input
              id="dev-githubUrl"
              type="url"
              name="githubUrl"
              value={form.githubUrl}
              onChange={handleChange}
              placeholder="https://github.com/pseudo"
              disabled={loading}
            />
            {fieldErrors.githubUrl && (
              <span className={styles.fieldError}>{fieldErrors.githubUrl}</span>
            )}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="dev-linkedinUrl">Lien LinkedIn</label>
            <input
              id="dev-linkedinUrl"
              type="url"
              name="linkedinUrl"
              value={form.linkedinUrl}
              onChange={handleChange}
              placeholder="https://linkedin.com/in/pseudo"
              disabled={loading}
            />
            {fieldErrors.linkedinUrl && (
              <span className={styles.fieldError}>{fieldErrors.linkedinUrl}</span>
            )}
          </div>
        </div>

        <div className={styles.formGroup}>
          <label htmlFor="dev-portfolioUrl">Lien Portfolio / Site personnel</label>
          <input
            id="dev-portfolioUrl"
            type="url"
            name="portfolioUrl"
            value={form.portfolioUrl}
            onChange={handleChange}
            placeholder="https://monportfolio.dev"
            disabled={loading}
          />
          {fieldErrors.portfolioUrl && (
            <span className={styles.fieldError}>{fieldErrors.portfolioUrl}</span>
          )}
        </div>

        <div className={styles.formGroup}>
          <label htmlFor="dev-bio">Résumé / Bio professionnelle</label>
          <textarea
            id="dev-bio"
            name="bio"
            rows={4}
            value={form.bio}
            onChange={handleChange}
            placeholder="Décrivez votre parcours, vos projets phares et ce que vous recherchez..."
            disabled={loading}
          />
        </div>
      </div>

      <div className={styles.termsGroup}>
        <label className={styles.checkboxLabel}>
          <input
            type="checkbox"
            name="acceptTerms"
            checked={form.acceptTerms}
            onChange={handleChange}
            disabled={loading}
          />
          <span>
            J&apos;accepte les conditions d&apos;utilisation et la politique de confidentialité de DevOnDeck{" "}
            <span className={styles.required}>*</span>
          </span>
        </label>
        {fieldErrors.acceptTerms && (
          <span className={styles.fieldError}>{fieldErrors.acceptTerms}</span>
        )}
      </div>

      {formError && <p className={styles.error}>{formError}</p>}

      <button type="submit" className={styles.button} disabled={loading}>
        {loading ? "Création du compte développeur..." : "Créer mon compte développeur"}
      </button>
    </form>
  );
}

export default DeveloperRegisterForm;
