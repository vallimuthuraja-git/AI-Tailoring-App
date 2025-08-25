import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Firebase Auth getters
  FirebaseAuth get auth => _auth;
  User? get currentUser => _auth.currentUser;

  // Firestore collections
  CollectionReference get users => _firestore.collection('users');
  CollectionReference get customers => _firestore.collection('customers');
  CollectionReference get orders => _firestore.collection('orders');
  CollectionReference get products => _firestore.collection('products');
  CollectionReference get measurements => _firestore.collection('measurements');
  CollectionReference get notifications => _firestore.collection('notifications');

  // Chat collections
  CollectionReference chatCollection(String conversationId) =>
      _firestore.collection('chat').doc(conversationId).collection('messages');

  // Initialize Firebase
  Future<void> initializeFirebase() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // Generic CRUD operations
  Future<DocumentReference> addDocument(String collection, Map<String, dynamic> data) async {
    return await _firestore.collection(collection).add(data);
  }

  Future<void> updateDocument(String collection, String docId, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(docId).update(data);
  }

  Future<void> deleteDocument(String collection, String docId) async {
    await _firestore.collection(collection).doc(docId).delete();
  }

  Future<DocumentSnapshot> getDocument(String collection, String docId) async {
    return await _firestore.collection(collection).doc(docId).get();
  }

  Future<QuerySnapshot> getCollection(String collection) async {
    return await _firestore.collection(collection).get();
  }

  // Real-time listeners
  Stream<DocumentSnapshot> documentStream(String collection, String docId) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }

  Stream<QuerySnapshot> collectionStream(String collection) {
    return _firestore.collection(collection).snapshots();
  }

  // Note: File storage operations require firebase_storage package
  // Future<String> uploadFile(String path, String fileName, dynamic file) async {
  //   final ref = _storage.ref().child('$path/$fileName');
  //   final uploadTask = ref.putFile(file);
  //   final snapshot = await uploadTask.whenComplete(() => null);
  //   return await snapshot.ref.getDownloadURL();
  // }

  // Future<void> deleteFile(String url) async {
  //   await _storage.refFromURL(url).delete();
  // }

  // Batch operations
  Future<void> batchWrite(List<Map<String, dynamic>> operations) async {
    final batch = _firestore.batch();

    for (final operation in operations) {
      final type = operation['type'];
      final collection = operation['collection'];
      final docId = operation['docId'];
      final data = operation['data'];

      switch (type) {
        case 'set':
          batch.set(_firestore.collection(collection).doc(docId), data);
          break;
        case 'update':
          batch.update(_firestore.collection(collection).doc(docId), data);
          break;
        case 'delete':
          batch.delete(_firestore.collection(collection).doc(docId));
          break;
      }
    }

    await batch.commit();
  }

  // Query helpers
  Query whereEqual(String collection, String field, dynamic value) {
    return _firestore.collection(collection).where(field, isEqualTo: value);
  }

  Query whereIn(String collection, String field, List<dynamic> values) {
    return _firestore.collection(collection).where(field, whereIn: values);
  }

  Query orderBy(String collection, String field, {bool descending = false}) {
    return _firestore.collection(collection).orderBy(field, descending: descending);
  }

  Query limit(String collection, int count) {
    return _firestore.collection(collection).limit(count);
  }

  // Pagination
  Future<QuerySnapshot> paginate(String collection, DocumentSnapshot? lastDoc, {int limit = 20}) async {
    Query query = _firestore.collection(collection).limit(limit);
    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }
    return await query.get();
  }

  // User-specific queries
  Stream<QuerySnapshot> getUserDocuments(String collection, String userId) {
    return _firestore
        .collection(collection)
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  Future<QuerySnapshot> getUserDocumentsOnce(String collection, String userId) {
    return _firestore
        .collection(collection)
        .where('userId', isEqualTo: userId)
        .get();
  }

  // Error handling
  String getErrorMessage(dynamic error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Access denied. Please check your permissions.';
        case 'not-found':
          return 'Document not found.';
        case 'already-exists':
          return 'Document already exists.';
        case 'unavailable':
          return 'Service temporarily unavailable. Please try again.';
        case 'cancelled':
          return 'Operation cancelled.';
        default:
          return 'An error occurred: ${error.message}';
      }
    }
    return 'An unexpected error occurred.';
  }
}
