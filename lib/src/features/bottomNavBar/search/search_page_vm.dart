import 'dart:developer';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/models/space_model.dart';

class SearchFilters {
  final List<String> selectedTypes;
  final List<String> selectedServices;
  final List<String> availableDays;
  final List<String> selectedNotes;

  const SearchFilters({
    this.selectedTypes = const [],
    this.selectedServices = const [],
    this.availableDays = const [
      'Seg',
      'Ter',
      'Qua',
      'Qui',
      'Sex',
      'Sab',
      'Dom',
    ],
    this.selectedNotes = const [],
  });

  static const allDays = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sab', 'Dom'];

  bool get hasDaysFilter {
    return availableDays.length != allDays.length ||
        !allDays.every(availableDays.contains);
  }

  bool get hasActiveFilters {
    return selectedTypes.isNotEmpty ||
        selectedServices.isNotEmpty ||
        selectedNotes.isNotEmpty ||
        hasDaysFilter;
  }

  SearchFilters copyWith({
    List<String>? selectedTypes,
    List<String>? selectedServices,
    List<String>? availableDays,
    List<String>? selectedNotes,
  }) {
    return SearchFilters(
      selectedTypes: selectedTypes ?? List<String>.from(this.selectedTypes),
      selectedServices:
          selectedServices ?? List<String>.from(this.selectedServices),
      availableDays: availableDays ?? List<String>.from(this.availableDays),
      selectedNotes: selectedNotes ?? List<String>.from(this.selectedNotes),
    );
  }

  SearchFilters cleared() {
    return SearchFilters(
      selectedTypes: [],
      selectedServices: [],
      availableDays: List<String>.from(allDays),
      selectedNotes: [],
    );
  }
}

class SearchViewModel extends ChangeNotifier {
  final CollectionReference spacesCollection =
      FirebaseFirestore.instance.collection('spaces');

  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');

  final user = FirebaseAuth.instance.currentUser!;

  List<SpaceModel> _allSpaces = [];
  bool _isLoadingSpaces = false;
  bool _spacesLoaded = false;
  SearchFilters filters = const SearchFilters();

  bool get isLoadingSpaces => _isLoadingSpaces;
  bool get spacesLoaded => _spacesLoaded;
  bool get hasActiveFilters => filters.hasActiveFilters;

  Future<void> init() async {
    await getAllSpaces();
    notifyListeners();
  }

  void applyFilters(SearchFilters next) {
    filters = SearchFilters(
      selectedTypes: List<String>.from(next.selectedTypes),
      selectedServices: List<String>.from(next.selectedServices),
      availableDays: List<String>.from(next.availableDays),
      selectedNotes: List<String>.from(next.selectedNotes),
    );
    notifyListeners();
  }

  void clearFilters() {
    filters = SearchFilters(
      selectedTypes: [],
      selectedServices: [],
      availableDays: List<String>.from(SearchFilters.allDays),
      selectedNotes: [],
    );
    notifyListeners();
  }

  /// Título contém todas as palavras da busca (ordem independente).
  bool matchesTitle(String title, String query) {
    final normalizedTitle = _normalize(title);
    final words = _normalize(query)
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

    if (words.isEmpty) return false;
    return words.every(normalizedTitle.contains);
  }

  String _normalize(String value) {
    return value.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static const _daysMap = {
    'Seg': 'monday',
    'Ter': 'tuesday',
    'Qua': 'wednesday',
    'Qui': 'thursday',
    'Sex': 'friday',
    'Sab': 'saturday',
    'Dom': 'sunday',
  };

  bool _matchesFilters(SpaceModel space) {
    if (filters.selectedTypes.isNotEmpty) {
      final types = space.selectedTypes.map((e) => e.toString()).toList();
      if (!filters.selectedTypes.every(types.contains)) return false;
    }

    if (filters.selectedServices.isNotEmpty) {
      final services = space.selectedServices.map((e) => e.toString()).toList();
      if (!filters.selectedServices.every(services.contains)) return false;
    }

    // Só filtra por dias se o usuário alterou a semana padrão (todos selecionados).
    if (filters.hasDaysFilter) {
      for (final day in filters.availableDays) {
        final key = _daysMap[day];
        if (key == null) continue;
        final hours = _hoursForDay(space.days, key);
        if (hours == null) return false;
      }
    }

    if (filters.selectedNotes.isNotEmpty) {
      final notes = [...filters.selectedNotes];
      if (notes.contains('1')) notes.add('0');
      final minNote = notes
          .map((note) => double.parse(note.replaceAll('+', '')))
          .reduce((a, b) => a < b ? a : b);
      final rating = double.tryParse(space.averageRating) ?? 0;
      if (rating < minNote) return false;
    }

    return true;
  }

  Hours? _hoursForDay(Days days, String key) {
    switch (key) {
      case 'monday':
        return days.monday;
      case 'tuesday':
        return days.tuesday;
      case 'wednesday':
        return days.wednesday;
      case 'thursday':
        return days.thursday;
      case 'friday':
        return days.friday;
      case 'saturday':
        return days.saturday;
      case 'sunday':
        return days.sunday;
      default:
        return null;
    }
  }

  List<SpaceModel> filterResults(String query) {
    final trimmed = query.trim();
    var results = List<SpaceModel>.from(_allSpaces);

    if (trimmed.isNotEmpty) {
      results =
          results.where((space) => matchesTitle(space.titulo, trimmed)).toList();
    } else if (!filters.hasActiveFilters) {
      return [];
    }

    if (filters.hasActiveFilters) {
      results = results.where(_matchesFilters).toList();
    }

    return results;
  }

  Future<void> getAllSpaces({bool force = false}) async {
    if (_spacesLoaded && !force) return;
    if (_isLoadingSpaces) return;

    _isLoadingSpaces = true;
    notifyListeners();

    try {
      final allSpaceDocuments =
          await spacesCollection.where('deletedAt', isNull: true).get();
      final userSpacesFavorite = await getUserFavoriteSpaces();

      final spaceModels = await Future.wait(
        allSpaceDocuments.docs.map((spaceDocument) async {
          final isFavorited =
              userSpacesFavorite?.contains(spaceDocument['space_id']) ?? false;
          return mapSpaceDocumentToModel(spaceDocument, isFavorited);
        }),
      );

      _allSpaces = spaceModels;
      _spacesLoaded = true;
    } catch (e) {
      log('Erro ao recuperar todos os espaços: $e');
    } finally {
      _isLoadingSpaces = false;
      notifyListeners();
    }
  }

  Future<DocumentSnapshot> getUserDocument() async {
    final userDocument =
        await usersCollection.where('uid', isEqualTo: user.uid).get();

    if (userDocument.docs.isNotEmpty) {
      return userDocument.docs.first;
    }

    throw Exception("Usuário n encontrado");
  }

  Future<List<String>?> getUserFavoriteSpaces() async {
    final userDocument = await getUserDocument();
    final userData = userDocument.data() as Map<String, dynamic>;

    if (userData.containsKey('spaces_favorite')) {
      return List<String>.from(userData['spaces_favorite'] ?? []);
    }

    return null;
  }

  /// [pageKey] é o offset (0, pageSize, 2*pageSize...).
  Future<List<SpaceModel>> getPaginatedSpaces(
    int pageKey,
    int pageSize,
    String query,
  ) async {
    try {
      await getAllSpaces();

      final matches = filterResults(query);
      if (pageKey >= matches.length) return [];

      final end = math.min(pageKey + pageSize, matches.length);
      return matches.sublist(pageKey, end);
    } catch (e) {
      log('Erro ao buscar espaços paginados: $e');
      return [];
    }
  }
}
