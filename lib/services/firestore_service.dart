import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // Send a message
  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
    required MessageType type,
    String? imageUrl,
  }) async {
    try {
      final messageId = _uuid.v4();
      final message = MessageModel(
        id: messageId,
        senderId: senderId,
        receiverId: receiverId,
        content: content,
        type: type,
        timestamp: DateTime.now(),
        imageUrl: imageUrl,
      );

      // Create chat room ID (consistent regardless of who sends first)
      String chatRoomId = _getChatRoomId(senderId, receiverId);

      // Add message to chat room
      await _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .collection('messages')
          .doc(messageId)
          .set(message.toMap());

      // Update chat room metadata
      await _firestore.collection('chatRooms').doc(chatRoomId).set({
        'participants': [senderId, receiverId],
        'lastMessage': content,
        'lastMessageTime': message.timestamp.toIso8601String(),
        'lastMessageSenderId': senderId,
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Error sending message: $e');
    }
  }

  // Get messages stream
  Stream<List<MessageModel>> getMessages(String userId, String otherUserId) {
    String chatRoomId = _getChatRoomId(userId, otherUserId);

    return _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get all users
  Stream<List<UserModel>> getAllUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Get chat rooms for a user
  Stream<List<Map<String, dynamic>>> getChatRooms(String userId) {
    return _firestore
        .collection('chatRooms')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'chatRoomId': doc.id,
          ...data,
        };
      }).toList();
    });
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(
      String userId, String otherUserId, List<String> messageIds) async {
    String chatRoomId = _getChatRoomId(userId, otherUserId);

    WriteBatch batch = _firestore.batch();

    for (String messageId in messageIds) {
      DocumentReference messageRef = _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .collection('messages')
          .doc(messageId);
      batch.update(messageRef, {'isRead': true});
    }

    await batch.commit();
  }

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting user: $e');
    }
  }

  // Helper method to create consistent chat room ID
  String _getChatRoomId(String userId1, String userId2) {
    List<String> ids = [userId1, userId2];
    ids.sort(); // Sort to ensure consistency
    return ids.join('_');
  }

  // Search users by display name
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('displayName', isGreaterThanOrEqualTo: query)
          .where('displayName', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error searching users: $e');
    }
  }
}
