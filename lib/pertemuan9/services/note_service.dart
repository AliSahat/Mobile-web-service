import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/note_model.dart';

class NoteService {
  CollectionReference<Map<String, dynamic>> get _notesRef =>
      FirebaseFirestore.instance.collection('notes');

  
  Stream<List<NoteModel>> getNotesStream() {
    return _notesRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return NoteModel.fromFirestore(doc.id, doc.data());
      }).toList();
    });
  }


  Future<void> addNote({
    required String title,
    required String content,
  }) async {
    await _notesRef.add({
      'title': title.trim(),
      'content': content.trim(),
    });
  }


  Future<void> updateNote(NoteModel note) async {
    await _notesRef.doc(note.id).update(note.toMap());
  }

  
  Future<void> deleteNote(String noteId) async {
    await _notesRef.doc(noteId).delete();
  }
}
