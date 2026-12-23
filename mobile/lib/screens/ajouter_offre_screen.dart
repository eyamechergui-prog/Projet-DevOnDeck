import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../services/offre_service.dart';
import '../widgets/auth_button.dart';
import '../widgets/profile_status_message.dart';

/// US-28 : écran pour publier une offre.
/// Ouvert avec Navigator.push depuis MesOffresScreen.
/// Renvoie `true` à l'écran précédent quand l'offre a bien été publiée.
class AjouterOffreScreen extends StatefulWidget {
  const AjouterOffreScreen({super.key});

  @override
  State<AjouterOffreScreen> createState() => _AjouterOffreScreenState();
}

class _AjouterOffreScreenState extends State<AjouterOffreScreen> {
  // Les controllers permettent de lire ce que l'utilisateur écrit
  final _titreController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _competencesController = TextEditingController();

  final OffreService _offreService = OffreService();

  String _message = ''; // message d'erreur
  bool _chargement = false; // true pendant l'envoi au serveur

  @override
  void dispose() {
    _titreController.dispose();
    _descriptionController.dispose();
    _competencesController.dispose();
    _offreService.dispose();
    super.dispose();
  }

  // Exécutée quand on clique sur "Ajouter le poste"
  Future<void> _ajouterOffre() async {
    final titre = _titreController.text.trim();
    final description = _descriptionController.text.trim();
    final competences = _competencesController.text.trim();

    if (titre.isEmpty || description.isEmpty || competences.isEmpty) {
      setState(() => _message = 'Veuillez remplir tous les champs');
      return;
    }

    // "Java, Spring" -> ["Java", "Spring"]
    final liste = competences
        .split(',')
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toList();

    setState(() {
      _chargement = true;
      _message = '';
    });

    try {
      await _offreService.ajouterOffre(titre, description, liste);

      // true = une offre a été ajoutée, la liste doit se recharger
      if (!mounted) return;
      Navigator.pop(context, true);
    } on OffreApiException catch (e) {
      if (!mounted) return;
      setState(() => _message = e.message);
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  // Un champ avec son titre (label au-dessus)
  Widget _champ(
    String label,
    TextEditingController controller,
    String hint, {
    int lignes = 1,
  }) {
    OutlineInputBorder bordure(Color couleur, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: couleur, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AuthColors.webHomeInk,
            ),
          ),
        ),
        TextField(
          controller: controller,
          minLines: lignes,
          maxLines: lignes,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AuthColors.webHomeMuted),
            filled: true,
            fillColor: AuthColors.webHomeWhite,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: bordure(AuthColors.webHomeLine),
            enabledBorder: bordure(AuthColors.webHomeLine),
            focusedBorder: bordure(AuthColors.webHomeBrown, width: 1.5),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.webHomeBackground,
      // Même style d'en-tête que HomeShell (fond blanc, trait en bas)
      appBar: AppBar(
        backgroundColor: AuthColors.bgWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AuthColors.webHomeBrown,
        shape: const Border(bottom: BorderSide(color: AuthColors.webHomeLine)),
        title: const Text(
          'Ajouter un poste',
          style: TextStyle(
            color: AuthColors.webHomeInk,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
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
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _champ(
                      'Titre',
                      _titreController,
                      'Ex : Développeur Back-End',
                    ),
                    _champ(
                      'Description',
                      _descriptionController,
                      'Décrivez le poste',
                      lignes: 5,
                    ),
                    _champ(
                      'Compétences recherchées',
                      _competencesController,
                      'Ex : Java, Spring, SQL',
                    ),
                    if (_message.isNotEmpty)
                      ProfileStatusMessage(message: _message, isSuccess: false),
                    const SizedBox(height: 22),
                    // Désactivé pendant l'envoi (pas de double envoi)
                    AuthButton(
                      label: 'Ajouter le poste',
                      loadingLabel: 'Envoi en cours...',
                      isLoading: _chargement,
                      webStyle: true,
                      onPressed: _ajouterOffre,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
