import { useState, useEffect } from "react";
import { Link } from "react-router-dom";
import { getMessagesEnvoyes, getMessageError } from "../services/messageService";
import styles from "./Messages.module.css";

function formaterDate(valeur) {
  const date = new Date(valeur);
  if (Number.isNaN(date.getTime())) return "";
  return date.toLocaleString("fr-FR", { dateStyle: "long", timeStyle: "short" });
}

// US-17 : l'organisation retrouve les messages qu'elle a envoyés aux candidats.
function MessagesEnvoyes() {
  const [messages, setMessages] = useState([]);
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");

  useEffect(() => {
    getMessagesEnvoyes()
      .then((response) => setMessages(response.data))
      .catch((error) => setErreur(getMessageError(error)))
      .finally(() => setChargement(false));
  }, []);

  return (
    <div className={styles.container}>
      <Link to="/organization" className={styles.retour}>
        ← Retour à l&apos;espace organisation
      </Link>

      <h2>Messages envoyés</h2>
      <p className={styles.sousTitre}>
        {chargement ? "Chargement..." : `${messages.length} message(s) envoyé(s)`}
        {" · "}
        <Link to="/organization/developpeurs">Contacter un développeur</Link>
      </p>

      {erreur && <p className={styles.erreur} role="alert">{erreur}</p>}

      {!chargement && messages.length === 0 && !erreur && (
        <p className={styles.vide}>
          Vous n&apos;avez envoyé aucun message. Ouvrez la liste des développeurs
          pour contacter un candidat.
        </p>
      )}

      {messages.map((message) => (
        <article key={message.id} className={styles.carte}>
          <div className={styles.entete}>
            <h3 className={styles.correspondant}>À : {message.recipientName}</h3>
            <span className={styles.date}>{formaterDate(message.sentAt)}</span>
          </div>

          <p className={styles.contenu}>{message.content}</p>

          <div className={styles.pied}>
            <span className={`${styles.badge} ${message.read ? "" : styles.badgeLu}`}>
              {message.read ? "Lu par le développeur" : "Non lu"}
            </span>
          </div>
        </article>
      ))}
    </div>
  );
}

export default MessagesEnvoyes;
