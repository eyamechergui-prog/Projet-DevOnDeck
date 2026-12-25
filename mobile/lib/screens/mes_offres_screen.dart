import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../models/offre.dart';
import '../services/offre_service.dart';
import '../widgets/profile_status_message.dart';
import 'ajouter_offre_screen.dart';
import 'candidatures_recues_screen.dart';
import 'matching_screen.dart';

/// US-29 : liste des offres de l'organisation
/// US-30 : suppression d'une offre
///
/// Cet écran est affiché DANS HomeShell (qui a déjà la barre du haut avec
/// l'email et la déconnexion) : il n'a donc pas de AppBar à lui.
class MesOffresScreen extends StatefulWidget {
  const MesOffresScreen({super.key});

  @override
  State<MesOffresScreen> createState() => _MesOffresScreenState();
}

class _MesOffresScreenState extends State<MesOffresScreen> {
  final OffreService _offreService = OffreService();

  List<Offre> _offres = []; // vide au départ
  String _message = ''; // message d'erreur
  bool _chargement = true; // true pendant le chargement

  // initState s'exécute une seule fois, à l'ouverture de l'écran
  @override
  void initState() {
    super.initState();
    _chargerOffres();
  }

  @override
  void dispose() {
    _offreService.dispose();
    super.dispose();
  }

  // US-29 : demande les offres au backend
  Future<void> _chargerOffres() async {
    setState(() {
      _chargement = true;
      _message = '';
    });

    try {
      final offres = await _offreService.getMesOffres();
      if (!mounted) return;
      setState(() => _offres = offres);
    } on OffreApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _offres = [];
        _message = e.message;
      });
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  // Ouvre l'écran d'ajout, puis recharge la liste si une offre a été ajoutée
  Future<void> _ouvrirAjout() async {
    final ajoute = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AjouterOffreScreen()),
    );

    if (ajoute == true && mounted) {
      _chargerOffres();
    }
  }

  // US-30 : supprimer une offre
  Future<void> _supprimerOffre(Offre offre) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Supprimer l'offre ?"),
        content: Text('« ${offre.titre} » sera supprimée définitivement.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: AuthColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirme != true) return;

    try {
      await _offreService.supprimerOffre(offre.id);
      if (!mounted) return;

      setState(() => _offres.removeWhere((o) => o.id == offre.id));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Offre supprimée')));
    } on OffreApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  // Une pastille pour une compétence
  Widget _pastille(String texte) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AuthColors.webHomeCream,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AuthColors.webHomeLine),
      ),
      child: Text(
        texte,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AuthColors.webHomeInk,
        ),
      ),
    );
  }

  BoxDecoration _decorationCarte() {
    return BoxDecoration(
      color: AuthColors.webHomeWhite,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AuthColors.webHomeLine),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF1A1A1A).withValues(alpha: 0.04),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // En-tête : titre, nombre d'offres et bouton "Ajouter un poste"
  Widget _entete() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _decorationCarte(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mes offres',
            style: TextStyle(
              color: AuthColors.webHomeInk,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Publiez et gérez les postes que vous proposez aux développeurs.',
            style: TextStyle(color: AuthColors.webHomeMuted, height: 1.5),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _ouvrirAjout,
            icon: const Icon(Icons.add),
            label: const Text('Ajouter un poste'),
            style: FilledButton.styleFrom(
              backgroundColor: AuthColors.webHomeBrown,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // La carte d'une offre
  Widget _carteOffre(Offre offre) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: _decorationCarte(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ligne du haut : le titre à gauche, la poubelle à droite
          Row(
            children: [
              Expanded(
                child: Text(
                  offre.titre,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AuthColors.webHomeInk,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: AuthColors.error,
                ),
                tooltip: "Supprimer l'offre",
                onPressed: () => _supprimerOffre(offre),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            offre.description,
            style: const TextStyle(
              fontSize: 14,
              color: AuthColors.webHomeInk,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          // Wrap : les pastilles passent à la ligne s'il n'y a plus de place
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: offre.competences.map(_pastille).toList(),
          ),
          if (offre.datePublication.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Publiée le : ${offre.dateAffichee}',
              style: const TextStyle(fontSize: 12, color: AuthColors.webHomeMuted),
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => MatchingScreen(
                        offreId: offre.id,
                        titreOffre: offre.titre,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.groups),
                label: const Text('Voir les profils compatibles'),
                style: FilledButton.styleFrom(
                  backgroundColor: AuthColors.webHomeBrown,
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CandidaturesRecuesScreen(
                        offreId: offre.id,
                        offreTitre: offre.titre,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.inbox_outlined),
                label: const Text('Voir les candidatures'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AuthColors.webHomeBrown,
                  side: const BorderSide(color: AuthColors.webHomeBrown),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.webHomeBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            // RefreshIndicator : on tire vers le bas pour recharger
            child: RefreshIndicator(
              color: AuthColors.webHomeBrown,
              onRefresh: _chargerOffres,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _entete(),
                  const SizedBox(height: 20),

                  if (_chargement)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AuthColors.webHomeBrown,
                        ),
                      ),
                    ),

                  if (!_chargement && _message.isNotEmpty) ...[
                    ProfileStatusMessage(message: _message, isSuccess: false),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        onPressed: _chargerOffres,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AuthColors.webHomeBrown,
                          side: const BorderSide(
                            color: AuthColors.webHomeLine,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text('Réessayer'),
                      ),
                    ),
                  ],

                  if (!_chargement && _message.isEmpty && _offres.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AuthColors.webHomeWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AuthColors.webHomeLine),
                      ),
                      child: const Text(
                        'Aucune offre publiée pour le moment',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AuthColors.webHomeMuted),
                      ),
                    ),

                  // Une carte pour chaque offre
                  if (!_chargement) ..._offres.map(_carteOffre),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
