
import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import App from "./App.jsx";
import "./index.css";
import { AuthProvider } from "./context/AuthContext.jsx";

// Point d'entrée React : attache l'application à la balise <div id="root"> de index.html.
createRoot(document.getElementById("root")).render(
  // StrictMode active des vérifications supplémentaires en développement.
  <StrictMode>
    {/* AuthProvider rend l'utilisateur connecté disponible dans tous les composants enfants. */}
    <AuthProvider>
      {/* App contient les routes et les pages de l'application. */}
      <App />
    </AuthProvider>
  </StrictMode>
);
