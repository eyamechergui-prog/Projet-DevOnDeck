import { useState } from "react";
import styles from "../../pages/Register.module.css";
import {
  COMPANY_SIZES,
  COUNTRIES,
  SECTORS,
  TUNISIA_GOVERNORATES,
  isValidEmail,
  isValidImageFile,
  isValidOptionalUrl,
} from "./registerOptions";

const INITIAL_FORM = {
  email: "",
  contactFullName: "",
  contactRole: "",
  password: "",
  confirmPassword: "",
  organizationName: "",
  website: "",
  phone: "",
  address: "",
  country: "Tunisie",
  city: "",
  description: "",
  uniqueIdentifier: "",
  sector: "",
  companySize: "",
  acceptTerms: false,
};

function OrganizationRegisterForm({ onSubmit, loading }) {
  const [form, setForm] = useState(INITIAL_FORM);
  const [logo, setLogo] = useState(null);
  const [showPassword, setShowPassword] = useState(false);
  const [fieldErrors, setFieldErrors] = useState({});
  const [formError, setFormError] = useState("");

  function handleChange(e) {
    const { name, value, type, checked } = e.target;
    const nextValue = type === "checkbox" ? checked : value;

    setForm((prev) => ({
      ...prev,
      [name]: nextValue,
      ...(name === "country" ? { city: "" } : {}),
    }));

    setFieldErrors((prev) => ({ ...prev, [name]: "" }));
    setFormError("");
  }

  function handleLogoChange(e) {
    const file = e.target.files?.[0] || null;
    if (file && !isValidImageFile(file)) {
      setLogo(null);
      setFieldErrors((prev) => ({
        ...prev,
        logo: "Image PNG, JPG ou WEBP uniquement (max 5 Mo).",
      }));
      return;
    }
    setLogo(file);
    setFieldErrors((prev) => ({ ...prev, logo: "" }));
    setFormError("");
  }

  function validate() {
    const errors = {};

    if (!form.email.trim()) {
      errors.email = "L'email professionnel est obligatoire.";
    } else if (!isValidEmail(form.email)) {
      errors.email = "Adresse email invalide.";
    }

    if (!form.contactFullName.trim()) {
      errors.contactFullName = "Le nom et prénom du responsable sont obligatoires.";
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

    if (!form.organizationName.trim()) {
      errors.organizationName = "Le nom de l'organisation est obligatoire.";
    }

    if (!isValidOptionalUrl(form.website)) {
      errors.website = "URL invalide (ex: https://entreprise.tn).";
    }

    if (!form.phone.trim()) {
      errors.phone = "Le téléphone est obligatoire.";
    }

    if (!form.address.trim()) {
      errors.address = "L'adresse est obligatoire.";
    }

    if (!form.country.trim()) {
      errors.country = "Le pays est obligatoire.";
    }

    if (!form.city.trim()) {
      errors.city = "La ville ou le gouvernorat est obligatoire.";
    }

    if (!form.description.trim()) {
      errors.description = "La description de l'organisation est obligatoire.";
    }

    if (!form.uniqueIdentifier.trim()) {
      errors.uniqueIdentifier = "L'identifiant unique (RC / RNE / MF) est obligatoire.";
    }

    if (!form.sector.trim()) {
      errors.sector = "Le secteur d'activité est obligatoire.";
    }

    if (!form.acceptTerms) {
      errors.acceptTerms = "Vous devez accepter les conditions d'utilisation.";
    }

    if (logo && !isValidImageFile(logo)) {
      errors.logo = "Image PNG, JPG ou WEBP uniquement (max 5 Mo).";
    }

    setFieldErrors(errors);
    return Object.keys(errors).length === 0;
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setFormError("");

    if (!validate()) {
      setFormError("Veuillez corriger les champs signalés avant de valider.");
      return;
    }

    const formData = new FormData();
    formData.append("role", "ORGANISATION");
    formData.append("email", form.email.trim());
    formData.append("contactFullName", form.contactFullName.trim());
    formData.append("contactRole", form.contactRole.trim());
    formData.append("password", form.password);
    formData.append("confirmPassword", form.confirmPassword);
    formData.append("organizationName", form.organizationName.trim());
    formData.append("website", form.website.trim());
    formData.append("phone", form.phone.trim());
    formData.append("address", form.address.trim());
    formData.append("country", form.country);
    formData.append("city", form.city.trim());
    formData.append("description", form.description.trim());
    formData.append("uniqueIdentifier", form.uniqueIdentifier.trim());
    formData.append("sector", form.sector);
    formData.append("companySize", form.companySize);
    formData.append("acceptTerms", String(form.acceptTerms));

    if (logo) {
      formData.append("logo", logo);
    }

    try {
      await onSubmit(formData);
    } catch (err) {
      setFormError(err.message || "Impossible de créer le compte organisation.");
    }
  }

  return (
    <form onSubmit={handleSubmit} className={styles.form} noValidate>
      <div className={styles.sectionBlock}>
        <h3 className={styles.sectionHeading}>Compte & Responsable recruteur</h3>

        <div className={styles.formGroup}>
          <label htmlFor="org-email">
            Email professionnel <span className={styles.required}>*</span>
          </label>
          <input
            id="org-email"
            type="email"
            name="email"
            value={form.email}
            onChange={handleChange}
            placeholder="rh@entreprise.com"
            disabled={loading}
          />
          {fieldErrors.email && <span className={styles.fieldError}>{fieldErrors.email}</span>}
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="org-contactFullName">
              Nom & Prénom du responsable <span className={styles.required}>*</span>
            </label>
            <input
              id="org-contactFullName"
              type="text"
              name="contactFullName"
              value={form.contactFullName}
              onChange={handleChange}
              placeholder="Amira Ben Salah"
              disabled={loading}
            />
            {fieldErrors.contactFullName && (
              <span className={styles.fieldError}>{fieldErrors.contactFullName}</span>
            )}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="org-contactRole">Fonction / Poste du contact</label>
            <input
              id="org-contactRole"
              type="text"
              name="contactRole"
              value={form.contactRole}
              onChange={handleChange}
              placeholder="Talent Acquisition Manager"
              disabled={loading}
            />
          </div>
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="org-password">
              Mot de passe <span className={styles.required}>*</span>
            </label>
            <input
              id="org-password"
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
            <label htmlFor="org-confirmPassword">
              Confirmer le mot de passe <span className={styles.required}>*</span>
            </label>
            <input
              id="org-confirmPassword"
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
      </div>

      <div className={styles.sectionBlock}>
        <h3 className={styles.sectionHeading}>Informations sur l&apos;organisation</h3>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="org-organizationName">
              Nom de l&apos;organisation <span className={styles.required}>*</span>
            </label>
            <input
              id="org-organizationName"
              type="text"
              name="organizationName"
              value={form.organizationName}
              onChange={handleChange}
              placeholder="DevOnDeck Tech SARL"
              disabled={loading}
            />
            {fieldErrors.organizationName && (
              <span className={styles.fieldError}>{fieldErrors.organizationName}</span>
            )}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="org-uniqueIdentifier">
              Identifiant Unique (RC / RNE / MF) <span className={styles.required}>*</span>
            </label>
            <input
              id="org-uniqueIdentifier"
              type="text"
              name="uniqueIdentifier"
              value={form.uniqueIdentifier}
              onChange={handleChange}
              placeholder="1234567/A/M/000"
              disabled={loading}
            />
            {fieldErrors.uniqueIdentifier && (
              <span className={styles.fieldError}>{fieldErrors.uniqueIdentifier}</span>
            )}
          </div>
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="org-sector">
              Secteur d&apos;activité <span className={styles.required}>*</span>
            </label>
            <select
              id="org-sector"
              name="sector"
              value={form.sector}
              onChange={handleChange}
              disabled={loading}
            >
              <option value="">Sélectionnez un secteur</option>
              {SECTORS.map((sector) => (
                <option key={sector} value={sector}>
                  {sector}
                </option>
              ))}
            </select>
            {fieldErrors.sector && <span className={styles.fieldError}>{fieldErrors.sector}</span>}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="org-companySize">Taille de l&apos;organisation</label>
            <select
              id="org-companySize"
              name="companySize"
              value={form.companySize}
              onChange={handleChange}
              disabled={loading}
            >
              <option value="">Sélectionnez une taille</option>
              {COMPANY_SIZES.map((size) => (
                <option key={size} value={size}>
                  {size}
                </option>
              ))}
            </select>
          </div>
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="org-phone">
              Téléphone <span className={styles.required}>*</span>
            </label>
            <input
              id="org-phone"
              type="tel"
              name="phone"
              value={form.phone}
              onChange={handleChange}
              placeholder="+216 71 000 000"
              disabled={loading}
            />
            {fieldErrors.phone && <span className={styles.fieldError}>{fieldErrors.phone}</span>}
          </div>

          <div className={styles.formGroup}>
            <label htmlFor="org-website">Site Web</label>
            <input
              id="org-website"
              type="url"
              name="website"
              value={form.website}
              onChange={handleChange}
              placeholder="https://www.entreprise.com"
              disabled={loading}
            />
            {fieldErrors.website && <span className={styles.fieldError}>{fieldErrors.website}</span>}
          </div>
        </div>

        <div className={styles.row}>
          <div className={styles.formGroup}>
            <label htmlFor="org-country">
              Pays <span className={styles.required}>*</span>
            </label>
            <select
              id="org-country"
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
            <label htmlFor="org-city">
              Ville / Gouvernorat <span className={styles.required}>*</span>
            </label>
            {form.country === "Tunisie" ? (
              <select
                id="org-city"
                name="city"
                value={form.city}
                onChange={handleChange}
                disabled={loading}
              >
                <option value="">Sélectionnez un gouvernorat</option>
                {TUNISIA_GOVERNORATES.map((gov) => (
                  <option key={gov} value={gov}>
                    {gov}
                  </option>
                ))}
              </select>
            ) : (
              <input
                id="org-city"
                type="text"
                name="city"
                value={form.city}
                onChange={handleChange}
                placeholder="Votre ville"
                disabled={loading}
              />
            )}
            {fieldErrors.city && <span className={styles.fieldError}>{fieldErrors.city}</span>}
          </div>
        </div>

        <div className={styles.formGroup}>
          <label htmlFor="org-address">
            Emplacement (Adresse) <span className={styles.required}>*</span>
          </label>
          <input
            id="org-address"
            type="text"
            name="address"
            value={form.address}
            onChange={handleChange}
            placeholder="Rue du Lac, Les Berges du Lac 2"
            disabled={loading}
          />
          {fieldErrors.address && <span className={styles.fieldError}>{fieldErrors.address}</span>}
        </div>

        <div className={styles.formGroup}>
          <label htmlFor="org-logo">Logo de l&apos;organisation (PNG, JPG, WEBP)</label>
          <input
            id="org-logo"
            type="file"
            accept="image/png,image/jpeg,image/webp"
            onChange={handleLogoChange}
            disabled={loading}
          />
          {logo && <span className={styles.fileHint}>Fichier sélectionné : {logo.name}</span>}
          {fieldErrors.logo && <span className={styles.fieldError}>{fieldErrors.logo}</span>}
        </div>

        <div className={styles.formGroup}>
          <label htmlFor="org-description">
            Description de l&apos;organisation <span className={styles.required}>*</span>
          </label>
          <textarea
            id="org-description"
            name="description"
            rows={4}
            value={form.description}
            onChange={handleChange}
            placeholder="Présentez votre entreprise, votre culture d'ingénierie et vos projets..."
            disabled={loading}
          />
          {fieldErrors.description && (
            <span className={styles.fieldError}>{fieldErrors.description}</span>
          )}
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
        {loading ? "Création du compte organisation..." : "Créer le compte organisation"}
      </button>
    </form>
  );
}

export default OrganizationRegisterForm;
