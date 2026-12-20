import 'package:flutter/material.dart';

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

/// Formulaire d'inscription organisation (US-21).
/// Mêmes champs et mêmes règles que OrganizationRegisterForm.jsx.
class OrganizationRegisterForm extends StatefulWidget {
  const OrganizationRegisterForm({
    required this.isLoading,
    required this.onSubmit,
    super.key,
  });

  final bool isLoading;

  /// Envoie l'inscription (fonction fournie par RegisterScreen).
  final Future<void> Function(Map<String, String> fields, SelectedFile? logo)
  onSubmit;

  @override
  State<OrganizationRegisterForm> createState() =>
      _OrganizationRegisterFormState();
}

class _OrganizationRegisterFormState extends State<OrganizationRegisterForm> {
  /// Champs texte du formulaire (un contrôleur par champ).
  static const List<String> _textFields = [
    'email',
    'contactFullName',
    'contactRole',
    'password',
    'confirmPassword',
    'organizationName',
    'uniqueIdentifier',
    'phone',
    'website',
    'city',
    'address',
    'description',
  ];

  final Map<String, TextEditingController> _controllers = {
    for (final name in _textFields) name: TextEditingController(),
  };

  // Valeurs des listes déroulantes.
  String _country = 'Tunisie';
  String _sector = '';
  String _companySize = '';
  // Gouvernorat choisi (utilisé seulement quand le pays est la Tunisie).
  String _governorate = '';

  SelectedFile? _logo;
  bool _acceptTerms = false;
  bool _showPasswords = false;

  Map<String, String> _errors = {};
  String? _formError;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _text(String name) => _controllers[name]!.text;

  bool get _isTunisia => _country == 'Tunisie';

  void _clearError(String field) {
    if (_errors.containsKey(field) || _formError != null) {
      setState(() {
        _errors = {..._errors}..remove(field);
        _formError = null;
      });
    }
  }

  Future<void> _chooseLogo() async {
    try {
      final file = await pickFile(allowedExtensions: imageExtensions);
      if (file == null) return; // l'utilisateur a annulé
      if (!mounted) return;

      setState(() {
        if (isValidImageFile(file)) {
          _logo = file;
          _errors = {..._errors}..remove('logo');
        } else {
          _logo = null;
          _errors = {
            ..._errors,
            'logo': 'Image PNG, JPG ou WEBP uniquement (max 5 Mo).',
          };
        }
      });
    } on FilePickingException catch (error) {
      if (!mounted) return;
      setState(() => _errors = {..._errors, 'logo': error.message});
    }
  }

  Future<void> _submit() async {
    if (widget.isLoading) return;
    FocusScope.of(context).unfocus();

    final values = {
      for (final name in _textFields) name: _text(name).trim(),
      'country': _country,
      'sector': _sector,
      'companySize': _companySize,
    };
    // La ville vient de la liste (Tunisie) ou du champ texte (autres pays).
    values['city'] = _isTunisia ? _governorate : _text('city').trim();
    // Les mots de passe ne sont pas "trimés".
    values['password'] = _text('password');
    values['confirmPassword'] = _text('confirmPassword');

    final errors = validateOrganizationRegistration(
      values: values,
      logo: _logo,
      acceptTerms: _acceptTerms,
    );

    setState(() {
      _errors = errors;
      _formError = errors.isEmpty
          ? null
          : 'Veuillez corriger les champs signalés avant de valider.';
    });
    if (errors.isNotEmpty) return;

    // Champs envoyés au backend (noms de OrganizationRegisterRequest).
    final fields = <String, String>{
      'email': values['email']!,
      'contactFullName': values['contactFullName']!,
      'contactRole': values['contactRole']!,
      'password': values['password']!,
      'confirmPassword': values['confirmPassword']!,
      'organizationName': values['organizationName']!,
      'website': values['website']!,
      'phone': values['phone']!,
      'address': values['address']!,
      'country': _country,
      'city': values['city']!,
      'description': values['description']!,
      'uniqueIdentifier': values['uniqueIdentifier']!,
      'sector': _sector,
      'companySize': _companySize,
      'acceptTerms': _acceptTerms.toString(),
    };

    try {
      await widget.onSubmit(fields, _logo);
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
          title: 'Compte & Responsable recruteur',
          children: [
            _field(
              'email',
              'Email professionnel',
              hint: 'rh@entreprise.com',
              isRequired: true,
              keyboardType: TextInputType.emailAddress,
            ),
            _field(
              'contactFullName',
              'Nom & Prénom du responsable',
              hint: 'Amira Ben Salah',
              isRequired: true,
              maxLength: 120,
            ),
            _field(
              'contactRole',
              'Fonction / Poste du contact',
              hint: 'Talent Acquisition Manager',
              maxLength: 100,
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
          ],
        ),
        const SizedBox(height: 20),
        RegisterSection(
          title: "Informations sur l'organisation",
          children: [
            _field(
              'organizationName',
              "Nom de l'organisation",
              hint: 'DevOnDeck Tech SARL',
              isRequired: true,
              maxLength: 150,
            ),
            _field(
              'uniqueIdentifier',
              'Identifiant Unique (RC / RNE / MF)',
              hint: '1234567/A/M/000',
              isRequired: true,
              maxLength: 80,
            ),
            AuthDropdownField(
              label: "Secteur d'activité",
              options: sectors,
              value: _sector,
              hint: "Sélectionnez un secteur d'activité",
              isRequired: true,
              enabled: enabled,
              error: _errors['sector'],
              onChanged: (value) => setState(() {
                _sector = value;
                _errors = {..._errors}..remove('sector');
              }),
            ),
            AuthDropdownField(
              label: "Taille de l'organisation",
              options: companySizes,
              value: _companySize,
              hint: 'Sélectionnez la taille',
              enabled: enabled,
              onChanged: (value) => setState(() => _companySize = value),
            ),
            _field(
              'phone',
              'Téléphone',
              hint: '+216 71 000 000',
              isRequired: true,
              maxLength: 30,
              keyboardType: TextInputType.phone,
            ),
            _field(
              'website',
              'Site Web',
              hint: 'https://www.entreprise.com',
              maxLength: 255,
              keyboardType: TextInputType.url,
            ),
            AuthDropdownField(
              label: 'Pays',
              options: countries,
              value: _country,
              isRequired: true,
              enabled: enabled,
              error: _errors['country'],
              onChanged: (value) => setState(() {
                _country = value;
                // La ville n'a plus de sens quand on change de pays.
                _governorate = '';
                _controllers['city']!.clear();
                _errors = {..._errors}..remove('city');
              }),
            ),
            if (_isTunisia)
              AuthDropdownField(
                label: 'Ville / Gouvernorat',
                options: tunisiaGovernorates,
                value: _governorate,
                hint: 'Sélectionnez un gouvernorat',
                isRequired: true,
                enabled: enabled,
                error: _errors['city'],
                onChanged: (value) => setState(() {
                  _governorate = value;
                  _errors = {..._errors}..remove('city');
                }),
              )
            else
              _field(
                'city',
                'Ville / Gouvernorat',
                hint: 'Votre ville',
                isRequired: true,
                maxLength: 100,
              ),
            _field(
              'address',
              'Emplacement (Adresse)',
              hint: 'Rue du Lac, Les Berges du Lac 2',
              isRequired: true,
              maxLength: 255,
            ),
            AuthFileField(
              label: "Logo de l'organisation (PNG, JPG, WEBP)",
              file: _logo,
              error: _errors['logo'],
              enabled: enabled,
              onPick: _chooseLogo,
              onClear: () => setState(() => _logo = null),
            ),
            _field(
              'description',
              "Description de l'organisation",
              hint: "Présentez votre entreprise, votre culture d'ingénierie et vos projets...",
              isRequired: true,
              multiline: true,
              maxLength: 3000,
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
          label: "Créer le compte de l'organisation",
          loadingLabel: "Création du compte organisation...",
          isLoading: widget.isLoading,
          compact: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
