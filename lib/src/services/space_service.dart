import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:festou/src/services/favorite_space_helper.dart';
import 'package:festou/src/services/storage_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:festou/src/core/exceptions/repository_exception.dart';
import 'package:festou/src/models/space_model.dart';

class SpaceService {
  final CollectionReference spacesCollection =
      FirebaseFirestore.instance.collection('spaces');

  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');

  final user = FirebaseAuth.instance.currentUser!;

  Future<SpaceModel?> getSpaceById(String spaceId) async {
    try {
      final mySpaceDocument = await spacesCollection
          .where('space_id', isEqualTo: spaceId)
          .where('deletedAt', isNull: true)
          .get();

      if (mySpaceDocument.docs.isEmpty) return null;
      final userSpacesFavorite = await getUserFavoriteSpaces();
      final doc = mySpaceDocument.docs.first;
      final isFavorited =
          userSpacesFavorite?.contains(doc['space_id']) ?? false;
      return mapSpaceDocumentToModel(doc, isFavorited);
    } catch (e) {
      log('Erro ao recuperar meus espaços: $e');
      throw RepositoryException(message: 'Erro ao carregar meus espaços');
    }
  }

  void cancelSpaceSubscription() {
    spaceSubscription?.cancel();
  }

  StreamSubscription? spaceSubscription;

  Future<void> setSpaceListener(
    String spaceId,
    void Function(SpaceModel space) onNewSnapshot,
  ) async {
    final query = spacesCollection
        .where('space_id', isEqualTo: spaceId)
        .where('deletedAt', isNull: true);

    spaceSubscription = query.snapshots().skip(1).listen((snapshot) async {
      if (snapshot.docs.isEmpty || snapshot.docs.first.data() == null) return;
      final userSpacesFavorite = await getUserFavoriteSpaces();
      final doc = snapshot.docs.first;
      final data = doc.data() as Map<String, dynamic>;

      final isFavorited =
          userSpacesFavorite?.contains(data['space_id']) ?? false;

      final space = await mapSpaceDocumentToModel(doc, isFavorited);
      onNewSnapshot(space);
    });
  }

  Future<List<String>?> getUserFavoriteSpaces() async {
    final userDocument = await getUserDocument();

    final userData = userDocument.data() as Map<String, dynamic>;

    if (userData.containsKey('spaces_favorite')) {
      return List<String>.from(userData['spaces_favorite'] ?? []);
    }

    return null;
  }

  Future<DocumentSnapshot> getUserDocument() async {
    final userDocument =
        await usersCollection.where('uid', isEqualTo: user.uid).get();

    if (userDocument.docs.isNotEmpty) {
      return userDocument.docs[0];
    }

    throw Exception("Usuário n encontrado");
  }

  Future<void> updateSpace({
    required Map<String, dynamic> newSpaceInfos,
    required List<String> networkImagesToDelete,
    required List<String> networkVideosToDelete,
    required List<File> imageFilesToDownload,
    required List<File> videosToDownload,
    required String spaceId,
  }) async {
    QuerySnapshot querySnapshot = await spacesCollection
        .where("space_id", isEqualTo: spaceId)
        .where('deletedAt', isNull: true)
        .get();

    if (querySnapshot.docs.length == 1) {
      DocumentReference spaceDocRef = querySnapshot.docs[0].reference;

      List<String> stringImagesToAdd = [];
      for (final file in imageFilesToDownload) {
        final url = await uploadFile(
          file: file,
          spaceId: spaceId,
        );
        if (url == null) continue;
        stringImagesToAdd.add(url);
      }

      List<String> stringVideosToAdd = [];
      for (final file in videosToDownload) {
        final url = await uploadVideoFile(
          file: file,
          spaceId: spaceId,
        );
        if (url == null) continue;
        stringVideosToAdd.add(url);
      }

      await spaceDocRef.update(newSpaceInfos);

      await spaceDocRef.update(
          {"images_url": FieldValue.arrayRemove(networkImagesToDelete)});
      await spaceDocRef
          .update({"videos": FieldValue.arrayRemove(networkVideosToDelete)});

      await spaceDocRef
          .update({"images_url": FieldValue.arrayUnion(stringImagesToAdd)});
      await spaceDocRef
          .update({"videos": FieldValue.arrayUnion(stringVideosToAdd)});

      log('Informações do espaço atualizadas com sucesso!');
    } else if (querySnapshot.docs.isEmpty) {
      log('Usuário não encontrado no firestore.');
    }
  }

  Future<List<SpaceModel>?> getMySpaces() async {
    try {
      final mySpaceDocuments = await spacesCollection
          .where('user_id', isEqualTo: user.uid)
          .where('deletedAt', isNull: true)
          .get();

      List<SpaceModel> spaceModels =
          await Future.wait(mySpaceDocuments.docs.map((spaceDocument) {
        return mapSpaceDocumentToModel(spaceDocument, false);
      }).toList());

      return spaceModels;
    } catch (e) {
      log('Erro ao recuperar meus espaços: $e');
      throw RepositoryException(message: 'Erro ao carregar meus espaços');
    }
  }

  Future<void> toggleFavoriteSpace(String spaceId, bool isFavorited) async {
    try {
      QuerySnapshot querySnapshot =
          await usersCollection.where("uid", isEqualTo: user.uid).get();

      if (querySnapshot.docs.length == 1) {
        final userDocument = querySnapshot.docs.first;

        QuerySnapshot spaceSnapshot = await spacesCollection
            .where('space_id', isEqualTo: spaceId)
            .where('deletedAt', isNull: true)
            .limit(1)
            .get();

        if (spaceSnapshot.docs.isEmpty) {
          log('Nenhum documento do espaço foi encontrado.');
          throw RepositoryException(
              message: 'Espaço não encontrado no banco de dados');
        }

        await setSpaceFavorite(
          userRef: userDocument.reference,
          spaceRef: spaceSnapshot.docs.first.reference,
          spaceId: spaceId,
          favorite: isFavorited,
        );
      } else {
        log('Nenhum documento de usuário foi encontrado, ou mais de 1 foi encontrado.');

        throw RepositoryException(
            message: 'Usuário não encontrado no banco de dados');
      }
    } catch (e) {
      log('Erro ao atualizar o espaço favorito: $e');
      throw RepositoryException(message: 'Erro ao atualizar o espaço favorito');
    }
  }
}
