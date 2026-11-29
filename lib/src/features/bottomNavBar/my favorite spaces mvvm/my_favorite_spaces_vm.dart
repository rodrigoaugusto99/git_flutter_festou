import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/models/space_model.dart';

enum FavoriteSort { nameAsc, ratingDesc, priceAsc }

class FavoriteFilters {
  final List<String> selectedTypes;
  final List<String> selectedServices;
  final List<String> availableDays;
  final List<String> selectedNotes;

  const FavoriteFilters({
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

  FavoriteFilters copyWith({
    List<String>? selectedTypes,
    List<String>? selectedServices,
    List<String>? availableDays,
    List<String>? selectedNotes,
  }) {
    return FavoriteFilters(
      selectedTypes: selectedTypes ?? List<String>.from(this.selectedTypes),
      selectedServices:
          selectedServices ?? List<String>.from(this.selectedServices),
      availableDays: availableDays ?? List<String>.from(this.availableDays),
      selectedNotes: selectedNotes ?? List<String>.from(this.selectedNotes),
    );
  }

  FavoriteFilters cleared() {
    return FavoriteFilters(
      selectedTypes: [],
      selectedServices: [],
      availableDays: List<String>.from(allDays),
      selectedNotes: [],
    );
  }
}

class MyFavoriteSpacesVm extends ChangeNotifier {
  final CollectionReference spacesCollection =
      FirebaseFirestore.instance.collection('spaces');
  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');
  final user = FirebaseAuth.instance.currentUser!;

  List<SpaceModel> _allSpaces = [];
  bool isLoading = true;
  String searchQuery = '';
  FavoriteFilters filters = const FavoriteFilters().cleared();
  FavoriteSort sort = FavoriteSort.nameAsc;

  List<SpaceModel> get allSpaces => _allSpaces;

  List<SpaceModel> get visibleSpaces {
    var list = List<SpaceModel>.from(_allSpaces);

    final query = searchQuery.trim();
    if (query.isNotEmpty) {
      list = list.where((s) => _matchesTitle(s.titulo, query)).toList();
    }

    if (filters.hasActiveFilters) {
      list = list.where(_matchesFilters).toList();
    }

    switch (sort) {
      case FavoriteSort.nameAsc:
        list.sort((a, b) =>
            a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase()));
        break;
      case FavoriteSort.ratingDesc:
        list.sort((a, b) {
          final ra = double.tryParse(a.averageRating) ?? 0;
          final rb = double.tryParse(b.averageRating) ?? 0;
          return rb.compareTo(ra);
        });
        break;
      case FavoriteSort.priceAsc:
        list.sort((a, b) {
          final pa = double.tryParse(a.preco.replaceAll(',', '.')) ?? 0;
          final pb = double.tryParse(b.preco.replaceAll(',', '.')) ?? 0;
          return pa.compareTo(pb);
        });
        break;
    }

    return list;
  }

  int get count => _allSpaces.length;

  Future<void> init() async {
    isLoading = true;
    notifyListeners();
    _allSpaces = await getMyFavoriteSpaces();
    isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void setSort(FavoriteSort value) {
    sort = value;
    notifyListeners();
  }

  void applyFilters(FavoriteFilters next) {
    filters = FavoriteFilters(
      selectedTypes: List<String>.from(next.selectedTypes),
      selectedServices: List<String>.from(next.selectedServices),
      availableDays: List<String>.from(next.availableDays),
      selectedNotes: List<String>.from(next.selectedNotes),
    );
    notifyListeners();
  }

  void clearFilters() {
    filters = const FavoriteFilters().cleared();
    notifyListeners();
  }

  void removeLocalFavorite(String spaceId) {
    _allSpaces.removeWhere((s) => s.spaceId == spaceId);
    notifyListeners();
  }

  bool _matchesTitle(String title, String query) {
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
        if (_hoursForDay(space.days, key) == null) return false;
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

  Future<List<SpaceModel>> getMyFavoriteSpaces() async {
    try {
      final userSpacesFavorite = await getUserFavoriteSpaces();

      if (userSpacesFavorite == null || userSpacesFavorite.isEmpty) {
        return [];
      }

      // Firestore whereIn aceita no máximo 10 itens por query.
      final chunks = <List<String>>[];
      for (var i = 0; i < userSpacesFavorite.length; i += 10) {
        final end = (i + 10 < userSpacesFavorite.length)
            ? i + 10
            : userSpacesFavorite.length;
        chunks.add(userSpacesFavorite.sublist(i, end));
      }

      final docs = <QueryDocumentSnapshot>[];
      for (final chunk in chunks) {
        final snap = await spacesCollection
            .where('space_id', whereIn: chunk)
            .where('deletedAt', isNull: true)
            .get();
        docs.addAll(snap.docs);
      }

      final spaceModels = await Future.wait(
        docs.map((spaceDocument) async {
          final isFavorited =
              userSpacesFavorite.contains(spaceDocument['space_id']);
          return mapSpaceDocumentToModel(spaceDocument, isFavorited);
        }),
      );

      return spaceModels;
    } catch (e) {
      log('Erro ao recuperar meus espaços favoritos: $e');
      return [];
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
}
