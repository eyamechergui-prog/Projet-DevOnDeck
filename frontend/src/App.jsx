import { BrowserRouter, Navigate, Route, Routes } from "react-router-dom";
import "./App.css";
import FrameworksSkills from "./components/FrameworksSkills";
import ProtectedRoute from "./components/ProtectedRoute";
import MesOffres from "./pages/MesOffres";
import AjouterOffre from "./pages/AjouterOffre";
import Home from "./pages/Home";
import Login from "./pages/Login";
import Register from "./pages/Register";
import Developer from "./pages/Developer";
// US-12 : offres vues par le développeur
import OffresDeveloppeur from "./pages/OffresDeveloppeur";
import Organization from "./pages/Organization";
import OrganizationProfilePage from "./pages/OrganizationProfilePage";
// US-17 : messagerie organisation -> développeur
import MessagesDeveloppeur from "./pages/MessagesDeveloppeur";
import MessagesEnvoyes from "./pages/MessagesEnvoyes";
// Candidatures reçues par l'organisation
import CandidaturesRecues from "./pages/CandidaturesRecues";
import DeveloperDirectoryPage from "./pages/DeveloperDirectoryPage";
import DeveloperSearchPage from "./pages/DeveloperSearchPage";
import DeveloperProfilePage from "./profile/DeveloperProfilePage";
import { useAuth } from "./context/AuthContext";
import AppLayout from "./components/layout/AppLayout";

function AppRoutes() {
  const { user } = useAuth();

  return (
    <Routes>
      {/* Page d'accueil publique : elle a son propre en-tête et pied de page */}
      <Route path="/" element={<Home />} />

      <Route element={<AppLayout />}>
        <Route
          path="/login"
          element={
            user ? (
              <Navigate
                to={
                  user.role === "DEVELOPPEUR"
                    ? "/developer"
                    : "/organization"
                }
                replace
              />
            ) : (
              <Login />
            )
          }
        />

        <Route path="/register" element={<Register />} />

        <Route element={<ProtectedRoute allowedRole="DEVELOPPEUR" />}>
          <Route path="/developer" element={<Developer />} />
          <Route path="/developer/offres" element={<OffresDeveloppeur />} />
          <Route path="/developer/messages" element={<MessagesDeveloppeur />} />
          <Route path="/profile" element={<DeveloperProfilePage />} />
          <Route path="/profile/frameworks" element={<FrameworksSkills />} />
        </Route>

        <Route element={<ProtectedRoute allowedRole="ORGANISATION" />}>
          <Route path="/organization" element={<Organization />} />
          <Route path="/organization/profil" element={<OrganizationProfilePage />} />
          <Route path="/organization/offres" element={<MesOffres />} />
          <Route path="/organization/offres/ajouter" element={<AjouterOffre />} />
          <Route path="/organization/candidatures" element={<CandidaturesRecues />} />
          <Route path="/organization/messages" element={<MessagesEnvoyes />} />
          <Route path="/organization/developpeurs" element={<DeveloperDirectoryPage />} />
          <Route path="/organization/recherche" element={<DeveloperSearchPage />} />
        </Route>

        <Route path="*" element={<Navigate to="/login" replace />} />
      </Route>
    </Routes>
  );
}

function App() {
  return (
    <BrowserRouter>
      <AppRoutes />
    </BrowserRouter>
  );
}

export default App;
