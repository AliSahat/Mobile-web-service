class NoteModel {
  final String id;
  final String title;
  final String content;

  const NoteModel({
    required this.id,
    required this.title,
    required this.content,
  });

  factory NoteModel.fromFirestore(String docId, Map<String, dynamic> data) {
    return NoteModel(
      id: docId,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
    };
  }
}
