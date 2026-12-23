import 'package:flutter/foundation.dart';

import '../models/available_developer.dart';
import '../services/developer_directory_service.dart';

class DeveloperDirectoryProvider extends ChangeNotifier {
  DeveloperDirectoryProvider(this._service);

  final DeveloperDirectoryService _service;

  List<AvailableDeveloper> _developers = [];
  bool isLoading = false;
  bool hasLoaded = false;
  String? errorMessage;

  List<AvailableDeveloper> get developers => _developers;

  Future<void> loadDevelopers() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _developers = await _service.getAvailableDevelopers();
      hasLoaded = true;
    } on DirectoryApiException catch (error) {
      errorMessage = error.message;
      _developers = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
