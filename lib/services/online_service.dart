import 'package:supabase_flutter/supabase_flutter.dart';

class OnlineService {
  /// Call with true when the user becomes active (app foreground / login).
  /// Call with false when user goes background / logs out: it writes last_seen.
  static Future<void> setOnlineStatus(bool online) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      print('OnlineService: no authenticated user; skipping setOnlineStatus');
      return;
    }

    final nowUtcIso = DateTime.now().toUtc().toIso8601String();

    final updateData = online
        ? {'is_online': true}
        : {'is_online': false, 'last_seen': nowUtcIso};

    try {
      final res = await Supabase.instance.client
          .from('profiles')
          .update(updateData)
          .eq('id', user.id)
          .select();
      print('✅ OnlineService.update response: $res');
    } catch (e) {
      print('❌ OnlineService.update error: $e');
    }
  }
}
