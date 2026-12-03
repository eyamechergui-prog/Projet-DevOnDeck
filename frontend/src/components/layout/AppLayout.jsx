import { Outlet, useLocation } from "react-router-dom";
import AppFooter from "./AppFooter";
import AppHeader from "./AppHeader";
import styles from "./AppLayout.module.css";

function AppLayout() {
  const { pathname } = useLocation();

  return (
    <div className={styles.layout}>
      <AppHeader key={pathname} />
      <div className={styles.main}>
        <Outlet />
      </div>
      <AppFooter />
    </div>
  );
}

export default AppLayout;
