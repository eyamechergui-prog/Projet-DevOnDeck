// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/auth_colors.dart';
import '../providers/developer_search_provider.dart';
import '../providers/message_provider.dart';
import '../widgets/contact_developer_sheet.dart';
import '../widgets/developer_search_result_card.dart';
import '../widgets/profile_status_message.dart';

class DeveloperSearchScreen extends StatefulWidget {
  const DeveloperSearchScreen({this.onOpenDirectory, super.key});

  final VoidCallback? onOpenDirectory;

  @override
  State<DeveloperSearchScreen> createState() => _DeveloperSearchScreenState();
}

class _DeveloperSearchScreenState extends State<DeveloperSearchScreen> {
  static const List<String> _experienceLevels = [
    'Junior (0 - 2 ans)',
    'Confirmé (2 - 5 ans)',
    'Senior (5 - 8 ans)',
    'Lead / Architecte (8+ ans)',
    'Étudiant / Stagiaire',
  ];

  static const List<String> _availabilities = [
    'Immédiate',
    'Sous 15 jours',
    'Sous 1 mois',
    'Sous 3 mois',
    "À l'écoute d'opportunités",
  ];

  final _skillController = TextEditingController();
  final _queryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeveloperSearchProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _skillController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _submitSkill(DeveloperSearchProvider provider) async {
    final text = _skillController.text.trim();
    if (text.isEmpty) return;
    _skillController.clear();
    await provider.addSkillsFromText(text);
  }

  Future<void> _reset(DeveloperSearchProvider provider) async {
    _skillController.clear();
    _queryController.clear();
    await provider.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.webHomeBackground,
      body: SafeArea(
        child: Consumer<DeveloperSearchProvider>(
          builder: (context, provider, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth = constraints.maxWidth < 860
                    ? constraints.maxWidth
                    : 860.0;
                final isWide = contentWidth >= 640;
                final cardPadding = EdgeInsets.all(isWide ? 28 : 20);

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: SizedBox(
                      width: contentWidth,
                      child: ListView(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 24 : 16,
                          vertical: isWide ? 32 : 20,
                        ),
                        children: [
                          _buildFilterCard(provider, cardPadding, isWide),
                          const SizedBox(height: 20),
                          if (provider.errorMessage != null)
                            ProfileStatusMessage(
                              message: provider.errorMessage!,
                              isSuccess: false,
                            )
                          else if (provider.isLoading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 28),
                              child: Center(
                                child: Text(
                                  'Filtrage des profils développeurs en cours...',
                                  style: TextStyle(color: AuthColors.webHomeMuted),
                                ),
                              ),
                            )
                          else if (provider.results.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AuthColors.bgWhite,
                                border: Border.all(
                                  color: AuthColors.webHomeLine,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Aucun profil ne correspond aux compétences et filtres sélectionnés.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AuthColors.webHomeMuted),
                              ),
                            )
                          else
                            ...provider.results.map(
                              (developer) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: DeveloperSearchResultCard(
                                  developer: developer,
                                  onContact: () => showContactDeveloperSheet(
                                    context,
                                    provider: context.read<MessageProvider>(),
                                    developerId: developer.developerId,
                                    developerName: developer.fullName,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterCard(
    DeveloperSearchProvider provider,
    EdgeInsetsGeometry padding,
    bool isWide,
  ) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AuthColors.webHomeWhite,
        border: Border.all(color: AuthColors.webHomeLine),
        borderRadius: BorderRadius.circular(12),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'DevOnDeck',
                style: TextStyle(
                  color: AuthColors.webHomeBrown,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              if (widget.onOpenDirectory != null)
                TextButton(
                  onPressed: widget.onOpenDirectory,
                  style: TextButton.styleFrom(
                    foregroundColor: AuthColors.webHomeBrown,
                  ),
                  child: const Text(
                    'Voir tous les développeurs →',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Recherche par compétences',
            style: TextStyle(
              color: AuthColors.webHomeInk,
              fontSize: isWide ? 28 : 23,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Sélectionnez une ou plusieurs compétences et affinez vos filtres pour trouver les profils adaptés.',
            style: TextStyle(color: AuthColors.webHomeMuted, height: 1.5),
          ),
          const SizedBox(height: 20),
          const Text(
            'Compétences recherchées',
            style: TextStyle(
              color: AuthColors.webHomeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _skillController,
                  onSubmitted: (_) => _submitSkill(provider),
                  decoration: _inputDecoration('Ex: Flutter, Java, React...'),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AuthColors.webHomeBrown,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: () => _submitSkill(provider),
                child: const Text(
                  'Ajouter',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (provider.selectedSkills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: provider.selectedSkills
                  .map(
                    (skill) => InputChip(
                      label: Text(
                        skill,
                        style: const TextStyle(
                          color: AuthColors.bgWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: AuthColors.webHomeBrown,
                      deleteIconColor: AuthColors.bgWhite,
                      onDeleted: () => provider.removeSkill(skill),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: const BorderSide(color: AuthColors.webHomeBrown),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (provider.suggestions.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Compétences disponibles :',
              style: TextStyle(
                color: AuthColors.webHomeMuted,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: provider.suggestions.map((skill) {
                final isSelected = provider.selectedSkills.any(
                  (s) => s.toLowerCase() == skill.toLowerCase(),
                );
                return FilterChip(
                  label: Text(isSelected ? '✓ $skill' : '+ $skill'),
                  selected: isSelected,
                  selectedColor: AuthColors.webHomeCream,
                  checkmarkColor: AuthColors.webHomeBrown,
                  showCheckmark: false,
                  backgroundColor: AuthColors.webHomeWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                    side: BorderSide(
                      color: isSelected
                          ? AuthColors.webHomeBrown
                          : AuthColors.webHomeLine,
                    ),
                  ),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AuthColors.webHomeBrown
                        : AuthColors.webHomeInk,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) => provider.toggleSkill(skill),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 16),
          _responsivePair(
            isWide,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mot-clé (nom, titre, ville)',
                  style: TextStyle(
                    color: AuthColors.webHomeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _queryController,
                  onChanged: (value) => provider.setQuery(value),
                  decoration: _inputDecoration('Ex: Full-Stack, Tunis...'),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mode de filtrage',
                  style: TextStyle(
                    color: AuthColors.webHomeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey('matchMode-${provider.matchMode}'),
                  initialValue: provider.matchMode,
                  isExpanded: true,
                  decoration: _inputDecoration(''),
                  items: const [
                    DropdownMenuItem(
                      value: 'ALL',
                      child: Text(
                        'Toutes les compétences (ET)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'ANY',
                      child: Text(
                        'Au moins une compétence (OU)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      provider.setMatchMode(value);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _responsivePair(
            isWide,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Niveau d'expérience",
                  style: TextStyle(
                    color: AuthColors.webHomeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey('exp-${provider.experienceLevel}'),
                  initialValue: provider.experienceLevel,
                  isExpanded: true,
                  decoration: _inputDecoration(''),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text(
                        'Tous les niveaux',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ..._experienceLevels.map(
                      (level) => DropdownMenuItem(
                        value: level,
                        child: Text(level, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (value) => provider.setExperienceLevel(value ?? ''),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Disponibilité',
                  style: TextStyle(
                    color: AuthColors.webHomeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey('avail-${provider.availability}'),
                  initialValue: provider.availability,
                  isExpanded: true,
                  decoration: _inputDecoration(''),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text(
                        'Toutes les disponibilités',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ..._availabilities.map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (value) => provider.setAvailability(value ?? ''),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, color: AuthColors.webHomeLineSoft),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                provider.isLoading
                    ? 'Recherche en cours...'
                    : '${provider.results.length} profil(s) trouvé(s)',
                style: const TextStyle(
                  color: AuthColors.webHomeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AuthColors.webHomeBrown,
                  side: const BorderSide(color: AuthColors.webHomeLine),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () => _reset(provider),
                child: const Text('Réinitialiser'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _responsivePair(bool isWide, Widget first, Widget second) {
    if (!isWide) {
      return Column(children: [first, const SizedBox(height: 14), second]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 14),
        Expanded(child: second),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AuthColors.webHomeMuted, fontSize: 14),
      filled: true,
      fillColor: AuthColors.webHomeWhite,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AuthColors.webHomeLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AuthColors.webHomeBrown, width: 1.5),
      ),
    );
  }
}
