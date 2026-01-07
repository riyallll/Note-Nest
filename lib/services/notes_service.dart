import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note.dart';
import '../utils/constants.dart';

class NotesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = Constants.notesCollection;

  Stream<List<Note>> getNotesStream(String userId) {
    return _firestore
        .collection(collection)
        .where('user_id', isEqualTo: userId)
        .orderBy('updated_at', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Note.fromDoc(doc)).toList());
  }

  Future<void> addNote(Note note) async {
    await _firestore.collection(collection).add(note.toMap());
  }

  Future<void> updateNote(Note note) async {
    await _firestore.collection(collection).doc(note.id).update(note.toMap());
  }

  Future<void> deleteNote(String id) async {
    await _firestore.collection(collection).doc(id).delete();
  }
}
