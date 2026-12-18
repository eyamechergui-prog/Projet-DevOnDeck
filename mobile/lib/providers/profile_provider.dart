import 'package:flutter/foundation.dart';

import '../models/developer_profile.dart';
import '../services/profile_service.dart';
import '../utils/profile_validators.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._service);

  final ProfileService _service;

  DeveloperProfile _profile = const DeveloperProfile();
  DeveloperProfile _savedProfile = const DeveloperProfile();
  Map<String, String> errors = {};
  bool isLoading = true;
  bool isSaving = false;
  bool hasLoaded = false;
  String? loadError;
  String? message;
  bool? messageIsSuccess;

  DeveloperProfile get profile => _profile;
  DeveloperProfile get savedProfile => _savedProfile;

  bool get isDirty =>
      _profile.firstName != _savedProfile.firstName ||
      _profile.lastName != _savedProfile.lastName ||
      _profile.title != _savedProfile.title ||
      _profile.location != _savedProfile.location ||
      _profile.bio != _savedProfile.bio;

  Future<void> loadProfile() async {
    isLoading = true;
    loadError = null;
    notifyListeners();

    try {
      final loadedProfile = await _service.getProfile();
      _profile = loadedProfile;
      _savedProfile = loadedProfile;
      hasLoaded = true;
    } on ProfileApiException catch (error) {
      loadError = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void updateField(String field, String value) {
    switch (field) {
      case 'firstName':
        _profile = _profile.copyWith(firstName: value);
      case 'lastName':
        _profile = _profile.copyWith(lastName: value);
      case 'title':
        _profile = _profile.copyWith(title: value);
      case 'location':
        _profile = _profile.copyWith(location: value);
      case 'bio':
        _profile = _profile.copyWith(bio: value);
      default:
        return;
    }

    errors.remove(field);
    notifyListeners();
  }

  Future<void> saveProfile() async {
    if (!hasLoaded || isSaving) return;

    message = null;
    messageIsSuccess = null;
    errors = validatePersonalInfo(_profile.toJson());
    if (errors.isNotEmpty) {
      notifyListeners();
      return;
    }

    isSaving = true;
    notifyListeners();

    try {
      final updatedProfile = await _service.updateProfile(_profile);
      _profile = updatedProfile;
      _savedProfile = updatedProfile;
      message = 'Profil mis à jour avec succès';
      messageIsSuccess = true;
      errors = {};
    } on ProfileApiException catch (error) {
      message = error.message.isNotEmpty
          ? error.message
          : 'Erreur lors de la mise à jour du profil';
      messageIsSuccess = false;
      errors = error.fieldErrors;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> saveLanguages(List<String> languages) {
    return _service.updateLanguages(languages);
  }

  void cancelChanges() {
    if (isSaving) return;

    _profile = _savedProfile;
    errors = {};
    message = null;
    messageIsSuccess = null;
    notifyListeners();
  }
}
