import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/auth_colors.dart';
import '../config/developer_profile_colors.dart';
import '../models/developer_profile.dart';
import '../models/organization_profile.dart';
import '../models/offre.dart';
import '../models/offre_developpeur.dart';
import '../models/candidature_recue.dart';
import '../providers/message_provider.dart';
import '../services/candidature_service.dart';
import '../services/message_service.dart';
import '../services/offre_developpeur_service.dart';
import '../services/offre_service.dart';
import '../services/organization_profile_service.dart';
import '../services/profile_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.isDeveloper,
    required this.sessionEmail,
    required this.onOpenProfile,
    required this.onOpenOffers,
    required this.onOpenMessages,
    required this.onOpenDirectory,
    required this.onOpenSearch,
    required this.onOpenCandidatures,
    super.key,
  });

  final bool isDeveloper;
  final String sessionEmail;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenOffers;
  final VoidCallback onOpenMessages;
  final VoidCallback onOpenDirectory;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenCandidatures;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;
  String _error = '';
  DeveloperProfile? _developerProfile;
  OrganizationProfile? _organizationProfile;
  List<OffreDeveloppeur> _developerOffers = const [];
  List<Offre> _organizationOffers = const [];
  List<CandidatureRecue> _candidatures = const [];
  int _sentMessageCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      if (widget.isDeveloper) {
        final profile = await ProfileService().getProfile();
        final offers = await OffreDeveloppeurService().getOffresDisponibles();
        if (!mounted) return;
        setState(() {
          _developerProfile = profile;
          _developerOffers = offers;
        });
      } else {
        final organization = await OrganizationProfileService().getProfile();
        final offers = await OffreService().getMesOffres();
        final candidatures = await CandidatureService().getCandidaturesRecues();
        final messages = await MessageService().getSentMessages();
        if (!mounted) return;
        setState(() {
          _organizationProfile = organization;
          _organizationOffers = offers;
          _candidatures = candidatures;
          _sentMessageCount = messages.length;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Certaines données du tableau de bord n’ont pas pu être chargées.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _stat(String label, int value) {
    final accent = widget.isDeveloper
        ? DeveloperProfileColors.accent
        : AuthColors.webHomeBrown;
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 92),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: widget.isDeveloper
                ? DeveloperProfileColors.cardBorder
                : AuthColors.webHomeLine,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: accent)),
            Text('$value', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: accent)),
          ],
        ),
      ),
    );
  }

  Widget _panel(String title, String action, VoidCallback onAction, Widget child) {
    final accent = widget.isDeveloper
        ? DeveloperProfileColors.accent
        : AuthColors.webHomeBrown;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: widget.isDeveloper
              ? DeveloperProfileColors.cardBorder
              : AuthColors.webHomeLine,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              TextButton(onPressed: onAction, child: Text(action, style: TextStyle(color: accent))),
            ],
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<MessageProvider>().unreadCount;
    final applications = widget.isDeveloper
        ? _developerOffers.where((offer) => offer.dejaPostule).length
        : _candidatures.length;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.isDeveloper ? 'Tableau de bord développeur' : 'Tableau de bord organisation',
            style: TextStyle(
              color: widget.isDeveloper
                  ? DeveloperProfileColors.heading
                  : AuthColors.webHomeBrown,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(widget.sessionEmail),
          const SizedBox(height: 18),
          if (_error.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7F2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFD7B7A2)),
              ),
              child: Text(_error),
            ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            Row(
              children: [
                _stat(widget.isDeveloper ? 'Candidatures envoyées' : 'Offres publiées',
                    widget.isDeveloper ? applications : _organizationOffers.length),
                const SizedBox(width: 8),
                _stat(widget.isDeveloper ? 'Offres disponibles' : 'Candidatures reçues',
                    widget.isDeveloper ? _developerOffers.length : applications),
                const SizedBox(width: 8),
                _stat(
                  widget.isDeveloper ? 'Messages non lus' : 'Messages envoyés',
                  widget.isDeveloper ? unread : _sentMessageCount,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (widget.isDeveloper) ...[
              _panel(
                'Mon profil',
                'Modifier',
                widget.onOpenProfile,
                Text(
                  _developerProfile?.title.isNotEmpty == true
                      ? _developerProfile!.title
                      : 'Complétez votre profil',
                  style: const TextStyle(height: 1.5),
                ),
              ),
              const SizedBox(height: 14),
              _panel(
                'Mes candidatures',
                'Voir les offres',
                widget.onOpenOffers,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final offer in _developerOffers.where((item) => item.dejaPostule).take(4))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('${offer.titre} — ${offer.organisation}',
                            style: const TextStyle(fontSize: 13)),
                      ),
                    if (_developerOffers.where((item) => item.dejaPostule).isEmpty)
                      const Text('Aucune candidature envoyée pour le moment.',
                          style: TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
            ] else ...[
              _panel(
                'Profil organisation',
                'Gérer',
                widget.onOpenProfile,
                Text(
                  _organizationProfile?.organizationName.isNotEmpty == true
                      ? _organizationProfile!.organizationName
                      : 'Complétez le profil de votre organisation',
                ),
              ),
              const SizedBox(height: 14),
              _panel(
                'Candidatures reçues',
                'Voir tout',
                widget.onOpenCandidatures,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final candidature in _candidatures.take(4))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '${candidature.fullName} — ${candidature.offreTitre}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    if (_candidatures.isEmpty)
                      const Text('Aucune candidature reçue pour le moment.',
                          style: TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _panel('Accès rapides', 'Messagerie', widget.onOpenMessages,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(onPressed: widget.onOpenDirectory, child: const Text('Développeurs')),
                    OutlinedButton(onPressed: widget.onOpenSearch, child: const Text('Recherche')),
                    OutlinedButton(onPressed: widget.onOpenOffers, child: const Text('Mes offres')),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            _panel(
              'Messagerie',
              'Ouvrir',
              widget.onOpenMessages,
              Text(widget.isDeveloper
                  ? '$unread message(s) non lu(s)'
                  : 'Consultez vos échanges avec les développeurs'),
            ),
          ],
        ],
      ),
    );
  }
}
