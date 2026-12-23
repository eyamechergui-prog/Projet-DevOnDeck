import { useEffect, useMemo, useRef, useState } from "react";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { useAuth } from "../context/AuthContext";
import {
  COMPANY_SIZES,
  COUNTRIES,
  SECTORS,
  TUNISIA_GOVERNORATES,
  isValidImageFile,
  isValidOptionalUrl,
} from "../components/register/registerOptions";
import {
  changeOrganizationPassword,
  getAssetUrl,
  getOrganizationProfile,
  updateOrganizationProfile,
} from "../services/organizationProfileService";
import styles from "./OrganizationProfilePage.module.css";

const EMPTY_FORM = {
  contactFullName: "",
  contactRole: "",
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
};

function profileToForm(profile) {
  return {
    contactFullName: profile?.contactFullName ?? "",
    contactRole: profile?.contactRole ?? "",
    organizationName: profile?.organizationName ?? "",
    website: profile?.website ?? "",
    phone: profile?.phone ?? "",
    address: profile?.address ?? "",
    country: profile?.country || "Tunisie",
    city: profile?.city ?? "",
    description: profile?.description ?? "",
    uniqueIdentifier: profile?.uniqueIdentifier ?? "",
    sector: profile?.sector ?? "",
    companySize: profile?.companySize ?? "",
  };
}

function OrganizationProfilePage() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const fileInputRef = useRef(null);

  const activeTab =
    searchParams.get("tab") === "settings" ? "settings" : "profile";

  function selectTab(tab) {
    setSearchParams(tab === "settings" ? { tab: "settings" } : {}, {
      replace: true,
    });
    setError("");
    setSuccess("");
  }
  const [profile, setProfile] = useState(null);
  const [form, setForm] = useState(EMPTY_FORM);
  const [isLoading, setIsLoading] = useState(true);
  const [isSaving, setIsSaving] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");
  const [fieldErrors, setFieldErrors] = useState({});
  const [photoFile, setPhotoFile] = useState(null);
  const [photoPreview, setPhotoPreview] = useState("");

  const [passwordForm, setPasswordForm] = useState({
    currentPassword: "",
    newPassword: "",
    confirmPassword: "",
  });
  const [passwordSaving, setPasswordSaving] = useState(false);
  const [passwordError, setPasswordError] = useState("");
  const [passwordSuccess, setPasswordSuccess] = useState("");

  useEffect(() => {
    let cancelled = false;

    getOrganizationProfile()
      .then((data) => {
        if (cancelled) return;
        setProfile(data);
        setForm(profileToForm(data));
      })
      .catch((err) => {
        if (!cancelled) {
          setError(err.message || "Impossible de charger le profil.");
        }
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, []);

  useEffect(() => {
    return () => {
      if (photoPreview) {
        URL.revokeObjectURL(photoPreview);
      }
    };
  }, [photoPreview]);

  const photoUrl = photoPreview || getAssetUrl(profile?.logoUrl);

  const initials = useMemo(() => {
    const name = form.organizationName || form.contactFullName || user?.email || "O";
    return name
      .split(/\s+/)
      .filter(Boolean)
      .slice(0, 2)
      .map((part) => part[0].toUpperCase())
      .join("");
  }, [form.organizationName, form.contactFullName, user?.email]);

  function handleChange(event) {
    const { name, value } = event.target;
    setForm((prev) => ({
      ...prev,
      [name]: value,
      ...(name === "country" ? { city: "" } : {}),
    }));
    setFieldErrors((prev) => ({ ...prev, [name]: "" }));
    setError("");
    setSuccess("");
  }

  function handlePhotoChange(event) {
    const file = event.target.files?.[0] || null;
    if (!file) {
      return;
    }
    if (!isValidImageFile(file)) {
      setFieldErrors((prev) => ({
        ...prev,
        logo: "Image PNG, JPG ou WEBP uniquement (max 5 Mo).",
      }));
      return;
    }

    setPhotoFile(file);
    const previewUrl = URL.createObjectURL(file);
    setPhotoPreview((previous) => {
      if (previous) {
        URL.revokeObjectURL(previous);
      }
      return previewUrl;
    });
    setFieldErrors((prev) => ({ ...prev, logo: "" }));
    setError("");
    setSuccess("");
  }

  function validateForm() {
    const errors = {};
    if (!form.contactFullName.trim()) {
      errors.contactFullName = "Le nom et prénom du responsable sont obligatoires.";
    }
    if (!form.organizationName.trim()) {
      errors.organizationName = "Le nom de l'organisation est obligatoire.";
    }
    if (!form.phone.trim()) {
      errors.phone = "Le numéro de téléphone est obligatoire.";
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
    if (!isValidOptionalUrl(form.website)) {
      errors.website = "URL invalide (ex: https://entreprise.tn).";
    }
    if (photoFile && !isValidImageFile(photoFile)) {
      errors.logo = "Image PNG, JPG ou WEBP uniquement (max 5 Mo).";
    }
    setFieldErrors(errors);
    return Object.keys(errors).length === 0;
  }

  async function handleSubmit(event) {
    event.preventDefault();
    setError("");
    setSuccess("");

    if (!validateForm()) {
      setError("Veuillez corriger les champs signalés avant d'enregistrer.");
      return;
    }

    const formData = new FormData();
    Object.entries(form).forEach(([key, value]) => {
      formData.append(key, value.trim ? value.trim() : value);
    });
    if (photoFile) {
      formData.append("logo", photoFile);
    }

    setIsSaving(true);
    try {
      const updated = await updateOrganizationProfile(formData);
      setProfile(updated);
      setForm(profileToForm(updated));
      setPhotoFile(null);
      setPhotoPreview((previous) => {
        if (previous) {
          URL.revokeObjectURL(previous);
        }
        return "";
      });
      setSuccess("Profil mis à jour avec succès.");
    } catch (err) {
      setError(err.message || "Impossible de mettre à jour le profil.");
    } finally {
      setIsSaving(false);
    }
  }

  function handleReset() {
    setForm(profileToForm(profile));
    setFieldErrors({});
    setError("");
    setSuccess("");
    setPhotoFile(null);
    setPhotoPreview((previous) => {
      if (previous) {
        URL.revokeObjectURL(previous);
      }
      return "";
    });
  }

  function handlePasswordChange(event) {
    const { name, value } = event.target;
    setPasswordForm((prev) => ({ ...prev, [name]: value }));
    setPasswordError("");
    setPasswordSuccess("");
  }

  async function handlePasswordSubmit(event) {
    event.preventDefault();
    setPasswordError("");
    setPasswordSuccess("");

    if (!passwordForm.currentPassword) {
      setPasswordError("Le mot de passe actuel est obligatoire.");
      return;
    }
    if (passwordForm.newPassword.length < 8) {
      setPasswordError("Le nouveau mot de passe doit contenir au moins 8 caractères.");
      return;
    }
    if (passwordForm.newPassword !== passwordForm.confirmPassword) {
      setPasswordError("Les nouveaux mots de passe ne correspondent pas.");
      return;
    }

    setPasswordSaving(true);
    try {
      const response = await changeOrganizationPassword(passwordForm);
      setPasswordSuccess(response.message || "Mot de passe mis à jour avec succès.");
      setPasswordForm({
        currentPassword: "",
        newPassword: "",
        confirmPassword: "",
      });
    } catch (err) {
      setPasswordError(err.message || "Impossible de modifier le mot de passe.");
    } finally {
      setPasswordSaving(false);
    }
  }

  function handleLogout() {
    logout();
    navigate("/login", { replace: true });
  }

  return (
    <div className={styles.page}>
      <aside className={styles.sidebar}>
        <div className={styles.profileCard}>
          <div className={styles.avatarWrapper}>
            {photoUrl ? (
              <img
                src={photoUrl}
                alt="Photo de profil de l'organisation"
                className={styles.avatarImage}
              />
            ) : (
              <span className={styles.avatarFallback}>{initials}</span>
            )}
          </div>

          <button
            type="button"
            className={styles.photoButton}
            onClick={() => fileInputRef.current?.click()}
            disabled={isSaving}
          >
            Changer la photo
          </button>
          <input
            ref={fileInputRef}
            id="organization-photo"
            type="file"
            accept="image/png,image/jpeg,image/webp"
            className={styles.hiddenInput}
            onChange={handlePhotoChange}
            disabled={isSaving}
          />
          <p className={styles.photoHint}>PNG, JPG ou WEBP — max 5 Mo</p>
          {fieldErrors.logo && (
            <p className={styles.inlineError}>{fieldErrors.logo}</p>
          )}

          <h1 className={styles.organizationName}>
            {form.organizationName || "Mon organisation"}
          </h1>
          <p className={styles.contactName}>
            {form.contactFullName || "Responsable recruteur"}
          </p>
          <p className={styles.email}>{profile?.email || user?.email}</p>
          <span className={styles.badge}>Espace Organisation</span>
        </div>

        <nav className={styles.sideNav} aria-label="Navigation du profil">
          <button
            type="button"
            className={`${styles.navItem} ${
              activeTab === "profile" ? styles.navItemActive : ""
            }`}
            onClick={() => selectTab("profile")}
          >
            Mon profil
          </button>
          <button
            type="button"
            className={`${styles.navItem} ${
              activeTab === "settings" ? styles.navItemActive : ""
            }`}
            onClick={() => selectTab("settings")}
          >
            Paramètres
          </button>
          <Link to="/organization" className={styles.navLink}>
            Espace organisation
          </Link>
          <Link to="/organization/offres" className={styles.navLink}>
            Mes offres
          </Link>
          <Link to="/organization/messages" className={styles.navLink}>
            Messages
          </Link>
          <button
            type="button"
            className={`${styles.navItem} ${styles.logoutItem}`}
            onClick={handleLogout}
          >
            Se déconnecter
          </button>
        </nav>
      </aside>

      <main className={styles.main}>
        <header className={styles.header}>
          <p className={styles.eyebrow}>DevOnDeck</p>
          <h2 className={styles.title}>
            {activeTab === "profile"
              ? "Profil de l'organisation"
              : "Paramètres du compte"}
          </h2>
          <p className={styles.subtitle}>
            {activeTab === "profile"
              ? "Les informations saisies lors de l'inscription sont chargées automatiquement et peuvent être modifiées ici."
              : "Gérez la sécurité de votre compte et les accès à votre espace."}
          </p>
        </header>

        {isLoading ? (
          <p className={styles.stateMessage}>Chargement du profil...</p>
        ) : activeTab === "profile" ? (
          <form className={styles.card} onSubmit={handleSubmit} noValidate>
            {error && <p className={styles.errorMessage}>{error}</p>}
            {success && <p className={styles.successMessage}>{success}</p>}

            <section className={styles.section}>
              <h3 className={styles.sectionTitle}>Responsable recruteur</h3>
              <div className={styles.grid}>
                <div className={styles.field}>
                  <label htmlFor="org-profile-contactFullName">
                    Nom et prénom du responsable <span className={styles.required}>*</span>
                  </label>
                  <input
                    id="org-profile-contactFullName"
                    type="text"
                    name="contactFullName"
                    value={form.contactFullName}
                    onChange={handleChange}
                    disabled={isSaving}
                  />
                  {fieldErrors.contactFullName && (
                    <span className={styles.inlineError}>{fieldErrors.contactFullName}</span>
                  )}
                </div>

                <div className={styles.field}>
                  <label htmlFor="org-profile-contactRole">Fonction / Poste du contact</label>
                  <input
                    id="org-profile-contactRole"
                    type="text"
                    name="contactRole"
                    value={form.contactRole}
                    onChange={handleChange}
                    disabled={isSaving}
                  />
                </div>

                <div className={styles.field}>
                  <label htmlFor="org-profile-email">Email professionnel</label>
                  <input
                    id="org-profile-email"
                    type="email"
                    value={profile?.email || user?.email || ""}
                    readOnly
                    disabled
                  />
                  <span className={styles.fieldHint}>
                    L&apos;email de connexion ne peut pas être modifié ici.
                  </span>
                </div>
              </div>
            </section>

            <section className={styles.section}>
              <h3 className={styles.sectionTitle}>Informations sur l&apos;organisation</h3>
              <div className={styles.grid}>
                <div className={styles.field}>
                  <label htmlFor="org-profile-organizationName">
                    Nom de l&apos;organisation <span className={styles.required}>*</span>
                  </label>
                  <input
                    id="org-profile-organizationName"
                    type="text"
                    name="organizationName"
                    value={form.organizationName}
                    onChange={handleChange}
                    disabled={isSaving}
                  />
                  {fieldErrors.organizationName && (
                    <span className={styles.inlineError}>{fieldErrors.organizationName}</span>
                  )}
                </div>

                <div className={styles.field}>
                  <label htmlFor="org-profile-uniqueIdentifier">
                    Identifiant unique (RC / RNE / MF) <span className={styles.required}>*</span>
                  </label>
                  <input
                    id="org-profile-uniqueIdentifier"
                    type="text"
                    name="uniqueIdentifier"
                    value={form.uniqueIdentifier}
                    onChange={handleChange}
                    disabled={isSaving}
                  />
                  {fieldErrors.uniqueIdentifier && (
                    <span className={styles.inlineError}>{fieldErrors.uniqueIdentifier}</span>
                  )}
                </div>

                <div className={styles.field}>
                  <label htmlFor="org-profile-sector">
                    Secteur d&apos;activité <span className={styles.required}>*</span>
                  </label>
                  <select
                    id="org-profile-sector"
                    name="sector"
                    value={form.sector}
                    onChange={handleChange}
                    disabled={isSaving}
                  >
                    <option value="">Sélectionnez un secteur</option>
                    {SECTORS.map((sector) => (
                      <option key={sector} value={sector}>
                        {sector}
                      </option>
                    ))}
                  </select>
                  {fieldErrors.sector && (
                    <span className={styles.inlineError}>{fieldErrors.sector}</span>
                  )}
                </div>

                <div className={styles.field}>
                  <label htmlFor="org-profile-companySize">Taille de l&apos;organisation</label>
                  <select
                    id="org-profile-companySize"
                    name="companySize"
                    value={form.companySize}
                    onChange={handleChange}
                    disabled={isSaving}
                  >
                    <option value="">Sélectionnez une taille</option>
                    {COMPANY_SIZES.map((size) => (
                      <option key={size} value={size}>
                        {size}
                      </option>
                    ))}
                  </select>
                </div>

                <div className={styles.field}>
                  <label htmlFor="org-profile-phone">
                    Téléphone <span className={styles.required}>*</span>
                  </label>
                  <input
                    id="org-profile-phone"
                    type="tel"
                    name="phone"
                    value={form.phone}
                    onChange={handleChange}
                    disabled={isSaving}
                  />
                  {fieldErrors.phone && (
                    <span className={styles.inlineError}>{fieldErrors.phone}</span>
                  )}
                </div>

                <div className={styles.field}>
                  <label htmlFor="org-profile-website">Site web</label>
                  <input
                    id="org-profile-website"
                    type="url"
                    name="website"
                    value={form.website}
                    onChange={handleChange}
                    placeholder="https://www.entreprise.com"
                    disabled={isSaving}
                  />
                  {fieldErrors.website && (
                    <span className={styles.inlineError}>{fieldErrors.website}</span>
                  )}
                </div>

                <div className={styles.field}>
                  <label htmlFor="org-profile-country">
                    Pays <span className={styles.required}>*</span>
                  </label>
                  <select
                    id="org-profile-country"
                    name="country"
                    value={form.country}
                    onChange={handleChange}
                    disabled={isSaving}
                  >
                    {COUNTRIES.map((country) => (
                      <option key={country} value={country}>
                        {country}
                      </option>
                    ))}
                  </select>
                  {fieldErrors.country && (
                    <span className={styles.inlineError}>{fieldErrors.country}</span>
                  )}
                </div>

                <div className={styles.field}>
                  <label htmlFor="org-profile-city">
                    Ville / Gouvernorat <span className={styles.required}>*</span>
                  </label>
                  {form.country === "Tunisie" ? (
                    <select
                      id="org-profile-city"
                      name="city"
                      value={form.city}
                      onChange={handleChange}
                      disabled={isSaving}
                    >
                      <option value="">Sélectionnez un gouvernorat</option>
                      {TUNISIA_GOVERNORATES.map((governorate) => (
                        <option key={governorate} value={governorate}>
                          {governorate}
                        </option>
                      ))}
                    </select>
                  ) : (
                    <input
                      id="org-profile-city"
                      type="text"
                      name="city"
                      value={form.city}
                      onChange={handleChange}
                      placeholder="Votre ville"
                      disabled={isSaving}
                    />
                  )}
                  {fieldErrors.city && (
                    <span className={styles.inlineError}>{fieldErrors.city}</span>
                  )}
                </div>
              </div>

              <div className={styles.field}>
                <label htmlFor="org-profile-address">
                  Emplacement (adresse) <span className={styles.required}>*</span>
                </label>
                <input
                  id="org-profile-address"
                  type="text"
                  name="address"
                  value={form.address}
                  onChange={handleChange}
                  disabled={isSaving}
                />
                {fieldErrors.address && (
                  <span className={styles.inlineError}>{fieldErrors.address}</span>
                )}
              </div>

              <div className={styles.field}>
                <label htmlFor="org-profile-description">
                  Description de l&apos;organisation <span className={styles.required}>*</span>
                </label>
                <textarea
                  id="org-profile-description"
                  name="description"
                  rows={5}
                  value={form.description}
                  onChange={handleChange}
                  disabled={isSaving}
                />
                {fieldErrors.description && (
                  <span className={styles.inlineError}>{fieldErrors.description}</span>
                )}
              </div>
            </section>

            <div className={styles.actions}>
              <button
                type="button"
                className={styles.secondaryButton}
                onClick={handleReset}
                disabled={isSaving}
              >
                Réinitialiser
              </button>
              <button
                type="submit"
                className={styles.primaryButton}
                disabled={isSaving}
              >
                {isSaving ? "Enregistrement..." : "Enregistrer les modifications"}
              </button>
            </div>
          </form>
        ) : (
          <div className={styles.settingsStack}>
            <section className={styles.card}>
              <h3 className={styles.sectionTitle}>Compte</h3>
              <div className={styles.accountInfo}>
                <div>
                  <span className={styles.infoLabel}>Email</span>
                  <p className={styles.infoValue}>{profile?.email || user?.email}</p>
                </div>
                <div>
                  <span className={styles.infoLabel}>Rôle</span>
                  <p className={styles.infoValue}>{profile?.contactFullName || user?.role}</p>
                </div>
                <div>
                  <span className={styles.infoLabel}>Type de compte</span>
                  <p className={styles.infoValue}>Organisation</p>
                </div>
              </div>
            </section>

            <section className={styles.card}>
              <h3 className={styles.sectionTitle}>Sécurité</h3>
              <p className={styles.sectionHint}>
                Modifiez le mot de passe de votre compte organisation.
              </p>
              {passwordError && <p className={styles.errorMessage}>{passwordError}</p>}
              {passwordSuccess && <p className={styles.successMessage}>{passwordSuccess}</p>}

              <form
                className={styles.passwordForm}
                onSubmit={handlePasswordSubmit}
                noValidate
              >
                <div className={styles.field}>
                  <label htmlFor="org-profile-currentPassword">Mot de passe actuel</label>
                  <input
                    id="org-profile-currentPassword"
                    type="password"
                    name="currentPassword"
                    value={passwordForm.currentPassword}
                    onChange={handlePasswordChange}
                    disabled={passwordSaving}
                  />
                </div>
                <div className={styles.grid}>
                  <div className={styles.field}>
                    <label htmlFor="org-profile-newPassword">Nouveau mot de passe</label>
                    <input
                      id="org-profile-newPassword"
                      type="password"
                      name="newPassword"
                      value={passwordForm.newPassword}
                      onChange={handlePasswordChange}
                      disabled={passwordSaving}
                    />
                  </div>
                  <div className={styles.field}>
                    <label htmlFor="org-profile-confirmPassword">Confirmer le mot de passe</label>
                    <input
                      id="org-profile-confirmPassword"
                      type="password"
                      name="confirmPassword"
                      value={passwordForm.confirmPassword}
                      onChange={handlePasswordChange}
                      disabled={passwordSaving}
                    />
                  </div>
                </div>
                <div className={styles.actions}>
                  <button
                    type="submit"
                    className={styles.primaryButton}
                    disabled={passwordSaving}
                  >
                    {passwordSaving ? "Mise à jour..." : "Mettre à jour le mot de passe"}
                  </button>
                </div>
              </form>
            </section>

            <section className={`${styles.card} ${styles.dangerCard}`}>
              <h3 className={styles.sectionTitle}>Session</h3>
              <p className={styles.sectionHint}>
                Déconnectez-vous de votre espace organisation sur cet appareil.
              </p>
              <div className={styles.actions}>
                <button
                  type="button"
                  className={styles.secondaryButton}
                  onClick={handleLogout}
                >
                  Se déconnecter
                </button>
              </div>
            </section>
          </div>
        )}
      </main>
    </div>
  );
}

export default OrganizationProfilePage;
