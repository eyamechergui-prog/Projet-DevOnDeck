import { useEffect, useRef, useState } from "react";
import { Link, useLocation } from "react-router-dom";
import { useAuth } from "../../context/AuthContext";
import {
  getAssetUrl,
  getOrganizationProfile,
} from "../../services/organizationProfileService";
import { getNombreNonLus } from "../../services/messageService";
import styles from "./AppLayout.module.css";

const ACCOUNT_ICONS = {
  profile: (
    <>
      <circle cx="12" cy="8" r="4" />
      <path d="M4 20c0-4 3.6-7 8-7s8 3 8 7" />
    </>
  ),
  home: (
    <>
      <path d="M3 11.5 12 4l9 7.5" />
      <path d="M5.5 10v9h13v-9" />
    </>
  ),
  briefcase: (
    <>
      <rect x="3" y="7" width="18" height="13" rx="2" />
      <path d="M9 7V5a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v2" />
      <path d="M3 12h18" />
    </>
  ),
  mail: (
    <>
      <rect x="3" y="5" width="18" height="14" rx="2" />
      <path d="m4 7 8 6 8-6" />
    </>
  ),
  inbox: (
    <>
      <path d="M4 5h16v14H4z" />
      <path d="M4 13h4.5l1.5 2.5h4L15.5 13H20" />
    </>
  ),
  users: (
    <>
      <circle cx="9" cy="8" r="3.5" />
      <path d="M2.5 20c0-3.5 2.9-6 6.5-6s6.5 2.5 6.5 6" />
      <path d="M16 5.2a3.5 3.5 0 0 1 0 6.6" />
      <path d="M17.5 14.3c2.3.5 4 2.4 4 5.7" />
    </>
  ),
  search: (
    <>
      <circle cx="11" cy="11" r="7" />
      <path d="m20 20-3.5-3.5" />
    </>
  ),
  code: (
    <>
      <path d="m8 8-4 4 4 4" />
      <path d="m16 8 4 4-4 4" />
      <path d="m13.5 5-3 14" />
    </>
  ),
  settings: (
    <>
      <circle cx="12" cy="12" r="3" />
      <path d="M19.4 15a1.7 1.7 0 0 0 .34 1.87l.06.06-2.83 2.83-.06-.06a1.7 1.7 0 0 0-1.87-.34 1.7 1.7 0 0 0-1.04 1.56V21h-4v-.08A1.7 1.7 0 0 0 8.96 19.36a1.7 1.7 0 0 0-1.87.34l-.06.06-2.83-2.83.06-.06A1.7 1.7 0 0 0 4.6 15a1.7 1.7 0 0 0-1.56-1.04H3v-4h.04A1.7 1.7 0 0 0 4.6 8.92a1.7 1.7 0 0 0-.34-1.87l-.06-.06 2.83-2.83.06.06a1.7 1.7 0 0 0 1.87.34A1.7 1.7 0 0 0 10 3.04V3h4v.04a1.7 1.7 0 0 0 1.04 1.56 1.7 1.7 0 0 0 1.87-.34l.06-.06 2.83 2.83-.06.06a1.7 1.7 0 0 0-.34 1.87A1.7 1.7 0 0 0 20.96 10H21v4h-.04A1.7 1.7 0 0 0 19.4 15Z" />
    </>
  ),
  logout: (
    <>
      <path d="M10 4H5a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h5" />
      <path d="M15 8l4 4-4 4" />
      <path d="M19 12H9" />
    </>
  ),
};

function AccountMenuIcon({ name }) {
  return (
    <svg
      className={styles.accountMenuIcon}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.8"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      {ACCOUNT_ICONS[name]}
    </svg>
  );
}

function getInitials(value) {
  const text = (value || "").trim();
  if (!text) {
    return "DD";
  }
  return text
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0].toUpperCase())
    .join("");
}

function isRouteActive(pathname, route) {
  const routePath = route.split("?")[0];
  return (
    pathname === routePath ||
    (routePath === "/organization/offres" &&
      pathname.startsWith("/organization/offres/"))
  );
}

function AppHeader() {
  const { user, logout } = useAuth();
  const { pathname } = useLocation();
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);
  const [isAccountMenuOpen, setIsAccountMenuOpen] = useState(false);
  const [accountProfile, setAccountProfile] = useState(null);
  // US-17 : nombre de messages non lus du développeur (badge dans le menu)
  const [nonLus, setNonLus] = useState(0);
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
        { to: "/developer/offres", label: "Offres disponibles" },
        {
          to: "/developer/messages",
          label: nonLus > 0 ? `Messages (${nonLus})` : "Messages",
        },
        {
          to: "/profile/frameworks",
          label: "Mes frameworks et bibliothèques",
        },
      ]
    : isOrganization
      ? [
          { to: "/organization", label: "Espace organisation" },
          { to: "/organization/profil", label: "Mon profil" },
          { to: "/organization/offres", label: "Mes offres" },
          { to: "/organization/candidatures", label: "Candidatures" },
          { to: "/organization/developpeurs", label: "Développeurs" },
          { to: "/organization/recherche", label: "Recherche" },
          { to: "/organization/messages", label: "Messages" },
        ]
      : [];

  const accountLinks = isOrganization
    ? [
        { to: "/organization/profil", label: "Mon profil", icon: "profile" },
        { to: "/organization", label: "Espace organisation", icon: "home" },
        { to: "/organization/offres", label: "Mes offres", icon: "briefcase" },
        {
          to: "/organization/candidatures",
          label: "Candidatures reçues",
          icon: "inbox",
        },
        { to: "/organization/messages", label: "Messages", icon: "mail" },
        {
          to: "/organization/developpeurs",
          label: "Développeurs",
          icon: "users",
        },
        { to: "/organization/recherche", label: "Recherche", icon: "search" },
      ]
    : isDeveloper
      ? [
          { to: "/profile", label: "Mon profil", icon: "profile" },
          { to: "/developer", label: "Espace développeur", icon: "home" },
          {
            to: "/developer/offres",
            label: "Offres disponibles",
            icon: "briefcase",
          },
          {
            to: "/developer/messages",
            label: nonLus > 0 ? `Messages (${nonLus})` : "Messages",
            icon: "mail",
          },
          {
            to: "/profile/frameworks",
            label: "Frameworks & bibliothèques",
            icon: "code",
          },
        ]
      : [];
  const settingsLink = isOrganization
    ? {
        to: "/organization/profil?tab=settings",
        label: "Paramètres",
        icon: "settings",
      }
    : null;

  const accountDisplayName = isOrganization
    ? accountProfile?.organizationName ||
      accountProfile?.contactFullName ||
      user?.email
    : user?.email;
  const accountSubtitle = isOrganization
    ? accountProfile?.contactRole || "Organisation"
    : "Développeur";
  const accountAvatarUrl = isOrganization
    ? getAssetUrl(accountProfile?.logoUrl)
    : null;

  function closeMenus() {
    setIsMobileMenuOpen(false);
    setIsAccountMenuOpen(false);
  }

  // US-17 : le développeur voit arriver les nouveaux messages sans recharger
  // la page (badge du menu mis à jour toutes les 30 secondes).
  useEffect(() => {
    if (!isDeveloper) {
      return undefined;
    }

    let cancelled = false;

    function chargerNonLus() {
      getNombreNonLus()
        .then((response) => {
          if (!cancelled) {
            setNonLus(Number(response.data?.count) || 0);
          }
        })
        .catch(() => {
          // silencieux : on garde la dernière valeur connue
        });
    }

    chargerNonLus();
    const intervalId = window.setInterval(chargerNonLus, 30000);

    return () => {
      cancelled = true;
      window.clearInterval(intervalId);
    };
  }, [isDeveloper]);

  useEffect(() => {
    if (!isOrganization) {
      return undefined;
    }

    let cancelled = false;
    getOrganizationProfile()
      .then((data) => {
        if (!cancelled) {
          setAccountProfile(data);
        }
      })
      .catch(() => {
        if (!cancelled) {
          setAccountProfile(null);
        }
      });

    return () => {
      cancelled = true;
    };
  }, [isAccountMenuOpen, isOrganization]);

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
              {accountAvatarUrl ? (
                <img
                  src={accountAvatarUrl}
                  alt=""
                  className={styles.accountAvatarImage}
                />
              ) : (
                <span className={styles.accountTriggerInitials}>
                  {getInitials(accountDisplayName)}
                </span>
              )}
            </button>

            <div
              id="account-menu"
              className={styles.accountDropdown}
              hidden={!isAccountMenuOpen}
            >
              <div className={styles.accountHeader}>
                <span className={styles.accountAvatar}>
                  {accountAvatarUrl ? (
                    <img
                      src={accountAvatarUrl}
                      alt=""
                      className={styles.accountAvatarImage}
                    />
                  ) : (
                    getInitials(accountDisplayName)
                  )}
                </span>
                <span className={styles.accountIdentity}>
                  <span className={styles.accountName}>
                    {accountDisplayName}
                  </span>
                  <span className={styles.accountSubtitle}>
                    {accountSubtitle}
                  </span>
                </span>
              </div>

              {accountLinks.length > 0 && (
                <>
                  <div className={styles.accountDivider} role="separator" />
                  <div className={styles.accountSection}>
                    {accountLinks.map((link) => {
                      const active = isRouteActive(pathname, link.to);
                      return (
                        <Link
                          key={link.to}
                          to={link.to}
                          className={`${styles.accountMenuItem} ${
                            active ? styles.accountMenuItemActive : ""
                          }`}
                          aria-current={active ? "page" : undefined}
                          onClick={closeMenus}
                        >
                          <AccountMenuIcon name={link.icon} />
                          <span>{link.label}</span>
                        </Link>
                      );
                    })}
                  </div>
                </>
              )}

              {settingsLink && (
                <>
                  <div className={styles.accountDivider} role="separator" />
                  <div className={styles.accountSection}>
                    <Link
                      to={settingsLink.to}
                      className={styles.accountMenuItem}
                      onClick={closeMenus}
                    >
                      <AccountMenuIcon name={settingsLink.icon} />
                      <span>{settingsLink.label}</span>
                    </Link>
                  </div>
                </>
              )}

              <div className={styles.accountDivider} role="separator" />

              <div className={styles.accountSection}>
                <button
                  type="button"
                  className={`${styles.accountMenuItem} ${styles.accountLogoutItem}`}
                  onClick={() => {
                    closeMenus();
                    logout();
                  }}
                >
                  <AccountMenuIcon name="logout" />
                  <span>Se déconnecter</span>
                </button>
              </div>
            </div>
          </div>
        )}
      </div>
    </header>
  );
}

export default AppHeader;
