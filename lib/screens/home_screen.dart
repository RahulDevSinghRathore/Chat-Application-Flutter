import 'package:chat_app/screens/chat_screen.dart';
import 'package:chat_app/screens/login_screen.dart';
import 'package:chat_app/screens/view_profile.dart';
import 'package:chat_app/services/online_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TextEditingController searchController = TextEditingController();
  final FocusNode _searchNode = FocusNode();
  List<Map<String, dynamic>> searchResults = [];
  List<Map<String, dynamic>> chatList = [];

  @override
  void initState() {
    super.initState();
    fetchChats();
    setupRealtime();
  }

  void dispose() {
    searchController.dispose();
    _searchNode.dispose();
    super.dispose();
  }

  Future<void> serchUsers(String query) async {
    if (query.isEmpty) {
      setState(() {
        searchResults = [];
      });
      return;
    }
    final currentUser = Supabase.instance.client.auth.currentUser!.id;
    final response = await Supabase.instance.client
        .from('profiles')
        .select('id, username, avater_url')
        .ilike('username', '%$query%')
        .neq('id', currentUser);

    setState(() {
      searchResults = List<Map<String, dynamic>>.from(response);
    });
  }

  void setupRealtime() {
    Supabase.instance.client
        .from('messages')
        .stream(primaryKey: ['id'])
        .listen((_) {
      // You can add additional filtering here if needed
      fetchChats(); // 🔁 Refresh the chat list
    });
  }

  Future<void> fetchChats() async {
    final userID = Supabase.instance.client.auth.currentUser!.id;

    // 📨 Fetch all messages involving current user
    final response = await Supabase.instance.client
        .from('messages')
        .select(
      '*, sender:profiles!messages_sender_id_fkey(id, username, avater_url), receiver:profiles!messages_receiver_id_fkey(id, username, avater_url)',
    )
        .or('sender_id.eq.$userID,receiver_id.eq.$userID')
        .order('created_at', ascending: false);

    // 👁️ To store the count of unseen messages per user
    final unseenCounts = <String, int>{};

    // 🧱 To store the latest message for each user
    final chatMap = <String, Map<String, dynamic>>{};

    for (var msg in response) {
      final isIncoming = msg['receiver_id'] == userID;
      final sender = msg['sender'];
      final receiver = msg['receiver'];
      final otherUser = msg['sender_id'] == userID ? receiver : sender;
      final otherUserID = otherUser['id'];

      // 👁️ Count unseen messages
      if (isIncoming && msg['seen'] == false) {
        unseenCounts[otherUserID] = (unseenCounts[otherUserID] ?? 0) + 1;
      }

      // 📩 Keep only the latest message for each user
      if (!chatMap.containsKey(otherUserID)) {
        chatMap[otherUserID] = {
          'user': otherUser,
          'lastMessage': msg['content'],
          'time': msg['created_at'],
          // Temporarily assign 0 — will fix later
          'unseenCount': 0,
        };
      }
    }

    // ✅ After building chatMap, update unseen counts
    for (final userID in chatMap.keys) {
      chatMap[userID]!['unseenCount'] = unseenCounts[userID] ?? 0;
    }

    setState(() {
      chatList = chatMap.values.toList();
    });
    print('Hello');
    print('🔢 Updated chatList with unseen counts:');
    chatList.forEach((chat) {
      print('${chat['user']['username']}: ${chat['unseenCount']} unseen');
    });
  }

  Future<void> logOut() async {
    await OnlineService.setOnlineStatus(false);
    await Supabase.instance.client.auth.signOut();
  }


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Stack(
            children: [ Text('Chats', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = Colors.black,)),
              Text('Chats',style: TextStyle(color: Color(0xFFE0E0E0),fontSize: 25),)
          ]
          ),
          backgroundColor: Color(0xFF1E1E1E),
          actions: [
            PopupMenuButton(
              icon: const Icon(Icons.more_vert,color: Color(0xFF00E5FF),),
              onSelected: (value) {
                if (value == 'Profile') {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ViewProfile()));
                } else if (value == 'Logout')  {
                  logOut();
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen(),));
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'Profile', child: Text('Profile')),
                PopupMenuItem(value: 'Logout', child: Text('Logout')),
              ],
            ),
          ],
        ),
        body:Column(
      children: [
      Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Color(0xFF1E1E1E),
        ),
        child: TextField(
          controller: searchController,
          focusNode: _searchNode,
          onChanged: (value) => serchUsers(value),
          decoration: InputDecoration(
            hintText: 'Search Users',
            hintStyle: TextStyle(color: Color(0xFF9E9E9E)),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF00E5FF)),
              borderRadius: BorderRadius.circular(12)
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF3A3A3A)),
              borderRadius: BorderRadius.circular(12)
            ),
            prefixIcon: const Icon(Icons.search,color: Color(0xFFBB86FC),),
            suffixIcon: searchController.text.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                searchController.clear();
                serchUsers('');
                FocusScope.of(context).unfocus();
              },
            )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    ),
    Expanded(
    child: searchResults.isNotEmpty
    ? ListView.builder(
    itemCount: searchResults.length,
    itemBuilder: (_, index) {
    final user = searchResults[index];
    return ListTile(
    leading: user['avater_url'] != null &&
    user['avater_url'] != ''
    ? CircleAvatar(
      backgroundColor: Colors.black,
      radius: 20,
           child:  CircleAvatar(
      radius: 18,
          backgroundImage:
          NetworkImage(user['avater_url']),
          ),
        )
        : const CircleAvatar(child: Icon(Icons.person)),
    title: Text(user['username']),
    onTap: () async {
    await Navigator.push(
    context,
    MaterialPageRoute(
    builder: (_) => ChatScreen(
    selectedUserID: user['id'],
    selectedUsername: user['username'],
    selectedAvaterURL: user['avater_url'],
    ),
    ),
    ).then((_) async {
      await fetchChats(); // ✅ Force refresh when returning
    });
    searchController.clear();
    searchResults.clear();
    },
    );
    },
    )
        : chatList.isNotEmpty
    ? ListView.builder(
    itemCount: chatList.length,
    itemBuilder: (_, index) {
    final chat = chatList[index];
    final user = chat['user'];
    final time = DateFormat('hh:mm a')
        .format(DateTime.parse(chat['time']));
    final unseenCount = chat['unseenCount'] ?? 0;

    return Card(
      elevation: unseenCount>0?5:1,
      shadowColor: unseenCount>0? Color(0xFF00E5FF):Color(0xFF1E1E1E),
      color: Color(0xFF1E1E1E),
      margin: EdgeInsets.symmetric(horizontal: 10,vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11),side: BorderSide(color: unseenCount>0?Color(0xFF00E5FF):Color(0xFF2C2C2C),width: 2)),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10,vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
        ),
        child: ListTile(
        leading: user['avater_url'] != null &&
        user['avater_url'] != ''
        ? CircleAvatar(
          radius: 25,
          backgroundColor: unseenCount>0?Color(0xFF00E5FF):Colors.lightGreen,
          child: CircleAvatar(
            radius: 24,
          backgroundImage:
          NetworkImage(user['avater_url'])),
        )
            : const CircleAvatar(radius: 24, child: Icon(Icons.person)),
        title: Text(
        user['username'],
        style: TextStyle(
        fontWeight: unseenCount > 0
        ? FontWeight.bold
            : FontWeight.normal,color: Color(0xFFE0E0E0)
        ),
        ),
        subtitle: Text(chat['lastMessage'],style: TextStyle(color: Color(0xFF9E9E9E)),),
        trailing: unseenCount > 0
        ? Container(
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
        color: Color(0xFF00E5FF),
        shape: BoxShape.circle,
        ),
        child: Text(
        '$unseenCount',
        style: const TextStyle(
        color: Colors.black,
        fontSize: 12,
        ),
        ),
        )
            : Text(time,
        style: const TextStyle(fontSize: 9)),
          onTap: () async {
            final shouldRefresh = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  selectedUserID: user['id'],
                  selectedUsername: user['username'],
                  selectedAvaterURL: user['avater_url'],
                ),
              ),
            );

            if (shouldRefresh == true) {
              await fetchChats(); // ✅ Refresh after marking messages seen
            }
          },

        ),
      ),
    );
    },
    )
        : const Center(
    child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    Icon(Icons.chat_outlined,
    size: 100, color: Color(0xFF9E9E9E)),
    Text(
    'Your chats will appear here!',
    style: TextStyle(color: Color(0xFF9E9E9E)),
    ),
    ],
    ),
    ),
    ),
    ],
    ),

    floatingActionButton: FloatingActionButton(
          onPressed: () => _searchNode.requestFocus(),
          child: const Icon(Icons.add,color: Colors.black,),
      backgroundColor: Color(0xFFBB86FC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30)
      ),
        ),
      ),
    );
  }
}
