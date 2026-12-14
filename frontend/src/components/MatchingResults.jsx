import styles from "./MatchingResults.module.css";

export default function MatchingResults({ results }) {

  if (!results || results.length === 0) {
    return <p>Aucun développeur trouvé.</p>;
  }

  return (
    <div className={styles.container}>

      <h3>Résultats du matching</h3>

      <p>{results.length} développeur(s) trouvé(s)</p>

      {results.map((developer) => (

        <div
          key={developer.developerId}
          className={styles.card}
        >

          <div className={styles.header}>

            <div>
              <h4>
                {developer.firstName} {developer.lastName}
              </h4>

              <p>
                {developer.title || "Développeur"}
              </p>
            </div>

            <span className={styles.score}>
              {developer.score !== null
                ? `${developer.score}%`
                : "N/A"}
            </span>

          </div>

          {developer.score !== null && (
            <div className={styles.progressBar}>

              <div
                className={styles.progressFill}
                style={{
                  width: `${developer.score}%`
                }}
              />

            </div>
          )}

        </div>

      ))}

    </div>
  );
}