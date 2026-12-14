import 'package:cloud_firestore/cloud_firestore.dart';

Future<bool> setSpaceFavorite({
  required DocumentReference userRef,
  required DocumentReference spaceRef,
  required String spaceId,
  required bool favorite,
}) {
  return FirebaseFirestore.instance.runTransaction<bool>((transaction) async {
    final userSnap = await transaction.get(userRef);
    final spaceSnap = await transaction.get(spaceRef);

    final userData = userSnap.data() as Map<String, dynamic>? ?? {};
    final favorites = List<String>.from(userData['spaces_favorite'] ?? []);
    final alreadyFavorited = favorites.contains(spaceId);

    if (alreadyFavorited == favorite) return alreadyFavorited;

    transaction.update(userRef, {
      'spaces_favorite': favorite
          ? FieldValue.arrayUnion([spaceId])
          : FieldValue.arrayRemove([spaceId]),
    });

    final spaceData = spaceSnap.data() as Map<String, dynamic>? ?? {};
    final currentLikes = (spaceData['num_likes'] as num?)?.toInt() ?? 0;
    final newLikes =
        favorite ? currentLikes + 1 : (currentLikes > 0 ? currentLikes - 1 : 0);
    transaction.update(spaceRef, {'num_likes': newLikes});

    return favorite;
  });
}
