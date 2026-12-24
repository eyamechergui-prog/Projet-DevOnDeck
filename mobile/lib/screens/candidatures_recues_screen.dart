import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../models/candidature_recue.dart';
import '../providers/message_provider.dart';
import '../services/candidature_service.dart';
import '../services/message_service.dart';
import '../widgets/candidature_recue_card.dart';
import '../widgets/contact_developer_sheet.dart';
import '../widgets/profile_status_message.dart';

/// Candidatures reçues par l'organisation : liste des développeurs ayant
/// postulé à ses offres. Même structure et même thème (AuthColors) que
/// MesOffresScreen / DeveloperDirectoryScreen.
class CandidaturesRecuesScreen extends StatefulWidget {
  const CandidaturesRecuesScreen({this.offreId, this.offreTitre, super.key});

  /// Si fourni : uniquement les candidatures de cette offre.
  final int? offreId;
  final String? offreTitre;

  @override
  State<CandidaturesRecuesScreen> createState() =>
      _CandidaturesRecuesScreenState();
}

class _CandidaturesRecuesScreenState extends State<CandidaturesRecuesScreen> {
  final CandidatureService _candidatureService = CandidatureService();
  final MessageProvider _messageProvider = MessageProvider(MessageService());

  List<CandidatureRecue> _candidatures = [];
  bool _chargement = true;
  String _erreur = '';

  @override
  void initState() {
    super.initState();
    _chargerCandidatures();
  }

  @override
  void dispose() {
    _candidatureService.dispose();
    _messageProvider.dispose();
    super.dispose();
  }

  Future<void> _chargerCandidatures() async {
    setState(() {
      _chargement = true;
      _erreur = '';
    });

    try {
      final candidatures = widget.offreId != null
          ? await _candidatureService.getCandidaturesOffre(widget.offreId!)
          : await _candidatureService.getCandidaturesRecues();
      if (!mounted) return;
      setState(() => _candidatures = candidatures);
    } on CandidatureApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _candidatures = [];
        _erreur = e.message;
      });
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  Future<void> _contacter(CandidatureRecue candidature) {
    return showContactDeveloperSheet(
      context,
      provider: _messageProvider,
      developerId: candidature.developerId,
      developerName: candidature.fullName,
    );
  }

  Widget _entete() {
    final offreTitre = widget.offreTitre?.trim() ?? '';
    final sousTitre = offreTitre.isNotEmpty
        ? 'Candidatures reçues pour l\'offre « $offreTitre ».'
        : 'Retrouvez les développeurs qui ont postulé à vos offres et '
              'contactez-les directement.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
          const Text(
            'Candidatures reçues',
            style: TextStyle(
              color: AuthColors.webHomeInk,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sousTitre,
            style: const TextStyle(
              color: AuthColors.webHomeMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AuthColors.webHomeCream,
              border: Border.all(color: AuthColors.webHomeLine),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              _chargement
                  ? 'Chargement...'
                  : '${_candidatures.length} candidature(s)',
              style: const TextStyle(
                color: AuthColors.webHomeBrown,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.webHomeBackground,
      appBar: AppBar(
        backgroundColor: AuthColors.bgWhite,
        foregroundColor: AuthColors.webHomeBrown,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(bottom: BorderSide(color: AuthColors.webHomeLine)),
        title: const Text(
          'Candidatures reçues',
          style: TextStyle(
            color: AuthColors.webHomeInk,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _chargerCandidatures,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
            color: AuthColors.webHomeBrown,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: RefreshIndicator(
              color: AuthColors.webHomeBrown,
              onRefresh: _chargerCandidatures,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _entete(),
                  const SizedBox(height: 20),

                  if (_chargement)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          'Chargement des candidatures...',
                          style: TextStyle(color: AuthColors.webHomeMuted),
                        ),
                      ),
                    ),

                  if (!_chargement && _erreur.isNotEmpty) ...[
                    ProfileStatusMessage(
                      message: _erreur,
                      isSuccess: false,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        onPressed: _chargerCandidatures,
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

                  if (!_chargement &&
                      _erreur.isEmpty &&
                      _candidatures.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AuthColors.webHomeWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AuthColors.webHomeLine),
                      ),
                      child: const Text(
                        'Aucune candidature reçue pour le moment.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AuthColors.webHomeMuted),
                      ),
                    ),

                  if (!_chargement && _erreur.isEmpty)
                    ..._candidatures.map(
                      (candidature) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: CandidatureRecueCard(
                          candidature: candidature,
                          onContact: () => _contacter(candidature),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
