import { useEffect, useRef, useState } from "react";
import { Link, useLocation } from "react-router-dom";
import { useAuth } from "../../context/AuthContext";
import styles from "./AppLayout.module.css";

function isRouteActive(pathname, route) {
  return (
    pathname === route ||
    (["/developer", "/organization"].includes(route) &&
      pathname.startsWith(`${route}/`))
  );
}

function AppHeader() {
  const { user, logout } = useAuth();
  const { pathname } = useLocation();
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);
  const [isAccountMenuOpen, setIsAccountMenuOpen] = useState(false);
  const headerRef = useRef(null);
  const accountMenuRef = useRef(null);
  const mobileMenuButtonRef = useRef(null);
  const accountMenuButtonRef = useRef(null);

  const isDeveloper = user?.role === "DEVELOPPEUR";
  const isOrganization = user?.role === "ORGANISATION";
  const homeRoute = isDeveloper
    ? "/developer"
    : isOrganization
      ? "/organization"
      : "/login";

  const navigationLinks = isDeveloper
    ? [
        { to: "/developer", label: "Espace développeur" },
        { to: "/profile", label: "Mon profil" },
        { to: "/developer/messages", label: "Messages" },
        {
          to: "/profile/frameworks",
          label: "Mes frameworks et bibliothèques",
        },
      ]
    : isOrganization
      ? [{ to: "/organization", label: "Espace organisation" }]
      : [];

  function closeMenus() {
    setIsMobileMenuOpen(false);
    setIsAccountMenuOpen(false);
  }

  useEffect(() => {
    function handlePointerDown(event) {
      if (
        accountMenuRef.current &&
        !accountMenuRef.current.contains(event.target)
      ) {
        setIsAccountMenuOpen(false);
      }

      if (headerRef.current && !headerRef.current.contains(event.target)) {
        setIsMobileMenuOpen(false);
      }
    }

    document.addEventListener("pointerdown", handlePointerDown);
    return () => document.removeEventListener("pointerdown", handlePointerDown);
  }, []);

  useEffect(() => {
    if (!isMobileMenuOpen && !isAccountMenuOpen) {
      return undefined;
    }

    function handleKeyDown(event) {
      if (event.key !== "Escape") {
        return;
      }

      if (isAccountMenuOpen) {
        accountMenuButtonRef.current?.focus();
      } else {
        mobileMenuButtonRef.current?.focus();
      }

      closeMenus();
    }

    document.addEventListener("keydown", handleKeyDown);
    return () => document.removeEventListener("keydown", handleKeyDown);
  }, [isAccountMenuOpen, isMobileMenuOpen]);

  function renderNavigationLink({ to, label }, isAction = false) {
    const active = isRouteActive(pathname, to);
    const className = isAction
      ? `${styles.actionLink} ${
          to === "/register" ? styles.filledButton : styles.outlinedButton
        } ${active ? styles.activeAction : ""}`
      : `${styles.navLink} ${active ? styles.activeLink : ""}`;

    return (
      <Link
        key={to}
        to={to}
        className={className}
        aria-current={active ? "page" : undefined}
        onClick={closeMenus}
      >
        {label}
      </Link>
    );
  }

  return (
    <header className={styles.header} ref={headerRef}>
      <div className={styles.headerInner}>
        <Link
          to={homeRoute}
          className={styles.brand}
          aria-label="DevOnDeck, accueil"
          onClick={closeMenus}
        >
          DevOnDeck
        </Link>

        <button
          ref={mobileMenuButtonRef}
          type="button"
          className={styles.mobileMenuButton}
          aria-label={isMobileMenuOpen ? "Fermer le menu" : "Ouvrir le menu"}
          aria-expanded={isMobileMenuOpen}
          aria-controls="site-navigation"
          onClick={() => setIsMobileMenuOpen((isOpen) => !isOpen)}
        >
          <span className={styles.menuIcon} aria-hidden="true">
            <span />
            <span />
            <span />
          </span>
          <span>Menu</span>
        </button>

        <nav
          id="site-navigation"
          className={`${styles.navigation} ${
            isMobileMenuOpen ? styles.navigationOpen : ""
          }`}
          aria-label="Navigation principale"
        >
          {user
            ? navigationLinks.map((link) => renderNavigationLink(link))
            : [
                { to: "/login", label: "Connexion" },
                { to: "/register", label: "Créer un compte" },
              ].map((link) => renderNavigationLink(link, true))}
        </nav>

        {user && (
          <div className={styles.accountMenu} ref={accountMenuRef}>
            <button
              ref={accountMenuButtonRef}
              type="button"
              className={styles.accountMenuButton}
              aria-label={`Menu du compte : ${user.email}`}
              aria-expanded={isAccountMenuOpen}
              aria-controls="account-menu"
              onClick={() => setIsAccountMenuOpen((isOpen) => !isOpen)}
            >
              <span className={styles.accountEmail}>{user.email}</span>
            </button>

            <div
              id="account-menu"
              className={styles.accountDropdown}
              hidden={!isAccountMenuOpen}
            >
              <p className={styles.accountDetail}>{user.email}</p>
              <p className={styles.accountRole}>Rôle : {user.role}</p>
              {isDeveloper &&
                renderNavigationLink({ to: "/profile", label: "Mon profil" })}
              <button
                type="button"
                className={styles.logoutButton}
                onClick={() => {
                  closeMenus();
                  logout();
                }}
              >
                Se déconnecter
              </button>
            </div>
          </div>
        )}
      </div>
    </header>
  );
}

export default AppHeader;
