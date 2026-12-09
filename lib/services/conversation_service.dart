import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message.dart';
import '../models/conversation.dart';

/// Saved transcripts live at conversations/{id} with the turns in
/// conversations/{id}/messages/{messageId}. Only the owner can read them.
class ConversationService {
  ConversationService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _conversations => _db.collection('conversations');

  /// Human-friendly code without look-alike characters (no 0/O, 1/I).
  static String generateReferenceCode([Random? random]) {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = random ?? Random.secure();
    return List.generate(6, (_) => alphabet[r.nextInt(alphabet.length)]).join();
  }

  static String previewOf(List<ChatMessage> messages) {
    if (messages.isEmpty) return '';
    final text = messages.last.originalText;
    return text.length > 90 ? '${text.substring(0, 90)}…' : text;
  }

  /// Saves the conversation and every finished message in one batch.
  Future<Conversation> save({
    required Conversation conversation,
    required List<ChatMessage> messages,
  }) async {
    final doc = _conversations.doc();
    final finished = messages.where((m) => m.isDone).toList();
    final batch = _db.batch();
    batch.set(doc, {
      ...conversation.toMap(),
      'messageCount': finished.length,
      'preview': previewOf(finished),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'consent': {
        'staff': conversation.staffConsented,
        'patient': conversation.patientConsented,
        'version': conversation.consentVersion,
        'at': FieldValue.serverTimestamp(),
      },
    });
    for (final m in finished) {
      batch.set(doc.collection('messages').doc(m.id), m.toMap());
    }
    await batch.commit();
    return Conversation.fromMap(doc.id, {
      ...conversation.toMap(),
      'messageCount': finished.length,
      'preview': previewOf(finished),
    });
  }

  /// Adds a new turn to an already-saved conversation.
  Future<void> appendMessage(String conversationId, ChatMessage message) async {
    final doc = _conversations.doc(conversationId);
    final batch = _db.batch();
    batch.set(doc.collection('messages').doc(message.id), message.toMap());
    batch.update(doc, {
      'messageCount': FieldValue.increment(1),
      'preview': previewOf([message]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> markMessageReported(String conversationId, String messageId) {
    return _conversations
        .doc(conversationId)
        .collection('messages')
        .doc(messageId)
        .update({'reported': true});
  }

  Stream<List<Conversation>> watchConversations(String ownerId) {
    return _conversations
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => Conversation.fromMap(d.id, d.data())).toList());
  }

  Stream<Conversation?> watchConversation(String id) {
    return _conversations.doc(id).snapshots().map(
          (s) => s.exists ? Conversation.fromMap(s.id, s.data()!) : null,
        );
  }

  Stream<List<ChatMessage>> watchMessages(String conversationId) {
    return _conversations
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots()
        .map((s) => s.docs.map((d) => ChatMessage.fromMap(d.id, d.data())).toList());
  }

  /// Deletes every message, then the conversation itself.
  Future<void> delete(String conversationId) async {
    final doc = _conversations.doc(conversationId);
    while (true) {
      final page = await doc.collection('messages').limit(400).get();
      if (page.docs.isEmpty) break;
      final batch = _db.batch();
      for (final m in page.docs) {
        batch.delete(m.reference);
      }
      await batch.commit();
    }
    await doc.delete();
  }
}
