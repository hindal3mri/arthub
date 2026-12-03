import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';
import '../models/workshop.dart';

/// Simple Firestore access for the existing ArtHub database.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static final FirestoreService instance = FirestoreService();

  static const String usersCollection = 'users';
  static const String workshopsCollection = 'workshops';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get usersRef =>
      _firestore.collection(usersCollection);

  CollectionReference<Map<String, dynamic>> get workshopsRef =>
      _firestore.collection(workshopsCollection);

  DocumentReference<Map<String, dynamic>> userDoc(String userId) =>
      usersRef.doc(userId);

  Future<UserProfile?> getUser(String userId) async {
    final snapshot = await userDoc(userId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    final data = Map<String, dynamic>.from(snapshot.data()!);
    data.putIfAbsent('id', () => snapshot.id);
    return UserProfile.fromJson(data);
  }

  Stream<UserProfile?> watchUser(String userId) {
    return userDoc(userId).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      final data = Map<String, dynamic>.from(snapshot.data()!);
      data.putIfAbsent('id', () => snapshot.id);
      return UserProfile.fromJson(data);
    });
  }

  Future<void> setUser(UserProfile profile) {
    return userDoc(profile.id).set(profile.toJson(), SetOptions(merge: true));
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) {
    return userDoc(userId).update(data);
  }

  Future<List<Workshop>> getWorkshops() async {
    final snapshot = await workshopsRef.get();
    return snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data.putIfAbsent('id', () => doc.id);
      return Workshop.fromJson(data);
    }).toList();
  }
}
