import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../config/register_options.dart';
import '../models/selected_file.dart';
import '../services/auth_service.dart';
import '../utils/auth_validators.dart';
import '../utils/file_picking.dart';
import 'auth_button.dart';
import 'auth_dropdown_field.dart';
import 'auth_file_field.dart';
import 'auth_message_box.dart';
import 'auth_text_field.dart';
import 'register_section.dart';

/// Formulaire d'inscription développeur (US-20).
/// Mêmes champs et mêmes règles que DeveloperRegisterForm.jsx.
class DeveloperRegisterForm extends StatefulWidget {
  const DeveloperRegisterForm({
    required this.isLoading,
    required this.onSubmit,
    super.key,
  });

  final bool isLoading;

  /// Envoie l'inscription (fonction fournie par RegisterScreen).
  final Future<void> Function(
    Map<String, String> fields,
    SelectedFile? avatar,
    SelectedFile? resume,
  )
  onSubmit;

  @override
  State<DeveloperRegisterForm> createState() => _DeveloperRegisterFormState();
}

class _DeveloperRegisterFormState extends State<DeveloperRegisterForm> {
  /// Champs texte du formulaire (un contrôleur par champ).
  static const List<String> _textFields = [
    'email',
    'firstName',
    'lastName',
    'password',
    'confirmPassword',
    'phone',
    'location',
    'headline',
    'yearsOfExperience',
    'githubUrl',
    'linkedinUrl',
    'portfolioUrl',
    'bio',
  ];

  final Map<String, TextEditingController> _controllers = {
    for (final name in _textFields) name: TextEditingController(),
  };
  final _skillController = TextEditingController();

  // Valeurs des listes déroulantes.
  String _country = 'Tunisie';
  String _experienceLevel = '';
  String _availability = '';

  List<String> _skills = [];
  SelectedFile? _avatar;
  SelectedFile? _resume;
  bool _acceptTerms = false;
  bool _showPasswords = false;

  Map<String, String> _errors = {};
  String? _formError;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _skillController.dispose();
    super.dispose();
  }

  String _text(String name) => _controllers[name]!.text;

  /// Efface l'erreur d'un champ quand l'utilisateur le modifie.
  void _clearError(String field) {
    if (_errors.containsKey(field) || _formError != null) {
      setState(() {
        _errors = {..._errors}..remove(field);
        _formError = null;
      });
    }
  }

  void _addSkills() {
    if (_skillController.text.trim().isEmpty) return;
    setState(() {
      _skills = mergeSkills(_skills, _skillController.text);
      _skillController.clear();
      _errors = {..._errors}..remove('skills');
    });
  }

  Future<void> _chooseFile({
    required List<String> extensions,
    required String errorKey,
    required void Function(SelectedFile? file) save,
    required bool Function(SelectedFile? file) isValid,
    required String invalidMessage,
  }) async {
    try {
      final file = await pickFile(allowedExtensions: extensions);
      if (file == null) return; // l'utilisateur a annulé
      if (!mounted) return;

      setState(() {
        if (isValid(file)) {
          save(file);
          _errors = {..._errors}..remove(errorKey);
        } else {
          save(null);
          _errors = {..._errors, errorKey: invalidMessage};
        }
      });
    } on FilePickingException catch (error) {
      if (!mounted) return;
      setState(() => _errors = {..._errors, errorKey: error.message});
    }
  }

  Future<void> _submit() async {
    if (widget.isLoading) return;
    FocusScope.of(context).unfocus();

    // Prend en compte une compétence tapée mais pas encore ajoutée.
    final skills = mergeSkills(_skills, _skillController.text);

    final values = {
      for (final name in _textFields) name: _text(name).trim(),
      'country': _country,
      'experienceLevel': _experienceLevel,
      'availability': _availability,
    };
    // Les mots de passe ne sont pas "trimés".
    values['password'] = _text('password');
    values['confirmPassword'] = _text('confirmPassword');

    final errors = validateDeveloperRegistration(
      values: values,
      skills: skills,
      avatar: _avatar,
      resume: _resume,
      acceptTerms: _acceptTerms,
    );

    setState(() {
      _skills = skills;
      _skillController.clear();
      _errors = errors;
      _formError = errors.isEmpty
          ? null
          : 'Veuillez corriger les champs signalés avant de valider.';
    });
    if (errors.isNotEmpty) return;

    // Champs envoyés au backend (noms de DeveloperRegisterRequest).
    final fields = <String, String>{
      'email': values['email']!,
      'firstName': values['firstName']!,
      'lastName': values['lastName']!,
      'password': values['password']!,
      'confirmPassword': values['confirmPassword']!,
      'phone': values['phone']!,
      'country': _country,
      'location': values['location']!,
      'headline': values['headline']!,
      'experienceLevel': _experienceLevel,
      'skills': skills.join(','),
      'githubUrl': values['githubUrl']!,
      'linkedinUrl': values['linkedinUrl']!,
      'portfolioUrl': values['portfolioUrl']!,
      'availability': _availability,
      'bio': values['bio']!,
      'acceptTerms': _acceptTerms.toString(),
    };
    if (values['yearsOfExperience']!.isNotEmpty) {
      fields['yearsOfExperience'] = values['yearsOfExperience']!;
    }

    try {
      await widget.onSubmit(fields, _avatar, _resume);
    } on AuthApiException catch (error) {
      if (mounted) setState(() => _formError = error.message);
    }
  }

  AuthTextField _field(
    String name,
    String label, {
    String? hint,
    bool isRequired = false,
    bool password = false,
    bool multiline = false,
    int? maxLength,
    TextInputType? keyboardType,
  }) {
    return AuthTextField(
      label: label,
      hint: hint,
      controller: _controllers[name]!,
      error: _errors[name],
      isRequired: isRequired,
      compact: true,
      enabled: !widget.isLoading,
      obscureText: password && !_showPasswords,
      multiline: multiline,
      maxLength: maxLength,
      keyboardType: keyboardType,
      onChanged: (_) => _clearError(name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegisterSection(
          title: 'Identité & Accès',
          children: [
            _field(
              'email',
              'Email',
              hint: 'prenom.nom@email.com',
              isRequired: true,
              keyboardType: TextInputType.emailAddress,
            ),
            _field(
              'firstName',
              'Prénom',
              hint: 'Oussema',
              isRequired: true,
              maxLength: 50,
            ),
            _field(
              'lastName',
              'Nom',
              hint: 'Rouahi',
              isRequired: true,
              maxLength: 50,
            ),
            _field(
              'password',
              'Mot de passe',
              hint: 'Minimum 8 caractères',
              isRequired: true,
              password: true,
            ),
            _field(
              'confirmPassword',
              'Confirmer le mot de passe',
              hint: 'Confirmez le mot de passe',
              isRequired: true,
              password: true,
            ),
            ShowPasswordToggle(
              value: _showPasswords,
              enabled: enabled,
              onChanged: (value) => setState(() => _showPasswords = value),
            ),
            _field(
              'phone',
              'Numéro de téléphone',
              hint: '+216 20 000 000',
              isRequired: true,
              maxLength: 30,
              keyboardType: TextInputType.phone,
            ),
            AuthFileField(
              label: 'Photo de profil / Avatar (PNG, JPG, WEBP)',
              file: _avatar,
              error: _errors['avatar'],
              enabled: enabled,
              onPick: () => _chooseFile(
                extensions: imageExtensions,
                errorKey: 'avatar',
                save: (file) => _avatar = file,
                isValid: isValidImageFile,
                invalidMessage: 'Image PNG, JPG ou WEBP uniquement (max 5 Mo).',
              ),
              onClear: () => setState(() => _avatar = null),
            ),
            AuthDropdownField(
              label: 'Pays',
              options: countries,
              value: _country,
              isRequired: true,
              enabled: enabled,
              error: _errors['country'],
              onChanged: (value) => setState(() => _country = value),
            ),
            _field(
              'location',
              'Ville / Adresse',
              hint: 'Tunis, Ariana...',
              isRequired: true,
              maxLength: 100,
            ),
          ],
        ),
        const SizedBox(height: 20),
        RegisterSection(
          title: 'Profil technique & Expérience',
          children: [
            _field(
              'headline',
              'Titre du profil / Poste recherché',
              hint: 'Développeur Full-Stack React / Spring Boot',
              isRequired: true,
              maxLength: 100,
            ),
            AuthDropdownField(
              label: "Niveau d'expérience",
              options: experienceLevels,
              value: _experienceLevel,
              hint: 'Sélectionnez votre niveau',
              isRequired: true,
              enabled: enabled,
              error: _errors['experienceLevel'],
              onChanged: (value) => setState(() {
                _experienceLevel = value;
                _errors = {..._errors}..remove('experienceLevel');
              }),
            ),
            _field(
              'yearsOfExperience',
              "Années d'expérience",
              hint: 'Ex: 2',
              keyboardType: TextInputType.number,
              maxLength: 2,
            ),
            _buildSkillsField(enabled),
            AuthDropdownField(
              label: 'Disponibilité',
              options: availabilities,
              value: _availability,
              hint: 'Sélectionnez votre disponibilité',
              enabled: enabled,
              onChanged: (value) => setState(() => _availability = value),
            ),
            AuthFileField(
              label: 'CV (PDF, DOC ou DOCX)',
              file: _resume,
              error: _errors['resumeFile'],
              enabled: enabled,
              onPick: () => _chooseFile(
                extensions: resumeExtensions,
                errorKey: 'resumeFile',
                save: (file) => _resume = file,
                isValid: isValidResumeFile,
                invalidMessage:
                    'CV au format PDF, DOC ou DOCX uniquement (max 10 Mo).',
              ),
              onClear: () => setState(() => _resume = null),
            ),
            _field(
              'githubUrl',
              'Lien GitHub',
              hint: 'https://github.com/pseudo',
              maxLength: 255,
              keyboardType: TextInputType.url,
            ),
            _field(
              'linkedinUrl',
              'Lien LinkedIn',
              hint: 'https://linkedin.com/in/pseudo',
              maxLength: 255,
              keyboardType: TextInputType.url,
            ),
            _field(
              'portfolioUrl',
              'Lien Portfolio / Site personnel',
              hint: 'https://monportfolio.dev',
              maxLength: 255,
              keyboardType: TextInputType.url,
            ),
            _field(
              'bio',
              'Résumé / Bio professionnelle',
              hint: 'Décrivez votre parcours, vos projets phares et ce que vous recherchez...',
              multiline: true,
              maxLength: 2000,
            ),
          ],
        ),
        const SizedBox(height: 20),
        AcceptTermsCheckbox(
          value: _acceptTerms,
          enabled: enabled,
          error: _errors['acceptTerms'],
          onChanged: (value) => setState(() {
            _acceptTerms = value;
            _errors = {..._errors}..remove('acceptTerms');
          }),
        ),
        if (_formError != null) ...[
          const SizedBox(height: 12),
          AuthMessageBox(message: _formError!),
        ],
        const SizedBox(height: 16),
        AuthButton(
          label: 'Créer mon compte développeur',
          loadingLabel: 'Création du compte développeur...',
          isLoading: widget.isLoading,
          webStyle: true,
          onPressed: _submit,
        ),
      ],
    );
  }

  /// Champ "Compétences techniques" : saisie + bouton Ajouter + pastilles.
  Widget _buildSkillsField(bool enabled) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: AuthTextField(
                label: 'Compétences techniques',
                hint: 'Ex : React, Java, SQL',
                controller: _skillController,
                isRequired: true,
                compact: true,
                enabled: enabled,
                textInputAction: TextInputAction.done,
                onChanged: (_) => _clearError('skills'),
                onSubmitted: (_) => _addSkills(),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 44,
              child: OutlinedButton(
                onPressed: enabled ? _addSkills : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AuthColors.textMain,
                  backgroundColor: AuthColors.bgWhite,
                  disabledForegroundColor: AuthColors.textMuted,
                  side: const BorderSide(color: AuthColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Ajouter',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
        if (_skills.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skill in _skills)
                  InputChip(
                    label: Text(skill),
                    onDeleted: enabled
                        ? () => setState(() => _skills.remove(skill))
                        : null,
                    backgroundColor: AuthColors.bgBeigeSubtle,
                    side: const BorderSide(color: AuthColors.border),
                    labelStyle: const TextStyle(
                      color: AuthColors.textMain,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    deleteIconColor: AuthColors.textMuted,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
        AuthFieldError(message: _errors['skills']),
      ],
    );
  }
}
