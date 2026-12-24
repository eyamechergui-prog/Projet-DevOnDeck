import 'package:flutter/material.dart';

import '../config/developer_profile_colors.dart';
import '../models/offre_developpeur.dart';
import '../services/offre_developpeur_service.dart';
import '../widgets/profile_status_message.dart';

/// US-12 : le développeur consulte les offres publiées et peut postuler.
///
/// Cet écran est affiché DANS HomeShell (onglet « Offres » de la barre du bas) :
/// il n'a donc pas de AppBar à lui.
class OffresDeveloppeurScreen extends StatefulWidget {
  const OffresDeveloppeurScreen({super.key});

  @override
  State<OffresDeveloppeurScreen> createState() =>
      _OffresDeveloppeurScreenState();
}

class _OffresDeveloppeurScreenState extends State<OffresDeveloppeurScreen> {
  final OffreDeveloppeurService _service = OffreDeveloppeurService();
  final TextEditingController _rechercheController = TextEditingController();

  List<OffreDeveloppeur> _offres = []; // vide au départ
  String _message = ''; // message d'erreur
  bool _chargement = true; // true pendant le chargement
  String _recherche = ''; // texte tapé dans le champ de recherche

  // id de l'offre en cours d'envoi (pour bloquer le double clic)
  int? _envoiEnCours;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  @override
  void dispose() {
    _rechercheController.dispose();
    _service.dispose();
    super.dispose();
  }

  // Demande les offres au backend
  Future<void> _charger() async {
    setState(() {
      _chargement = true;
      _message = '';
    });

    try {
      final offres = await _service.getOffresDisponibles();
      if (!mounted) return;
      setState(() => _offres = offres);
    } on OffreDeveloppeurApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _offres = [];
        _message = e.message;
      });
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  // Offres affichées : filtrées par le champ de recherche
  List<OffreDeveloppeur> get _offresAffichees {
    final texte = _recherche.trim().toLowerCase();
    if (texte.isEmpty) return _offres;

    return _offres.where((offre) {
      return offre.titre.toLowerCase().contains(texte) ||
          offre.organisation.toLowerCase().contains(texte) ||
          offre.competences.any((c) => c.toLowerCase().contains(texte));
    }).toList();
  }

  void _marquerPostule(int id) {
    setState(() {
      _offres = _offres
          .map((o) => o.id == id ? o.copyWith(dejaPostule: true) : o)
          .toList();
    });
  }

  void _afficherMessage(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  // Postuler : on demande confirmation (une candidature ne peut pas être retirée)
  Future<void> _postuler(OffreDeveloppeur offre) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Theme(
        data: developerProfileTheme(),
        child: AlertDialog(
        title: const Text('Postuler à cette offre ?'),
        content: Text(
          offre.organisation.isEmpty
              ? '« ${offre.titre} »'
              : '« ${offre.titre} » — ${offre.organisation}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Postuler',
              style: TextStyle(color: DeveloperProfileColors.accent),
            ),
          ),
        ],
        ),
      ),
    );

    if (confirme != true || !mounted) return;

    setState(() => _envoiEnCours = offre.id);

    try {
      final creee = await _service.postuler(offre.id);
      if (!mounted) return;

      _marquerPostule(offre.id);
      _afficherMessage(
        creee
            ? 'Candidature envoyée'
            : 'Vous avez déjà postulé à cette offre',
      );
    } on OffreDeveloppeurApiException catch (e) {
      if (!mounted) return;

      if (e.statusCode == 404) {
        // l'organisation a supprimé l'offre entre-temps
        setState(() => _offres.removeWhere((o) => o.id == offre.id));
        _afficherMessage("Cette offre n'existe plus.");
      } else {
        _afficherMessage(e.message);
      }
    } finally {
      if (mounted) setState(() => _envoiEnCours = null);
    }
  }

  BoxDecoration _decorationCarte() {
    return BoxDecoration(
      color: DeveloperProfileColors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: DeveloperProfileColors.cardBorder),
    );
  }

  // Une pastille pour une compétence
  Widget _pastille(String texte) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: DeveloperProfileColors.skillBackground,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: DeveloperProfileColors.skillBorder),
      ),
      child: Text(
        texte,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: DeveloperProfileColors.heading,
        ),
      ),
    );
  }

  // En-tête : titre, nombre d'offres et champ de recherche
  Widget _entete() {
    final nombre = _offres.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _decorationCarte().copyWith(
        color: DeveloperProfileColors.beige,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Offres disponibles',
            style: TextStyle(
              color: DeveloperProfileColors.heading,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            !_chargement && nombre > 0
                ? '$nombre offre${nombre > 1 ? 's' : ''} publiée${nombre > 1 ? 's' : ''} par les organisations.'
                : 'Consultez les postes publiés par les organisations et postulez.',
            style: const TextStyle(color: DeveloperProfileColors.muted, height: 1.5),
          ),
          if (nombre > 0) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _rechercheController,
              onChanged: (valeur) => setState(() => _recherche = valeur),
              decoration: InputDecoration(
                hintText: 'Rechercher par titre, organisation ou compétence',
                hintStyle: const TextStyle(color: DeveloperProfileColors.inputHint),
                prefixIcon: const Icon(
                  Icons.search,
                  color: DeveloperProfileColors.muted,
                ),
                suffixIcon: _recherche.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Effacer',
                        onPressed: () {
                          _rechercheController.clear();
                          setState(() => _recherche = '');
                        },
                      ),
                filled: true,
                fillColor: DeveloperProfileColors.inputBackground,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: DeveloperProfileColors.inputBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: DeveloperProfileColors.inputBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: DeveloperProfileColors.accent),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Le bouton « Postuler » (trois états : normal, envoi, déjà postulé)
  Widget _boutonPostuler(OffreDeveloppeur offre) {
    final enEnvoi = _envoiEnCours == offre.id;
    final desactive = offre.dejaPostule || _envoiEnCours != null;

    final String texte;
    if (offre.dejaPostule) {
      texte = 'Candidature envoyée ✓';
    } else if (enEnvoi) {
      texte = 'Envoi...';
    } else {
      texte = 'Postuler';
    }

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: desactive ? null : () => _postuler(offre),
        style: FilledButton.styleFrom(
          backgroundColor: DeveloperProfileColors.accent,
          disabledBackgroundColor: DeveloperProfileColors.beige,
          disabledForegroundColor: offre.dejaPostule
              ? DeveloperProfileColors.accent
              : DeveloperProfileColors.muted,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        child: Text(texte),
      ),
    );
  }

  // La carte d'une offre
  Widget _carteOffre(OffreDeveloppeur offre) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: _decorationCarte(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            offre.titre,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: DeveloperProfileColors.heading,
            ),
          ),
          if (offre.organisation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.business_outlined,
                  size: 16,
                  color: DeveloperProfileColors.accent,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    offre.organisation,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: DeveloperProfileColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          _DescriptionDepliable(offre.description),
          if (offre.competences.isNotEmpty) ...[
            const SizedBox(height: 14),
            // Wrap : les pastilles passent à la ligne s'il n'y a plus de place
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: offre.competences.map(_pastille).toList(),
            ),
          ],
          if (offre.datePublication.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Publiée le : ${offre.dateAffichee}',
              style: const TextStyle(fontSize: 12, color: DeveloperProfileColors.muted),
            ),
          ],
          const SizedBox(height: 16),
          _boutonPostuler(offre),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final offres = _offresAffichees;

    return Theme(
      data: developerProfileTheme(),
      child: Scaffold(
      backgroundColor: DeveloperProfileColors.pageBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            // RefreshIndicator : on tire vers le bas pour recharger
            child: RefreshIndicator(
              color: DeveloperProfileColors.accent,
              onRefresh: _charger,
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
                          color: DeveloperProfileColors.accent,
                        ),
                      ),
                    ),

                  if (!_chargement && _message.isNotEmpty) ...[
                    ProfileStatusMessage(
                      message: _message,
                      isSuccess: false,
                      successColor: DeveloperProfileColors.accent,
                      errorColor: DeveloperProfileColors.error,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        onPressed: _charger,
                        child: const Text('Réessayer'),
                      ),
                    ),
                  ],

                  if (!_chargement && _message.isEmpty && _offres.isEmpty)
                    _blocVide('Aucune offre disponible pour le moment'),

                  if (!_chargement &&
                      _message.isEmpty &&
                      _offres.isNotEmpty &&
                      offres.isEmpty)
                    _blocVide('Aucune offre ne correspond à votre recherche'),

                  // Une carte pour chaque offre
                  if (!_chargement) ...offres.map(_carteOffre),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _blocVide(String texte) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: DeveloperProfileColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DeveloperProfileColors.cardBorder),
      ),
      child: Text(
        texte,
        textAlign: TextAlign.center,
        style: const TextStyle(color: DeveloperProfileColors.muted),
      ),
    );
  }
}

/// Description limitée à 4 lignes, avec « Voir plus » / « Voir moins »
/// quand elle est longue (jusqu'à 2000 caractères côté backend).
class _DescriptionDepliable extends StatefulWidget {
  const _DescriptionDepliable(this.texte);

  final String texte;

  @override
  State<_DescriptionDepliable> createState() => _DescriptionDepliableState();
}

class _DescriptionDepliableState extends State<_DescriptionDepliable> {
  static const int _seuil = 180; // au-dessus : on propose « Voir plus »

  bool _ouvert = false;

  @override
  Widget build(BuildContext context) {
    final longue = widget.texte.length > _seuil;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.texte,
          maxLines: longue && !_ouvert ? 4 : null,
          overflow: longue && !_ouvert
              ? TextOverflow.ellipsis
              : TextOverflow.visible,
          style: const TextStyle(
            fontSize: 14,
            color: DeveloperProfileColors.text,
            height: 1.5,
          ),
        ),
        if (longue)
          TextButton(
            onPressed: () => setState(() => _ouvert = !_ouvert),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: DeveloperProfileColors.accent,
            ),
            child: Text(_ouvert ? 'Voir moins' : 'Voir plus'),
          ),
      ],
    );
  }
}