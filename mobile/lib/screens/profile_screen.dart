import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/languages.dart';
import '../config/profile_colors.dart';
import '../config/skills.dart';
import '../models/developer_profile.dart';
import '../providers/profile_provider.dart';
import '../services/developer_skills_service.dart';
import '../services/profile_service.dart';
import '../utils/language_validators.dart';
import '../utils/profile_validators.dart';
import '../utils/skill_validators.dart';
import '../widgets/profile_action_buttons.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_form_field.dart';
import '../widgets/profile_status_message.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _bioController = TextEditingController();
  final _skillController = TextEditingController();
  final _skillsService = DeveloperSkillsService();
  List<String> _selectedLanguages = [];
  List<String> _skills = [];
  bool _isSavingLanguages = false;
  bool _isLoadingSkills = true;
  bool _isSavingSkills = false;
  String? _languagesMessage;
  bool _languagesMessageIsSuccess = false;
  String? _skillValidationMessage;
  String? _skillsMessage;
  bool _skillsMessageIsSuccess = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ProfileProvider>();
      await Future.wait<void>([provider.loadProfile(), _loadSkills()]);
      if (mounted && provider.hasLoaded) {
        _syncControllers(provider.profile);
        setState(() {
          _selectedLanguages = List.of(provider.profile.languages);
        });
      }
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _titleController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  Future<void> _loadSkills() async {
    try {
      final skills = await _skillsService.getSkills();
      if (mounted) {
        setState(() {
          _skills = skills;
          _skillsMessage = null;
        });
      }
    } on SkillsApiException {
      if (mounted) {
        setState(() {
          _skillsMessage = 'Erreur lors du chargement';
          _skillsMessageIsSuccess = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingSkills = false);
      }
    }
  }

  void _syncControllers(DeveloperProfile profile) {
    _setControllerText(_firstNameController, profile.firstName);
    _setControllerText(_lastNameController, profile.lastName);
    _setControllerText(_titleController, profile.title);
    _setControllerText(_locationController, profile.location);
    _setControllerText(_bioController, profile.bio);
  }

  void _setControllerText(TextEditingController controller, String value) {
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  Future<void> _save(ProfileProvider provider) async {
    await provider.saveProfile();
    if (mounted && provider.messageIsSuccess == true) {
      _syncControllers(provider.profile);
    }
  }

  Future<void> _saveLanguages(ProfileProvider provider) async {
    final validationError = validateMainLanguages(_selectedLanguages);
    if (validationError != null) {
      setState(() {
        _languagesMessage = validationError;
        _languagesMessageIsSuccess = false;
      });
      return;
    }

    final languagesToSave = List<String>.of(_selectedLanguages);
    setState(() {
      _isSavingLanguages = true;
      _languagesMessage = null;
    });

    try {
      await provider.saveLanguages(languagesToSave);
      if (mounted) {
        setState(() {
          _languagesMessage = 'Langages enregistrés avec succès.';
          _languagesMessageIsSuccess = true;
        });
      }
    } on ProfileApiException catch (error) {
      if (mounted) {
        setState(() {
          _languagesMessage = error.message;
          _languagesMessageIsSuccess = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingLanguages = false);
      }
    }
  }

  void _toggleLanguage(String language) {
    setState(() {
      if (_selectedLanguages.contains(language)) {
        _selectedLanguages = _selectedLanguages
            .where((selected) => selected != language)
            .toList();
      } else if (_selectedLanguages.length < maxMainLanguages) {
        _selectedLanguages = [..._selectedLanguages, language];
      }
      _languagesMessage = null;
    });
  }

  void _addSkill({String? value}) {
    final normalizedSkill = normalizeSkill(value ?? _skillController.text);
    final validationError = validateNewSkill(normalizedSkill, _skills);
    if (validationError != null) {
      setState(() => _skillValidationMessage = validationError);
      return;
    }

    setState(() {
      _skills = [..._skills, normalizedSkill];
      _skillController.clear();
      _skillValidationMessage = null;
    });
  }

  void _removeSkill(String skill) {
    setState(() {
      _skills = _skills.where((current) => current != skill).toList();
    });
  }

  void _onSkillInputChanged(String value) {
    setState(() => _skillValidationMessage = null);
  }

  Future<void> _saveSkills() async {
    final skillsToSave = List<String>.of(_skills);
    setState(() {
      _isSavingSkills = true;
      _skillsMessage = null;
    });

    try {
      await _skillsService.saveSkills(skillsToSave);
      if (mounted) {
        setState(() {
          _skillsMessage = 'Compétences enregistrées';
          _skillsMessageIsSuccess = true;
        });
      }
    } on SkillsApiException {
      if (mounted) {
        setState(() {
          _skillsMessage = "Erreur lors de l'enregistrement";
          _skillsMessageIsSuccess = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingSkills = false);
      }
    }
  }

  void _cancel(ProfileProvider provider) {
    provider.cancelChanges();
    _syncControllers(provider.profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.pageBackground,
      body: SafeArea(
        child: Consumer<ProfileProvider>(
          builder: (context, provider, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth = constraints.maxWidth < 860
                    ? constraints.maxWidth
                    : 860.0;
                final isWide = contentWidth >= 640;
                final cardPadding = EdgeInsets.all(isWide ? 32 : 20);

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: SizedBox(
                      width: contentWidth,
                      child: ListView(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 24 : 16,
                          vertical: isWide ? 40 : 24,
                        ),
                        children: [
                          _buildHeader(cardPadding),
                          const SizedBox(height: 24),
                          if (provider.isLoading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'Chargement du profil...',
                                  style: TextStyle(color: ProfileColors.muted),
                                ),
                              ),
                            )
                          else if (provider.loadError != null)
                            ProfileStatusMessage(
                              message: provider.loadError!,
                              isSuccess: false,
                            )
                          else
                            _buildForm(provider, isWide, cardPadding),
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

  Widget _buildHeader(EdgeInsetsGeometry padding) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ProfileColors.white,
        border: Border.all(color: ProfileColors.cardBorder),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF134A33).withValues(alpha: 0.08),
            blurRadius: 35,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'DevOnDeck',
            style: TextStyle(
              color: ProfileColors.green,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mon profil développeur',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ProfileColors.heading,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mettez à jour vos informations et votre expertise.',
            textAlign: TextAlign.center,
            style: TextStyle(color: ProfileColors.muted, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(
    ProfileProvider provider,
    bool isWide,
    EdgeInsetsGeometry cardPadding,
  ) {
    return Column(
      children: [
        ProfileCard(
          title: 'Informations personnelles',
          padding: cardPadding,
          child: Column(
            children: [
              _buildFieldRow(
                isWide,
                _field(
                  'Prénom',
                  'firstName',
                  _firstNameController,
                  firstNameMaxLength,
                  provider,
                ),
                _field(
                  'Nom',
                  'lastName',
                  _lastNameController,
                  lastNameMaxLength,
                  provider,
                ),
              ),
              const SizedBox(height: 18),
              _buildFieldRow(
                isWide,
                _field(
                  'Titre professionnel',
                  'title',
                  _titleController,
                  titleMaxLength,
                  provider,
                ),
                _field(
                  'Localisation',
                  'location',
                  _locationController,
                  locationMaxLength,
                  provider,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ProfileCard(
          title: 'Biographie',
          padding: cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfileFormField(
                label: 'Bio',
                controller: _bioController,
                maxLength: bioMaxLength,
                multiline: true,
                error: provider.errors['bio'],
                onChanged: (value) => provider.updateField('bio', value),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_bioController.text.length} / $bioMaxLength',
                  style: const TextStyle(color: ProfileColors.muted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildLanguagesCard(provider, isWide, cardPadding),
        const SizedBox(height: 24),
        _buildSkillsCard(cardPadding),
        const SizedBox(height: 24),
        ProfileActionButtons(
          isWide: isWide,
          canSave: provider.isDirty,
          isSaving: provider.isSaving,
          onSave: () => _save(provider),
          onCancel: () => _cancel(provider),
        ),
        if (provider.message case final message?)
          ProfileStatusMessage(
            message: message,
            isSuccess: provider.messageIsSuccess == true,
          ),
      ],
    );
  }

  Widget _buildLanguagesCard(
    ProfileProvider provider,
    bool isWide,
    EdgeInsetsGeometry cardPadding,
  ) {
    final limitReached = _selectedLanguages.length >= maxMainLanguages;

    return ProfileCard(
      title: 'Mes $maxMainLanguages langages principaux',
      padding: cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${_selectedLanguages.length} / $maxMainLanguages sélectionnés',
              style: const TextStyle(color: ProfileColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final language in availableLanguages)
                _buildLanguageChip(
                  language,
                  isSelected: _selectedLanguages.contains(language),
                  isDisabled:
                      limitReached && !_selectedLanguages.contains(language),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _buildLanguagesSaveButton(provider, isWide),
          if (_languagesMessage case final message?)
            ProfileStatusMessage(
              message: message,
              isSuccess: _languagesMessageIsSuccess,
            ),
        ],
      ),
    );
  }

  Widget _buildLanguagesSaveButton(ProfileProvider provider, bool isWide) {
    final opacity = _isSavingLanguages ? 0.5 : 1.0;

    return Align(
      alignment: isWide ? Alignment.centerRight : Alignment.centerLeft,
      child: SizedBox(
        width: isWide ? 280 : double.infinity,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isSavingLanguages ? null : () => _saveLanguages(provider),
            borderRadius: BorderRadius.circular(14),
            child: Ink(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    ProfileColors.green.withValues(alpha: opacity),
                    ProfileColors.greenEnd.withValues(alpha: opacity),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: _isSavingLanguages
                    ? null
                    : [
                        BoxShadow(
                          color: ProfileColors.green.withValues(alpha: 0.16),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Text(
                _isSavingLanguages
                    ? 'Enregistrement…'
                    : 'Enregistrer la sélection',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: ProfileColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageChip(
    String language, {
    required bool isSelected,
    required bool isDisabled,
  }) {
    final button = OutlinedButton(
      onPressed: isDisabled ? null : () => _toggleLanguage(language),
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected
            ? ProfileColors.languageSelectedBackground
            : ProfileColors.languageBackground,
        foregroundColor: isSelected ? ProfileColors.green : ProfileColors.text,
        side: BorderSide(
          color: isSelected ? ProfileColors.green : ProfileColors.inputBorder,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      child: Text(language),
    );

    return isDisabled ? Opacity(opacity: 0.55, child: button) : button;
  }

  Widget _buildSkillsCard(EdgeInsetsGeometry cardPadding) {
    return ProfileCard(
      title: 'Frameworks et bibliothèques',
      padding: cardPadding,
      child: _isLoadingSkills
          ? const Text(
              'Chargement...',
              style: TextStyle(color: ProfileColors.muted),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileFormField(
                  label: 'Ajouter une compétence',
                  controller: _skillController,
                  maxLength: maxSkillLength,
                  hintText: 'Exemple : React',
                  error: _skillValidationMessage,
                  onChanged: _onSkillInputChanged,
                  onSubmitted: (_) => _addSkill(),
                ),
                const SizedBox(height: 12),
                _buildSkillsActionButton(
                  label: 'Ajouter',
                  onPressed: _addSkill,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Suggestions',
                  style: TextStyle(
                    color: ProfileColors.inputLabel,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final skill in predefinedSkills)
                      ActionChip(
                        label: Text(skill),
                        onPressed: () => _addSkill(value: skill),
                        backgroundColor: ProfileColors.inputBackground,
                        side: const BorderSide(
                          color: ProfileColors.inputBorder,
                        ),
                        shape: const StadiumBorder(),
                        labelStyle: const TextStyle(color: ProfileColors.text),
                      ),
                  ],
                ),
                if (_skills.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Text(
                      'Aucune compétence ajoutée',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ProfileColors.muted),
                    ),
                  )
                else ...[
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final skill in _skills)
                        InputChip(
                          label: Text(skill),
                          onDeleted: () => _removeSkill(skill),
                          deleteIcon: const Text(
                            '×',
                            style: TextStyle(
                              color: ProfileColors.green,
                              fontSize: 18,
                            ),
                          ),
                          backgroundColor: ProfileColors.skillBackground,
                          side: const BorderSide(
                            color: ProfileColors.skillBorder,
                          ),
                          shape: const StadiumBorder(),
                          labelStyle: const TextStyle(
                            color: ProfileColors.text,
                            fontWeight: FontWeight.w600,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                _buildSkillsActionButton(
                  label: _isSavingSkills ? 'Enregistrement...' : 'Enregistrer',
                  onPressed: _saveSkills,
                  isDisabled: _isSavingSkills,
                ),
                if (_skillsMessage case final message?)
                  ProfileStatusMessage(
                    message: message,
                    isSuccess: _skillsMessageIsSuccess,
                  ),
              ],
            ),
    );
  }

  Widget _buildSkillsActionButton({
    required String label,
    required VoidCallback onPressed,
    bool isDisabled = false,
  }) {
    final opacity = isDisabled ? 0.65 : 1.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isDisabled ? null : onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                ProfileColors.green.withValues(alpha: opacity),
                ProfileColors.greenEnd.withValues(alpha: opacity),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ProfileColors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    String name,
    TextEditingController controller,
    int maxLength,
    ProfileProvider provider,
  ) {
    return ProfileFormField(
      label: label,
      controller: controller,
      maxLength: maxLength,
      error: provider.errors[name],
      onChanged: (value) => provider.updateField(name, value),
    );
  }

  Widget _buildFieldRow(bool isWide, Widget first, Widget second) {
    if (!isWide) {
      return Column(children: [first, const SizedBox(height: 18), second]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 18),
        Expanded(child: second),
      ],
    );
  }
}
