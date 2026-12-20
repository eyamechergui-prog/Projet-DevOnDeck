import { useEffect, useState } from "react";
import {
  envoyerMessage,
  getMessageError,
  MESSAGE_MAX_LENGTH,
} from "../../services/messageService";
import styles from "./ContactDeveloperModal.module.css";

// US-17 : fenêtre pour écrire à un développeur depuis l'annuaire ou la recherche.
// developer : { developerId, firstName, lastName, title }
function ContactDeveloperModal({ developer, onClose }) {
  const [content, setContent] = useState("");
  const [error, setError] = useState("");
  const [sending, setSending] = useState(false);
  const [sent, setSent] = useState(false);

  const fullName = `${developer.firstName} ${developer.lastName}`.trim();

  // Échap ferme la fenêtre (sauf pendant l'envoi)
  useEffect(() => {
    function handleKeyDown(event) {
      if (event.key === "Escape" && !sending) onClose();
    }
    document.addEventListener("keydown", handleKeyDown);
    return () => document.removeEventListener("keydown", handleKeyDown);
  }, [sending, onClose]);

  async function handleSubmit(e) {
    e.preventDefault();
    if (sending) return;

    const trimmed = content.trim();
    if (!trimmed) {
      setError("Le message ne peut pas être vide.");
      return;
    }
    if (trimmed.length > MESSAGE_MAX_LENGTH) {
      setError(`Le message ne doit pas dépasser ${MESSAGE_MAX_LENGTH} caractères.`);
      return;
    }

    setSending(true);
    setError("");
    try {
      await envoyerMessage(developer.developerId, trimmed);
      setSent(true);
    } catch (err) {
      setError(getMessageError(err));
    } finally {
      setSending(false);
    }
  }

  return (
    <div
      className={styles.overlay}
      onMouseDown={(e) => {
        if (e.target === e.currentTarget && !sending) onClose();
      }}
    >
      <div
        className={styles.modal}
        role="dialog"
        aria-modal="true"
        aria-labelledby="contact-title"
      >
        <span className={styles.tag}>Communication</span>
        <h2 id="contact-title" className={styles.title}>
          Contacter {fullName}
        </h2>
        {developer.title && <p className={styles.subtitle}>{developer.title}</p>}

        {sent ? (
          <>
            <div className={styles.success} role="status">
              Message envoyé à {fullName}. Il le retrouvera dans sa messagerie.
            </div>
            <div className={styles.actions}>
              <button type="button" className={styles.primary} onClick={onClose}>
                Fermer
              </button>
            </div>
          </>
        ) : (
          <form onSubmit={handleSubmit} noValidate>
            <label htmlFor="message-content">Votre message</label>
            <textarea
              id="message-content"
              value={content}
              maxLength={MESSAGE_MAX_LENGTH}
              onChange={(e) => {
                setContent(e.target.value);
                setError("");
              }}
              placeholder="Présentez votre organisation et le poste qui pourrait l'intéresser..."
              disabled={sending}
              autoFocus
            />
            <p className={styles.counter}>
              {content.length} / {MESSAGE_MAX_LENGTH}
            </p>

            {error && (
              <p className={styles.error} role="alert">
                {error}
              </p>
            )}

            <div className={styles.actions}>
              <button
                type="button"
                className={styles.secondary}
                onClick={onClose}
                disabled={sending}
              >
                Annuler
              </button>
              <button type="submit" className={styles.primary} disabled={sending}>
                {sending ? "Envoi..." : "Envoyer le message"}
              </button>
            </div>
          </form>
        )}
      </div>
    </div>
  );
}

export default ContactDeveloperModal;
