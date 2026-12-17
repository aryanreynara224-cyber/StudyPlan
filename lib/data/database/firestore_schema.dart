import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreSchema {
  FirestoreSchema._();

  static DocumentReference<Map<String, dynamic>> userDoc(
    FirebaseFirestore db,
    String uid,
  ) =>
      db.collection('users').doc(uid);

  static CollectionReference<Map<String, dynamic>> schedules(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('schedules');

  static CollectionReference<Map<String, dynamic>> tasks(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('tasks');

  static CollectionReference<Map<String, dynamic>> notes(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('notes');

  static CollectionReference<Map<String, dynamic>> academicEvents(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('academic_events');

  static CollectionReference<Map<String, dynamic>> studyGoals(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('study_goals');

  static CollectionReference<Map<String, dynamic>> studySessions(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('study_sessions');

  static CollectionReference<Map<String, dynamic>> plants(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('plants');

  static CollectionReference<Map<String, dynamic>> gardenDecor(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('garden_decor');

  static CollectionReference<Map<String, dynamic>> inventory(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('inventory');

  static CollectionReference<Map<String, dynamic>> rewards(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('rewards');

  static CollectionReference<Map<String, dynamic>> achievements(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('achievements');

  static CollectionReference<Map<String, dynamic>> dailyQuests(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('daily_quests');

  static DocumentReference<Map<String, dynamic>> settingsDoc(
    FirebaseFirestore db,
    String uid,
  ) =>
      userDoc(db, uid).collection('settings').doc('preferences');
}
