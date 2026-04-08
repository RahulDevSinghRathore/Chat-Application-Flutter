import 'package:supabase_flutter/supabase_flutter.dart';

class MessageService{
  static final _client = Supabase.instance.client;
  
  //send a message
  static Future<void> sendMessage({
    required String senderID,
    required String receiverID,
    required String message,
  }) async {
    final response = await Supabase.instance.client
        .from('messages')
        .insert({
      'sender_id': senderID,
      'receiver_id': receiverID,
      'content': message,
      'created_at': DateTime.now().toIso8601String(),
    });

    print('✅ Message sent: $message');
  }


  //fetch all messages for a chat
  static Future<List<Map<String, dynamic>>> fetchMessages(String chatID) async {
    final response = await _client
        .from('messages')
        .select()
        .eq('chat_id', chatID)
        .order('created_at',ascending: true);

    return List<Map<String,dynamic>>.from(response);
  }

  //fetch latest message for preview
  static Future<Map<String,dynamic>?> latestMessage (String chatID) async {
    final response = await _client
        .from('messages')
        .select()
        .eq('chat_id', chatID)
        .order('created_at',ascending: false)
        .limit(1);

    if(response.isNotEmpty){
      return response.first;
    }else{
      return null;
    }
  }

  //fetch messages between 2 users
  static Future<List<Map<String, dynamic>>> fetchMessagesBetween2Users({
    required String user1ID,
    required String user2ID,
  }) async {
    final response = await Supabase.instance.client
        .from('messages')
        .select()
        .or('and(sender_id.eq.$user1ID,receiver_id.eq.$user2ID),and(sender_id.eq.$user2ID,receiver_id.eq.$user1ID)')
        .order('created_at', ascending: true);

    return List<Map<String, dynamic>>.from(response);
  }

}