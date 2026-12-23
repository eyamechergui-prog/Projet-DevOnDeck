import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import {
  AVAILABILITIES,
  EXPERIENCE_LEVELS,
} from "../components/register/registerOptions";
import {
  getSkillSuggestions,
  searchDevelopers,
} from "../services/developerSearchService";
import ContactDeveloperModal from "../components/messages/ContactDeveloperModal";
import styles from "./DeveloperSearchPage.module.css";

function DeveloperSearchPage() {
  const [selectedSkills, setSelectedSkills] = useState([]);
  const [skillInput, setSkillInput] = useState("");
  const [suggestions, setSuggestions] = useState([]);
  const [query, setQuery] = useState("");
  const [experienceLevel, setExperienceLevel] = useState("");
  const [availability, setAvailability] = useState("");
  const [matchMode, setMatchMode] = useState("ALL");

  const [results, setResults] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [contactTarget, setContactTarget] = useState(null);

  useEffect(() => {
    let active = true;

    async function loadSuggestions() {
      try {
        const list = await getSkillSuggestions();
        if (!active) return;
        setSuggestions(Array.isArray(list) ? list : []);
      } catch {
        // Les suggestions sont optionnelles : on n'empêche pas la recherche si l'appel échoue
      }
    }

    loadSuggestions();

    return () => {
      active = false;
    };
  }, []);

  useEffect(() => {
    let active = true;

    async function runSearch() {
      setLoading(true);
      setError("");
      try {
        const data = await searchDevelopers({
          skills: selectedSkills,
          query,
          experienceLevel,
          availability,
          matchMode,
        });
        if (!active) return;
        setResults(Array.isArray(data) ? data : []);
      } catch (err) {
        if (!active) return;
        setError(err.message || "Erreur lors de la recherche.");
        setResults([]);
      } finally {
        if (active) setLoading(false);
      }
    }

    runSearch();

    return () => {
      active = false;
    };
  }, [selectedSkills, query, experienceLevel, availability, matchMode]);

  function addSkillsFromText(raw) {
    const parts = raw
      .split(",")
      .map((item) => item.trim())
      .filter(Boolean);

    if (parts.length === 0) return;

    setSelectedSkills((prev) => {
      const next = [...prev];
      const seen = new Set(prev.map((s) => s.toLowerCase()));
      for (const part of parts) {
        if (!seen.has(part.toLowerCase())) {
          seen.add(part.toLowerCase());
          next.push(part);
        }
      }
      return next;
    });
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

  function toggleSuggestedSkill(skill) {
    setSelectedSkills((prev) => {
      const exists = prev.some((s) => s.toLowerCase() === skill.toLowerCase());
      if (exists) {
        return prev.filter((s) => s.toLowerCase() !== skill.toLowerCase());
      }
      return [...prev, skill];
    });
  }

  function removeSkill(skillToRemove) {
    setSelectedSkills((prev) => prev.filter((s) => s !== skillToRemove));
  }

  function resetFilters() {
    setSelectedSkills([]);
    setSkillInput("");
    setQuery("");
    setExperienceLevel("");
    setAvailability("");
    setMatchMode("ALL");
  }

  return (
    <div className={styles.container}>
      <div className={styles.wrapper}>
        <div className={styles.topNav}>
          <Link to="/organization" className={styles.backLink}>
            ← Retour à l&apos;espace organisation
          </Link>
          <Link to="/organization/developpeurs" className={styles.actionLink}>
            Voir tous les développeurs disponibles →
          </Link>
        </div>

        <div className={styles.filterCard}>
          <span className={styles.usTag}>Recherche & Filtres</span>
          <h1 className={styles.title}>
            Rechercher et filtrer les profils par compétences
          </h1>
          <p className={styles.subtitle}>
            Sélectionnez une ou plusieurs compétences techniques et affinez vos
            critères pour trouver les profils adaptés.
          </p>

          <div className={styles.filtersGrid}>
            <div className={`${styles.fieldGroup} ${styles.fullWidth}`}>
              <label htmlFor="search-skills-input">
                Compétences recherchées
              </label>
              <div className={styles.skillInputRow}>
                <input
                  id="search-skills-input"
                  type="text"
                  value={skillInput}
                  onChange={(e) => setSkillInput(e.target.value)}
                  onKeyDown={handleSkillKeyDown}
                  placeholder="Ajoutez une compétence puis Entrée (ex: React, Java, Spring Boot)"
                />
                <button
                  type="button"
                  className={styles.addBtn}
                  onClick={handleAddSkillClick}
                  disabled={!skillInput.trim()}
                >
                  Ajouter
                </button>
              </div>

              {selectedSkills.length > 0 && (
                <div className={styles.selectedTags}>
                  {selectedSkills.map((skill) => (
                    <span key={skill} className={styles.selectedTag}>
                      {skill}
                      <button
                        type="button"
                        onClick={() => removeSkill(skill)}
                        aria-label={`Retirer ${skill}`}
                      >
                        ×
                      </button>
                    </span>
                  ))}
                </div>
              )}

              {suggestions.length > 0 && (
                <div className={styles.suggestionsBlock}>
                  <span className={styles.suggestionsLabel}>
                    Compétences disponibles :
                  </span>
                  <div className={styles.suggestionsList}>
                    {suggestions.map((skill) => {
                      const active = selectedSkills.some(
                        (s) => s.toLowerCase() === skill.toLowerCase()
                      );
                      return (
                        <button
                          key={skill}
                          type="button"
                          onClick={() => toggleSuggestedSkill(skill)}
                          className={`${styles.suggestionChip} ${
                            active ? styles.suggestionChipActive : ""
                          }`}
                        >
                          {active ? `✓ ${skill}` : `+ ${skill}`}
                        </button>
                      );
                    })}
                  </div>
                </div>
              )}
            </div>

            <div className={styles.fieldGroup}>
              <label htmlFor="search-query">Mot-clé (nom, titre, ville)</label>
              <input
                id="search-query"
                type="text"
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="Ex: Full-Stack, Tunis..."
              />
            </div>

            <div className={styles.fieldGroup}>
              <label htmlFor="search-match-mode">Mode de filtrage</label>
              <select
                id="search-match-mode"
                value={matchMode}
                onChange={(e) => setMatchMode(e.target.value)}
              >
                <option value="ALL">Toutes les compétences (ET)</option>
                <option value="ANY">Au moins une compétence (OU)</option>
              </select>
            </div>

            <div className={styles.fieldGroup}>
              <label htmlFor="search-experience">Niveau d&apos;expérience</label>
              <select
                id="search-experience"
                value={experienceLevel}
                onChange={(e) => setExperienceLevel(e.target.value)}
              >
                <option value="">Tous les niveaux</option>
                {EXPERIENCE_LEVELS.map((level) => (
                  <option key={level} value={level}>
                    {level}
                  </option>
                ))}
              </select>
            </div>

            <div className={styles.fieldGroup}>
              <label htmlFor="search-availability">Disponibilité</label>
              <select
                id="search-availability"
                value={availability}
                onChange={(e) => setAvailability(e.target.value)}
              >
                <option value="">Toutes les disponibilités</option>
                {AVAILABILITIES.map((item) => (
                  <option key={item} value={item}>
                    {item}
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div className={styles.filterFooter}>
            <span className={styles.resultsCount}>
              {loading
                ? "Recherche en cours..."
                : `${results.length} profil(s) trouvé(s)`}
            </span>
            <button
              type="button"
              className={styles.resetBtn}
              onClick={resetFilters}
            >
              Réinitialiser les filtres
            </button>
          </div>
        </div>

        {error && <div className={styles.errorBox}>{error}</div>}

        {loading ? (
          <div className={styles.stateCard}>
            Filtrage des profils développeurs en cours...
          </div>
        ) : results.length === 0 ? (
          <div className={styles.stateCard}>
            Aucun profil ne correspond aux compétences et filtres sélectionnés.
          </div>
        ) : (
          <div className={styles.resultsList}>
            {results.map((dev) => {
              const matchedSet = new Set(
                (dev.matchedCompetences || []).map((c) => c.toLowerCase())
              );

              return (
                <article key={dev.developerId} className={styles.resultCard}>
                  <div className={styles.cardTop}>
                    <div>
                      <h2>
                        {dev.firstName} {dev.lastName}
                      </h2>
                      <p className={styles.devTitle}>
                        {dev.title || "Développeur"}
                      </p>
                    </div>

                    <div className={styles.topBadges}>
                      {dev.matchedCompetences?.length > 0 && (
                        <span className={styles.matchBadge}>
                          {dev.matchedCompetences.length} compétence(s)
                          correspondante(s)
                        </span>
                      )}
                      {dev.availability && (
                        <span className={styles.availabilityBadge}>
                          {dev.availability}
                        </span>
                      )}
                    </div>
                  </div>

                  <div className={styles.metaRow}>
                    {(dev.location || dev.country) && (
                      <span>
                        📍{" "}
                        {[dev.location, dev.country].filter(Boolean).join(", ")}
                      </span>
                    )}
                    {dev.experienceLevel && (
                      <span>💼 {dev.experienceLevel}</span>
                    )}
                    {dev.yearsOfExperience !== null &&
                      dev.yearsOfExperience !== undefined && (
                        <span>⏱️ {dev.yearsOfExperience} an(s)</span>
                      )}
                  </div>

                  {dev.bio && <p className={styles.bio}>{dev.bio}</p>}

                  <div className={styles.competencesWrap}>
                    {(dev.competences || []).map((comp) => {
                      const isMatched = matchedSet.has(comp.toLowerCase());
                      return (
                        <span
                          key={comp}
                          className={
                            isMatched ? styles.matchedSkill : styles.normalSkill
                          }
                        >
                          {isMatched ? `✓ ${comp}` : comp}
                        </span>
                      );
                    })}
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
              );
            })}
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

export default DeveloperSearchPage;
