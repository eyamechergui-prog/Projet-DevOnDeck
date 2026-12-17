import 'package:flutter/foundation.dart';

import '../models/developer_search_result.dart';
import '../services/developer_search_service.dart';

class DeveloperSearchProvider extends ChangeNotifier {
  DeveloperSearchProvider(this._service);

  final DeveloperSearchService _service;

  final List<String> _selectedSkills = [];
  List<String> _suggestions = [];
  List<DeveloperSearchResult> _results = [];

  String query = '';
  String experienceLevel = '';
  String availability = '';
  String matchMode = 'ALL';
  bool isLoading = false;
  String? errorMessage;

  List<String> get selectedSkills => List.unmodifiable(_selectedSkills);
  List<String> get suggestions => _suggestions;
  List<DeveloperSearchResult> get results => _results;

  Future<void> initialize() async {
    await Future.wait([loadSuggestions(), search()]);
  }

  Future<void> loadSuggestions() async {
    try {
      _suggestions = await _service.getSkillSuggestions();
      notifyListeners();
    } on SearchApiException {
      // Suggestions optionnelles : la recherche reste utilisable même sans suggestions
    }
  }

  Future<void> search() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _results = await _service.searchDevelopers(
        skills: _selectedSkills,
        query: query,
        experienceLevel: experienceLevel,
        availability: availability,
        matchMode: matchMode,
      );
    } on SearchApiException catch (error) {
      errorMessage = error.message;
      _results = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSkillsFromText(String raw) async {
    final parts = raw
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    if (parts.isEmpty) return;

    final existingLower = _selectedSkills.map((s) => s.toLowerCase()).toSet();
    var added = false;
    for (final part in parts) {
      if (existingLower.add(part.toLowerCase())) {
        _selectedSkills.add(part);
        added = true;
      }
    }

    if (added) {
      await search();
    }
  }

  Future<void> toggleSkill(String skill) async {
    final lower = skill.toLowerCase();
    final index = _selectedSkills.indexWhere((s) => s.toLowerCase() == lower);
    if (index >= 0) {
      _selectedSkills.removeAt(index);
    } else {
      _selectedSkills.add(skill);
    }
    await search();
  }

  Future<void> removeSkill(String skill) async {
    _selectedSkills.removeWhere(
      (item) => item.toLowerCase() == skill.toLowerCase(),
    );
    await search();
  }

  Future<void> setQuery(String value) async {
    query = value;
    await search();
  }

  Future<void> setMatchMode(String value) async {
    matchMode = value;
    await search();
  }

  Future<void> setExperienceLevel(String value) async {
    experienceLevel = value;
    await search();
  }

  Future<void> setAvailability(String value) async {
    availability = value;
    await search();
  }

  Future<void> resetFilters() async {
    _selectedSkills.clear();
    query = '';
    experienceLevel = '';
    availability = '';
    matchMode = 'ALL';
    await search();
  }
}
