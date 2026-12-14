import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class SpacesByTypeVm extends ChangeNotifier {
  final CollectionReference spacesCollection =
      FirebaseFirestore.instance.collection('spaces');

  List<SpaceModel> _filteredList = [];
  List<SpaceModel>? _allSpacesByType;
  List<String> _selectedTypes = [];
  bool _isFetching = false;
  bool _isLoading = false;

  List<SpaceModel> get getFiltered => _filteredList;
  List<SpaceModel>? get getSpaces => _allSpacesByType;
  bool get isLoading => _isLoading;

  bool showSpacesByType = true;
  bool showFiltered = false;
  final controller = TextEditingController();

  final PagingController<DocumentSnapshot?, SpaceModel> pagingController =
      PagingController(firstPageKey: null);

  static const int pageSize = 2;

  SpacesByTypeVm(List<String> types) {
    _selectedTypes = types;
    pagingController.addPageRequestListener((pageKey) {
      fetchSpaces(pageKey, _selectedTypes);
    });
  }

  Future init(List<String> type) async {
    _allSpacesByType = await getSpacesByType(type);
    notifyListeners();
  }

  @override
  void dispose() {
    pagingController.dispose();
    super.dispose();
  }

  void clear() {
    controller.clear();
    showSpacesByType = true;
    showFiltered = false;
    _filteredList.clear();
    notifyListeners();
  }

  void applyExternalFilter(List<SpaceModel> spaces) {
    showSpacesByType = false;
    showFiltered = true;
    _filteredList = List<SpaceModel>.from(spaces);
    _isLoading = false;
    notifyListeners();
  }

  void clearExternalFilter() {
    if (controller.text.trim().isEmpty) {
      showSpacesByType = true;
      showFiltered = false;
      _filteredList.clear();
      notifyListeners();
      return;
    }
    onChangedSearch(controller.text, _selectedTypes);
  }

  Future<void> onChangedSearch(String value, List<String> types) async {
    if (value.isEmpty) {
      showSpacesByType = true;
      showFiltered = false;
      _filteredList.clear();
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      showSpacesByType = false;
      showFiltered = true;
      _filteredList.clear();
      notifyListeners();

      String searchValue = value.toLowerCase();

      final searchSpaceDocuments = await spacesCollection
          .where('selectedTypes', arrayContainsAny: types)
          .where('deletedAt', isNull: true)
          .orderBy('createdAt', descending: true)
          .get();

      final userSpacesFavorite = await getUserFavoriteSpaces();

      List<SpaceModel> searchResults = [];

      for (var doc in searchSpaceDocuments.docs) {
        final titulo = doc['titulo']?.toString().toLowerCase() ?? '';
        if (titulo.contains(searchValue)) {
          final isFavorited =
              userSpacesFavorite?.contains(doc['space_id']) ?? false;
          SpaceModel space = await mapSpaceDocumentToModel(doc, isFavorited);
          searchResults.add(space);
        }
      }

      _filteredList = searchResults;
      notifyListeners();
    } catch (e) {
      log("Erro ao buscar espaços por título: $e");
    } finally {
      _isLoading = false;
    }
  }

  Future<List<SpaceModel>> getSpacesByType(List<String> types) async {
    try {
      final spaceDocuments = await spacesCollection
          .where('selectedTypes', arrayContainsAny: types)
          .where('deletedAt', isNull: true)
          .get();

      final userSpacesFavorite = await getUserFavoriteSpaces();

      List<SpaceModel> spaceModels =
          await Future.wait(spaceDocuments.docs.map((spaceDocument) {
        final isFavorited =
            userSpacesFavorite?.contains(spaceDocument['space_id']) ?? false;

        return mapSpaceDocumentToModel(
          spaceDocument,
          isFavorited,
        );
      }).toList());

      return spaceModels;
    } catch (e) {
      log('Erro ao recuperar espaços por tipo: $e');
      return [];
    }
  }

  Future<void> fetchInitialSpaces(List<String> types) async {
    try {
      final spaceDocuments = await spacesCollection
          .where('selectedTypes', arrayContainsAny: types)
          .where('deletedAt', isNull: true)
          .orderBy('createdAt', descending: true)
          .limit(pageSize)
          .get();

      if (spaceDocuments.docs.isEmpty) {
        log("No initial spaces found.");
        _allSpacesByType = [];
        return;
      }

      final userSpacesFavorite = await getUserFavoriteSpaces();

      List<SpaceModel> initialSpaces =
          await Future.wait(spaceDocuments.docs.map((doc) {
        final isFavorited =
            userSpacesFavorite?.contains(doc['space_id']) ?? false;
        return mapSpaceDocumentToModel(doc, isFavorited);
      }).toList());

      _allSpacesByType = initialSpaces;
      notifyListeners();

      final DocumentSnapshot lastDoc = spaceDocuments.docs.last;
      pagingController.appendPage(initialSpaces, lastDoc);
    } catch (e) {
      log("Error fetching initial spaces: $e");
      pagingController.error = e;
    }
  }

  Future<void> fetchSpaces(
      DocumentSnapshot? lastDocument, List<String> types) async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      Query query = spacesCollection
          .where('selectedTypes', arrayContainsAny: types)
          .where('deletedAt', isNull: true)
          .orderBy('createdAt', descending: true)
          .limit(pageSize);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final querySnapshot = await query.get();

      if (querySnapshot.docs.isEmpty) {
        pagingController.appendLastPage([]);
        return;
      }

      await Future.delayed(const Duration(seconds: 2)); // Simulação de atraso

      final userSpacesFavorite = await getUserFavoriteSpaces();
      final List<SpaceModel> newSpaces =
          await Future.wait(querySnapshot.docs.map((doc) {
        final isFavorited =
            userSpacesFavorite?.contains(doc['space_id']) ?? false;
        return mapSpaceDocumentToModel(doc, isFavorited);
      }));

      final DocumentSnapshot? lastDoc = getLastDocument(querySnapshot);

      pagingController.appendPage(newSpaces, lastDoc);
    } catch (e, stacktrace) {
      pagingController.error = e;
    } finally {
      _isFetching = false;
    }
  }

  DocumentSnapshot? getLastDocument(QuerySnapshot querySnapshot) {
    if (querySnapshot.docs.isEmpty) return null;
    return querySnapshot.docs.last;
  }

  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');

  final user = FirebaseAuth.instance.currentUser!;
  Future<DocumentSnapshot> getUserDocument() async {
    final userDocument =
        await usersCollection.where('uid', isEqualTo: user.uid).get();

    if (userDocument.docs.isNotEmpty) {
      return userDocument.docs[0];
    }

    throw Exception("Usuário não encontrado");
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
