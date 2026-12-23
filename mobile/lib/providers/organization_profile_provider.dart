import 'package:flutter/foundation.dart';

import '../models/organization_profile.dart';
import '../models/selected_file.dart';
import '../services/organization_profile_service.dart';
import '../utils/auth_validators.dart';

/// État du profil organisation (formulaire, sauvegarde, paramètres).
/// Reproduit la logique de OrganizationProfilePage.jsx.
class OrganizationProfileProvider extends ChangeNotifier {
  OrganizationProfileProvider(this._service);

  final OrganizationProfileService _service;

  static const List<String> formFields = [
    'contactFullName',
    'contactRole',
    'organizationName',
    'website',
    'phone',
    'address',
    'country',
    'city',
    'description',
    'uniqueIdentifier',
    'sector',
    'companySize',
  ];

  OrganizationProfile? profile;
  Map<String, String> _form = _emptyForm();
  Map<String, String> errors = {};
  bool isLoading = true;
  bool isSaving = false;
  bool hasLoaded = false;
  bool isChangingPassword = false;
  String? loadError;
  String? message;
  bool? messageIsSuccess;
  String? passwordMessage;
  bool? passwordMessageIsSuccess;

  Map<String, String> get form => _form;

  String field(String name) => _form[name] ?? '';

  static Map<String, String> _emptyForm() {
    return {
      'contactFullName': '',
      'contactRole': '',
      'organizationName': '',
      'website': '',
      'phone': '',
      'address': '',
      'country': 'Tunisie',
      'city': '',
      'description': '',
      'uniqueIdentifier': '',
      'sector': '',
      'companySize': '',
    };
  }

  static Map<String, String> _formFromProfile(OrganizationProfile? data) {
    if (data == null) return _emptyForm();
    return {
      'contactFullName': data.contactFullName,
      'contactRole': data.contactRole,
      'organizationName': data.organizationName,
      'website': data.website,
      'phone': data.phone,
      'address': data.address,
      'country': data.country.isEmpty ? 'Tunisie' : data.country,
      'city': data.city,
      'description': data.description,
      'uniqueIdentifier': data.uniqueIdentifier,
      'sector': data.sector,
      'companySize': data.companySize,
    };
  }

  Future<void> loadProfile() async {
    isLoading = true;
    loadError = null;
    message = null;
    messageIsSuccess = null;
    errors = {};
    notifyListeners();

    try {
      final loaded = await _service.getProfile();
      profile = loaded;
      _form = _formFromProfile(loaded);
      hasLoaded = true;
    } on OrganizationProfileApiException catch (error) {
      loadError = error.message;
      message = error.message.isNotEmpty
          ? error.message
          : 'Impossible de charger le profil.';
      messageIsSuccess = false;
    } catch (_) {
      loadError = 'Impossible de charger le profil.';
      message = loadError;
      messageIsSuccess = false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void updateField(String name, String value) {
    if (!_form.containsKey(name)) return;

    _form = {
      ..._form,
      name: value,
      if (name == 'country') 'city': '',
    };
    errors = {...errors}..remove(name);
    if (name == 'country') errors = {...errors}..remove('city');
    message = null;
    messageIsSuccess = null;
    notifyListeners();
  }

  /// Vide les messages globaux (appelé quand la photo change, comme sur le web).
  void clearProfileMessages() {
    if (message == null && messageIsSuccess == null) return;
    message = null;
    messageIsSuccess = null;
    notifyListeners();
  }

  /// Affiche ou efface l'erreur d'un champ (ex : logo).
  void setFieldError(String field, String? message) {
    if (message == null || message.isEmpty) {
      if (!errors.containsKey(field)) return;
      errors = {...errors}..remove(field);
    } else {
      if (errors[field] == message) return;
      errors = {...errors, field: message};
    }
    notifyListeners();
  }

  /// Efface l'erreur d'un champ lorsqu'on le modifie.
  void clearFieldError(String field) {
    if (!errors.containsKey(field)) return;
    errors = {...errors}..remove(field);
    notifyListeners();
  }

  Map<String, String> _validateForm() {
    final errors = <String, String>{};

    if (field('contactFullName').trim().isEmpty) {
      errors['contactFullName'] =
          'Le nom et prénom du responsable sont obligatoires.';
    }
    if (field('organizationName').trim().isEmpty) {
      errors['organizationName'] = "Le nom de l'organisation est obligatoire.";
    }
    if (field('phone').trim().isEmpty) {
      errors['phone'] = 'Le numéro de téléphone est obligatoire.';
    }
    if (field('address').trim().isEmpty) {
      errors['address'] = "L'adresse est obligatoire.";
    }
    if (field('country').trim().isEmpty) {
      errors['country'] = 'Le pays est obligatoire.';
    }
    if (field('city').trim().isEmpty) {
      errors['city'] = 'La ville ou le gouvernorat est obligatoire.';
    }
    if (field('description').trim().isEmpty) {
      errors['description'] =
          "La description de l'organisation est obligatoire.";
    }
    if (field('uniqueIdentifier').trim().isEmpty) {
      errors['uniqueIdentifier'] =
          "L'identifiant unique (RC / RNE / MF) est obligatoire.";
    }
    if (field('sector').trim().isEmpty) {
      errors['sector'] = "Le secteur d'activité est obligatoire.";
    }
    if (!isValidOptionalUrl(field('website'))) {
      errors['website'] = 'URL invalide (ex: https://entreprise.tn).';
    }

    return errors;
  }

  Future<void> saveProfile({SelectedFile? logo}) async {
    if (isSaving) return;

    message = null;
    messageIsSuccess = null;
    errors = _validateForm();
    if (logo != null && !isValidImageFile(logo)) {
      errors = {
        ...errors,
        'logo': 'Image PNG, JPG ou WEBP uniquement (max 5 Mo).',
      };
    }
    if (errors.isNotEmpty) {
      message =
          "Veuillez corriger les champs signalés avant d'enregistrer.";
      messageIsSuccess = false;
      notifyListeners();
      return;
    }

    isSaving = true;
    notifyListeners();

    try {
      final fields = {
        for (final entry in _form.entries) entry.key: entry.value.trim(),
      };
      final updated = await _service.updateProfile(fields, logo: logo);
      profile = updated;
      _form = _formFromProfile(updated);
      errors = {};
      message = 'Profil mis à jour avec succès.';
      messageIsSuccess = true;
    } on OrganizationProfileApiException catch (error) {
      message = error.message.isNotEmpty
          ? error.message
          : 'Impossible de mettre à jour le profil.';
      messageIsSuccess = false;
      errors = error.fieldErrors;
    } catch (_) {
      message = 'Impossible de mettre à jour le profil.';
      messageIsSuccess = false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  void resetForm() {
    if (isSaving) return;
    _form = _formFromProfile(profile);
    errors = {};
    message = null;
    messageIsSuccess = null;
    notifyListeners();
  }

  void clearPasswordMessages() {
    if (passwordMessage == null && passwordMessageIsSuccess == null) return;
    passwordMessage = null;
    passwordMessageIsSuccess = null;
    notifyListeners();
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (isChangingPassword) return false;

    passwordMessage = null;
    passwordMessageIsSuccess = null;

    String? validationError;
    if (currentPassword.isEmpty) {
      validationError = 'Le mot de passe actuel est obligatoire.';
    } else if (newPassword.length < 8) {
      validationError =
          'Le nouveau mot de passe doit contenir au moins 8 caractères.';
    } else if (newPassword != confirmPassword) {
      validationError = 'Les nouveaux mots de passe ne correspondent pas.';
    }

    if (validationError != null) {
      passwordMessage = validationError;
      passwordMessageIsSuccess = false;
      notifyListeners();
      return false;
    }

    isChangingPassword = true;
    notifyListeners();

    try {
      final result = await _service.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      passwordMessage = result.isNotEmpty
          ? result
          : 'Mot de passe mis à jour avec succès.';
      passwordMessageIsSuccess = true;
      return true;
    } on OrganizationProfileApiException catch (error) {
      passwordMessage = error.message.isNotEmpty
          ? error.message
          : 'Impossible de modifier le mot de passe.';
      passwordMessageIsSuccess = false;
      return false;
    } catch (_) {
      passwordMessage = 'Impossible de modifier le mot de passe.';
      passwordMessageIsSuccess = false;
      return false;
    } finally {
      isChangingPassword = false;
      notifyListeners();
    }
  }
}
