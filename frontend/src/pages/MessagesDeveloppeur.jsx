import { useState, useEffect } from "react";
import { Link } from "react-router-dom";
import {
  getMessagesRecus,
  marquerCommeLu,
  getMessageError,
} from "../services/messageService";
import styles from "./Messages.module.css";

function formaterDate(valeur) {
  const date = new Date(valeur);
  if (Number.isNaN(date.getTime())) return "";
  return date.toLocaleString("fr-FR", { dateStyle: "long", timeStyle: "short" });
}

// US-17 : le développeur lit les messages reçus des organisations.
function MessagesDeveloppeur() {
  const [messages, setMessages] = useState([]);
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");
  const [enCours, setEnCours] = useState(null);

  useEffect(() => {
    getMessagesRecus()
      .then((response) => setMessages(response.data))
      .catch((error) => setErreur(getMessageError(error)))
      .finally(() => setChargement(false));
  }, []);

  const handleMarquerLu = async (id) => {
    setEnCours(id);
    setErreur("");
    try {
      await marquerCommeLu(id);
      setMessages((anciens) =>
        anciens.map((m) => (m.id === id ? { ...m, read: true } : m))
      );
    } catch (error) {
      setErreur(getMessageError(error));
    } finally {
      setEnCours(null);
    }
  };

  const nonLus = messages.filter((m) => !m.read).length;

  return (
    <div className={styles.container}>
      <Link to="/developer" className={styles.retour}>
        ← Retour à l&apos;espace développeur
      </Link>

      <h2>Mes messages</h2>
      <p className={styles.sousTitre}>
        {chargement
          ? "Chargement..."
          : `${messages.length} message(s) reçu(s), ${nonLus} non lu(s)`}
      </p>

      {erreur && <p className={styles.erreur} role="alert">{erreur}</p>}

      {!chargement && messages.length === 0 && !erreur && (
        <p className={styles.vide}>
          Vous n&apos;avez reçu aucun message pour le moment.
        </p>
      )}

      {messages.map((message) => (
        <article
          key={message.id}
          className={`${styles.carte} ${!message.read ? styles.carteNonLue : ""}`}
        >
          <div className={styles.entete}>
            <h3 className={styles.correspondant}>{message.senderName}</h3>
            <span className={styles.date}>{formaterDate(message.sentAt)}</span>
          </div>

          <p className={styles.contenu}>{message.content}</p>

          <div className={styles.pied}>
            <span className={`${styles.badge} ${message.read ? styles.badgeLu : ""}`}>
              {message.read ? "Lu" : "Nouveau"}
            </span>
            {!message.read && (
              <button
                type="button"
                className={styles.boutonLu}
                disabled={enCours === message.id}
                onClick={() => handleMarquerLu(message.id)}
              >
                {enCours === message.id ? "..." : "Marquer comme lu"}
              </button>
            )}
          </div>
        </article>
      ))}
    </div>
  );
}

export default MessagesDeveloppeur;
