import 'package:supabase_flutter/supabase_flutter.dart';

class UserService{
  static final _client = Supabase.instance.client;

  //search users
  static Future<List<Map<String,dynamic>>> searchUsers(String query) async {
    final response = await _client
        .from('profiles')
        .select()
        .ilike('username', '%$query%')
        .neq('username', _client.auth.currentUser!.id);

    return List<Map<String,dynamic>>.from(response);
  }

  //get a user by id
  static Future<Map<String,dynamic>> getUserbyID(String userID) async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', userID)
        .single();

    return response;
  }
}