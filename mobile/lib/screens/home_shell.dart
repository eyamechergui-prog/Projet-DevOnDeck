import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/profile_colors.dart';
import '../models/auth_session.dart';
import '../providers/auth_provider.dart';
import '../providers/developer_directory_provider.dart';
import '../providers/developer_search_provider.dart';
import '../providers/profile_provider.dart';
import '../services/developer_directory_service.dart';
import '../services/developer_search_service.dart';
import '../services/profile_service.dart';
import 'developer_directory_screen.dart';
import 'developer_search_screen.dart';
import 'mes_offres_screen.dart';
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
  // Organisation : false = annuaire, true = recherche par compétences.
  bool _showSearch = false;

  // Organisation : true = écran « Mes offres » (publier / consulter / supprimer).
  bool _showOffres = false;

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  Widget _buildDeveloperSpace() {
    return ChangeNotifierProvider(
      create: (_) => ProfileProvider(ProfileService()),
      child: const ProfileScreen(),
    );
  }

  Widget _buildOrganizationSpace() {
    if (_showOffres) return const MesOffresScreen();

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
      child: _showSearch
          ? DeveloperSearchScreen(
              onOpenDirectory: () => setState(() => _showSearch = false),
            )
          : DeveloperDirectoryScreen(
              onOpenSearch: () => setState(() => _showSearch = true),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDeveloper = widget.session.isDeveloper;

    return PopScope(
      // Le bouton retour d'Android revient de la recherche vers l'annuaire.
      canPop: isDeveloper || (!_showSearch && !_showOffres),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          setState(() {
            _showSearch = false;
            _showOffres = false;
          });
        }
      },
      child: Scaffold(
        backgroundColor: ProfileColors.pageBackground,
        appBar: AppBar(
          backgroundColor: ProfileColors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          shape: const Border(
            bottom: BorderSide(color: ProfileColors.cardBorder),
          ),
          title: Text(
            widget.session.email,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: ProfileColors.muted, fontSize: 14),
          ),
          actions: [
            if (!isDeveloper)
              IconButton(
                onPressed: () => setState(() {
                  _showOffres = !_showOffres;
                  _showSearch = false;
                }),
                icon: Icon(_showOffres ? Icons.groups : Icons.work_outline),
                color: ProfileColors.green,
                tooltip: _showOffres ? 'Développeurs' : 'Mes offres',
              ),
            IconButton(
              onPressed: _confirmLogout,
              icon: const Icon(Icons.logout),
              color: ProfileColors.green,
              tooltip: 'Se déconnecter',
            ),
          ],
        ),
        body: isDeveloper ? _buildDeveloperSpace() : _buildOrganizationSpace(),
      ),
    );
  }
}

