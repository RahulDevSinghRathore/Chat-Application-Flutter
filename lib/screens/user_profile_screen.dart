import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class UserProfileScreen extends StatelessWidget {
  final String userID;
  final String userName;
  final String? avatarURL;

  const UserProfileScreen({
    super.key,
    required this.userID,
    required this.userName,
    this.avatarURL,
  });

  Future<String?> fetchCreatedAt() async {
    final response = await Supabase.instance.client
        .from('profiles')
        .select('created_at')
        .eq('id', userID)
        .single();

    if (response != null && response['created_at'] != null) {
      DateTime parsedDate = DateTime.parse(response['created_at']).toLocal();
      return DateFormat('dd MMMM yyyy, hh:mm a').format(parsedDate);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$userName\'s Profile')),
      body: FutureBuilder<String?>(
        future: fetchCreatedAt(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final createdAt = snapshot.data ?? 'Unknown';

          return Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 51,
                  backgroundColor: Colors.black,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: avatarURL != null && avatarURL!.isNotEmpty
                        ? NetworkImage(avatarURL!)
                        : null,
                    child: avatarURL == null || avatarURL!.isEmpty
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                ),
                SizedBox(width: 15,),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 25,),
                Text(userName, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                Text('Joined on $createdAt', style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ]
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
