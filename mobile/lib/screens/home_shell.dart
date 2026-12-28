import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/auth_colors.dart';
import '../config/developer_profile_colors.dart';
import '../config/profile_colors.dart';
import '../models/auth_session.dart';
import '../models/organization_profile.dart';
import '../providers/auth_provider.dart';
import '../providers/developer_directory_provider.dart';
import '../providers/developer_search_provider.dart';
import '../providers/message_provider.dart';
import '../providers/organization_profile_provider.dart';
import '../providers/profile_provider.dart';
import '../services/developer_directory_service.dart';
import '../services/developer_search_service.dart';
import '../services/message_service.dart';
import '../services/organization_profile_service.dart';
import '../services/profile_service.dart';
import '../widgets/organization_account_menu.dart';
import 'developer_directory_screen.dart';
import 'developer_search_screen.dart';
import 'candidatures_recues_screen.dart';
import 'dashboard_screen.dart';
import 'mes_offres_screen.dart';
import 'messages_screen.dart';
import 'offres_developpeur_screen.dart';
import 'organization_profile_screen.dart';
import 'profile_screen.dart';

/// Espace de l'utilisateur connecté, avec le bouton de déconnexion.
///
/// Il n'ajoute aucun nouvel écran : il affiche ceux qui existent déjà.
/// - DEVELOPPEUR  : ProfileScreen
/// - ORGANISATION : DeveloperDirectoryScreen (et DeveloperSearchScreen),
///                 plus MesOffresScreen (bouton « mallette » de la barre)
///
/// Les providers sont créés ici : ils sont donc recréés à chaque connexion,
/// et les données d'un utilisateur ne restent pas visibles pour le suivant.
class HomeShell extends StatefulWidget {
  const HomeShell({required this.session, super.key});

  final AuthSession session;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  // Organisation : 0 = tableau de bord, 1 = annuaire,
  // 2 = recherche par compétences, 3 = mes offres, 4 = profil.
  int _orgTabIndex = 0;
  
  // Développeur : 0 = tableau de bord, 1 = mon profil,
  // 2 = offres disponibles.
  int _developerTab = 0;

  // Onglet demandé dans le profil organisation (Mon profil / Paramètres).
  OrganizationProfileTab _orgProfileTab = OrganizationProfileTab.profile;
  int _orgProfileRequestId = 0;

  // Profil chargé pour l'en-tête du menu compte (comme AppHeader.jsx).
  final OrganizationProfileService _organizationProfileService =
      OrganizationProfileService();
  OrganizationProfile? _accountProfile;
  bool _loadingAccountProfile = false;

  // US-35 : messagerie, créée ici pour être partagée par la barre du haut,
  // l'annuaire, la recherche et l'écran des messages.
  final MessageProvider _messages = MessageProvider(MessageService());

  // Badge de messages non lus rafraîchi automatiquement (développeur).
  Timer? _unreadTimer;

  @override
  void initState() {
    super.initState();
    if (widget.session.isDeveloper) {
      _messages.refreshUnreadCount();
      _unreadTimer = Timer.periodic(
        const Duration(seconds: 20),
        (_) => _messages.refreshUnreadCount(),
      );
    } else {
      _loadAccountProfile();
    }
  }

  Future<void> _loadAccountProfile() async {
    if (_loadingAccountProfile || widget.session.isDeveloper) return;
    _loadingAccountProfile = true;
    try {
      final profile = await _organizationProfileService.getProfile();
      if (!mounted) return;
      setState(() => _accountProfile = profile);
    } catch (_) {
      if (!mounted) return;
      setState(() => _accountProfile = null);
    } finally {
      _loadingAccountProfile = false;
    }
  }

  void _selectOrganizationTab(
    int index, {
    OrganizationProfileTab? profileTab,
  }) {
    setState(() {
      if (profileTab != null) {
        _orgProfileTab = profileTab;
        _orgProfileRequestId++;
      }
      _orgTabIndex = index;
    });
  }

  void _handleAccountMenuAction(OrganizationAccountMenuAction action) {
    switch (action) {
      case OrganizationAccountMenuAction.profile:
        _selectOrganizationTab(
          4,
          profileTab: OrganizationProfileTab.profile,
        );
        break;
      case OrganizationAccountMenuAction.organization:
      case OrganizationAccountMenuAction.developers:
        _selectOrganizationTab(1);
        break;
      case OrganizationAccountMenuAction.search:
        _selectOrganizationTab(2);
        break;
      case OrganizationAccountMenuAction.offers:
        _selectOrganizationTab(3);
        break;
      case OrganizationAccountMenuAction.candidatures:
        _openCandidatures();
        break;
      case OrganizationAccountMenuAction.messages:
        _openMessages();
        break;
      case OrganizationAccountMenuAction.settings:
        _selectOrganizationTab(
          4,
          profileTab: OrganizationProfileTab.settings,
        );
        break;
      case OrganizationAccountMenuAction.logout:
        _confirmLogout();
        break;
    }
  }

  @override
  void dispose() {
    _unreadTimer?.cancel();
    _messages.dispose();
    super.dispose();
  }

  Future<void> _openCandidatures() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CandidaturesRecuesScreen(),
      ),
    );
  }

  Future<void> _openMessages() async {
    final isDeveloper = widget.session.isDeveloper;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: _messages,
          child: MessagesScreen(isDeveloper: isDeveloper),
        ),
      ),
    );
    // le développeur a pu lire des messages : on met le badge à jour
    if (isDeveloper) _messages.refreshUnreadCount();
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Theme(
        data: widget.session.isDeveloper
            ? developerProfileTheme()
            : Theme.of(dialogContext),
        child: AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
          'Vous devrez vous reconnecter pour accéder à votre espace.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Se déconnecter'),
          ),
        ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

    Widget _buildDeveloperSpace() {
    // IndexedStack garde les écrans en vie : en changeant d'onglet,
    // le profil en cours de saisie n'est pas perdu.
    return IndexedStack(
      index: _developerTab,
      children: [
        DashboardScreen(
          isDeveloper: true,
          sessionEmail: widget.session.email,
          onOpenProfile: () => setState(() => _developerTab = 1),
          onOpenOffers: () => setState(() => _developerTab = 2),
          onOpenMessages: _openMessages,
          onOpenDirectory: () {},
          onOpenSearch: () {},
          onOpenCandidatures: () {},
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(ProfileService()),
          child: const ProfileScreen(),
        ),
        const OffresDeveloppeurScreen(),
      ],
    );
  }

  // Barre du bas du développeur (Mon profil / Offres), aux couleurs
  // du profil développeur.
  Widget _buildDeveloperNavigationBar() {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: DeveloperProfileColors.white,
        indicatorColor: DeveloperProfileColors.beige,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: selected
                ? DeveloperProfileColors.accent
                : DeveloperProfileColors.muted,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      child: NavigationBar(
        backgroundColor: DeveloperProfileColors.white,
        indicatorColor: DeveloperProfileColors.beige,
        selectedIndex: _developerTab,
        onDestinationSelected: (index) =>
            setState(() => _developerTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.dashboard_outlined,
              color: DeveloperProfileColors.muted,
            ),
            selectedIcon: Icon(
              Icons.dashboard,
              color: DeveloperProfileColors.accent,
            ),
            label: 'Tableau de bord',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.person_outline,
              color: DeveloperProfileColors.muted,
            ),
            selectedIcon: Icon(
              Icons.person,
              color: DeveloperProfileColors.accent,
            ),
            label: 'Mon profil',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.work_outline,
              color: DeveloperProfileColors.muted,
            ),
            selectedIcon: Icon(
              Icons.work,
              color: DeveloperProfileColors.accent,
            ),
            label: 'Offres',
          ),
        ],
      ),
    );
  }

  Widget _buildOrganizationSpace() {
    if (_orgTabIndex == 0) {
      return DashboardScreen(
        isDeveloper: false,
        sessionEmail: widget.session.email,
        onOpenProfile: () => _selectOrganizationTab(
          4,
          profileTab: OrganizationProfileTab.profile,
        ),
        onOpenOffers: () => _selectOrganizationTab(3),
        onOpenMessages: _openMessages,
        onOpenDirectory: () => _selectOrganizationTab(1),
        onOpenSearch: () => _selectOrganizationTab(2),
        onOpenCandidatures: _openCandidatures,
      );
    }

    if (_orgTabIndex == 3) return const MesOffresScreen();

    if (_orgTabIndex == 4) {
      return ChangeNotifierProvider(
        create: (_) => OrganizationProfileProvider(
          OrganizationProfileService(),
        ),
        child: OrganizationProfileScreen(
          key: ValueKey(
            'organization-profile-${_orgProfileTab.name}-'
            '$_orgProfileRequestId',
          ),
          sessionEmail: widget.session.email,
          initialTab: _orgProfileTab,
          onRequestLogout: _confirmLogout,
          onOpenDirectory: () => _selectOrganizationTab(1),
          onOpenOffers: () => _selectOrganizationTab(3),
          onOpenMessages: _openMessages,
        ),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              DeveloperDirectoryProvider(DeveloperDirectoryService()),
        ),
        ChangeNotifierProvider(
          create: (_) => DeveloperSearchProvider(DeveloperSearchService()),
        ),
      ],
      child: _orgTabIndex == 2
          ? DeveloperSearchScreen(
              onOpenDirectory: () => setState(() => _orgTabIndex = 1),
            )
          : DeveloperDirectoryScreen(
              onOpenSearch: () => setState(() => _orgTabIndex = 2),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDeveloper = widget.session.isDeveloper;
    // Le profil organisation reprend le fond blanc de la page web ;
    // l'espace organisation (annuaire, recherche, offres) reprend le fond
    // crème de la page d'accueil web (Home.module.css : --cream).
    final isOrgProfile = !isDeveloper && _orgTabIndex == 4;
    final scaffoldBackground = isDeveloper
        ? ProfileColors.pageBackground
        : isOrgProfile
        ? AuthColors.bgWhite
        : AuthColors.webHomeBackground;
    final appBarBorderColor = isDeveloper
        ? DeveloperProfileColors.cardBorder
        : AuthColors.webHomeLine;
    final appBarTitleColor = isDeveloper
        ? DeveloperProfileColors.muted
        : AuthColors.webHomeMuted;
    final appBarIconColor = isDeveloper
        ? DeveloperProfileColors.accent
        : AuthColors.webHomeBrown;

    return ChangeNotifierProvider.value(
      value: _messages,
      child: PopScope(
        // Le bouton retour d'Android revient vers l'annuaire depuis Recherche,
        // Mes offres ou le profil.
               // Le développeur qui est sur l'onglet « Offres » revient d'abord au profil.
        canPop: isDeveloper ? _developerTab == 0 : _orgTabIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            setState(() {
              _orgTabIndex = 0;
              _developerTab = 0;
            });
          }
        },
        child: Scaffold(
          backgroundColor: scaffoldBackground,
          appBar: AppBar(
            backgroundColor: AuthColors.bgWhite,
            elevation: 0,
            scrolledUnderElevation: 0,
            shape: Border(bottom: BorderSide(color: appBarBorderColor)),
            title: Text(
              widget.session.email,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: appBarTitleColor, fontSize: 14),
            ),
            actions: [
              if (!isDeveloper)
                IconButton(
                  onPressed: _openCandidatures,
                  tooltip: 'Candidatures reçues',
                  color: appBarIconColor,
                  icon: const Icon(Icons.inbox_outlined),
                ),
              Consumer<MessageProvider>(
                builder: (context, messages, _) => IconButton(
                  onPressed: _openMessages,
                  tooltip: isDeveloper ? 'Mes messages' : 'Messages envoyés',
                  color: appBarIconColor,
                  icon: Badge(
                    isLabelVisible: isDeveloper && messages.unreadCount > 0,
                    label: Text('${messages.unreadCount}'),
                    child: const Icon(Icons.mail_outline),
                  ),
                ),
              ),
              if (isDeveloper)
                IconButton(
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout),
                  color: appBarIconColor,
                  tooltip: 'Se déconnecter',
                )
              else
                OrganizationAccountMenu(
                  email: widget.session.email,
                  profile: _accountProfile,
                  activeTabIndex: _orgTabIndex,
                  profileTab:
                      _orgProfileTab == OrganizationProfileTab.profile,
                  onOpened: _loadAccountProfile,
                  onSelected: _handleAccountMenuAction,
                ),
            ],
          ),
          body: isDeveloper
              ? _buildDeveloperSpace()
              : _buildOrganizationSpace(),
          bottomNavigationBar: isDeveloper
              ? _buildDeveloperNavigationBar()
              : NavigationBarTheme(
                  data: NavigationBarThemeData(
                    backgroundColor: AuthColors.bgWhite,
                    indicatorColor: AuthColors.bgBeigeStrong,
                    surfaceTintColor: Colors.transparent,
                    labelTextStyle: WidgetStateProperty.resolveWith((states) {
                      final selected = states.contains(WidgetState.selected);
                      return TextStyle(
                        color: selected
                            ? AuthColors.webHomeBrown
                            : AuthColors.webHomeMuted,
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      );
                    }),
                  ),
                  child: NavigationBar(
                    backgroundColor: AuthColors.bgWhite,
                    indicatorColor: AuthColors.bgBeigeStrong,
                    selectedIndex: _orgTabIndex,
                    onDestinationSelected: (index) => setState(() {
                      if (index == 4) {
                        _orgProfileTab = OrganizationProfileTab.profile;
                        _orgProfileRequestId++;
                      }
                      _orgTabIndex = index;
                    }),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(
                          Icons.dashboard_outlined,
                          color: AuthColors.webHomeMuted,
                        ),
                        selectedIcon: Icon(
                          Icons.dashboard,
                          color: AuthColors.webHomeBrown,
                        ),
                        label: 'Tableau de bord',
                      ),
                      NavigationDestination(
                        icon: Icon(
                          Icons.groups_outlined,
                          color: AuthColors.webHomeMuted,
                        ),
                        selectedIcon: Icon(
                          Icons.groups,
                          color: AuthColors.webHomeBrown,
                        ),
                        label: 'Développeurs',
                      ),
                      NavigationDestination(
                        icon: Icon(
                          Icons.search,
                          color: AuthColors.webHomeMuted,
                        ),
                        selectedIcon: Icon(
                          Icons.search,
                          color: AuthColors.webHomeBrown,
                        ),
                        label: 'Recherche',
                      ),
                      NavigationDestination(
                        icon: Icon(
                          Icons.work_outline,
                          color: AuthColors.webHomeMuted,
                        ),
                        selectedIcon: Icon(
                          Icons.work,
                          color: AuthColors.webHomeBrown,
                        ),
                        label: 'Mes offres',
                      ),
                      NavigationDestination(
                        icon: Icon(
                          Icons.person_outline,
                          color: AuthColors.webHomeMuted,
                        ),
                        selectedIcon: Icon(
                          Icons.person,
                          color: AuthColors.webHomeBrown,
                        ),
                        label: 'Profil',
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

