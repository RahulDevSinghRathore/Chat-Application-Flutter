import 'package:chat_app/screens/user_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';


class ChatScreen extends StatefulWidget {
  final String selectedUserID;
  final String selectedUsername;
  final String? selectedAvaterURL;

  const ChatScreen({
    required this.selectedUserID,
    required this.selectedUsername,
    required this.selectedAvaterURL,
    super.key,
  });
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> messages = [];
  String currentUserID = '';

  bool isOnline = false;
  String? lastSeen;

  late RealtimeChannel messagesChannel;
  late RealtimeChannel statusChannel;

  @override
  void initState() {
    super.initState();
    currentUserID = Supabase.instance.client.auth.currentUser!.id;
    loadMessages().then((_) => markMessagesAsSeen());
    setupRealtime(currentUserID, widget.selectedUserID);
    setupStatusRealtime();
  }

  /// 📌 Get user status from database
  Future<Map<String, dynamic>?> fetchUserStatus(String userId) async {
    final response = await Supabase.instance.client
        .from('profiles')
        .select('is_online, last_seen')
        .eq('id', userId)
        .single();
    return response;
  }

  /// 📌 Listen to real-time online/last_seen changes
  void setupStatusRealtime() {
    // Initial load
    loadStatus();

    // Subscribe to profile updates for selected user
    statusChannel = Supabase.instance.client.channel('public:profiles')
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'profiles',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,  // ✅ comparison type
          column: 'id',                       // ✅ which column
          value: widget.selectedUserID,       // ✅ value to match
        ),
        callback: (payload) {
          final updated = payload.newRecord;
          if (mounted) {
            setState(() {
              isOnline = updated['is_online'] ?? false;
              lastSeen = updated['last_seen'];
            });
          }
        },
      )
      ..subscribe();
  }

  Future<void> loadStatus() async {
    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('is_online, last_seen')
          .eq('id', widget.selectedUserID)
          .single();
      if (!mounted) return;
      setState(() {
        isOnline = data?['is_online'] ?? false;
        lastSeen = data?['last_seen'];
      });
      print('loadStatus: isOnline=$isOnline lastSeen=$lastSeen');
    } catch (e) {
      print('loadStatus error: $e');
    }
    print('DEBUG loadStatus raw lastSeen: $lastSeen');
    if (lastSeen != null) {
      final p = DateTime.parse(lastSeen!);
      print('parsed: $p, toUtc: ${p.toUtc()}, toLocal: ${p.toLocal()}');
    }

  }

  Future<void> loadMessages() async {
    final response = await Supabase.instance.client
        .from('messages')
        .select()
        .or(
      'and(sender_id.eq.$currentUserID,receiver_id.eq.${widget.selectedUserID}),'
          'and(sender_id.eq.${widget.selectedUserID},receiver_id.eq.$currentUserID)',
    )
        .order('created_at', ascending: true);

    if (!mounted) return;

    setState(() {
      messages = List<Map<String, dynamic>>.from(response);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  void setupRealtime(String currentUserID, String selectedUserID) {
    final supabase = Supabase.instance.client;

    final stream = supabase.from('messages').stream(primaryKey: ['id']);

    stream.listen((data) {
      if (!mounted) return;
      final relevantMessages = data.where((msg) =>
      (msg['sender_id'] == currentUserID &&
          msg['receiver_id'] == selectedUserID) ||
          (msg['sender_id'] == selectedUserID &&
              msg['receiver_id'] == currentUserID)).toList();

      if (relevantMessages.isNotEmpty) {
        loadMessages();
        markMessagesAsSeen();
      }
    });

    messagesChannel = supabase.channel('realtime:messages');
    messagesChannel
        .onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'messages',
      callback: (payload) {
        if (!mounted) return;
        final updated = payload.newRecord;
        final isRelevant = ((updated['sender_id'] == currentUserID &&
            updated['receiver_id'] == selectedUserID) ||
            (updated['sender_id'] == selectedUserID &&
                updated['receiver_id'] == currentUserID));
        if (isRelevant) {
          loadMessages();
        }
      },
    )
        .subscribe();
  }

  Future<void> markMessagesAsSeen() async {
    await Supabase.instance.client
        .from('messages')
        .update({'seen': true})
        .eq('receiver_id', currentUserID)
        .eq('sender_id', widget.selectedUserID)
        .eq('seen', false);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        loadMessages();
      }
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    _scrollController.dispose();
    try {
      Supabase.instance.client.removeChannel(messagesChannel);
    } catch (_) {}
    try {
      Supabase.instance.client.removeChannel(statusChannel);
    } catch (_) {}
    super.dispose();
  }

  Future<void> sendMessage() async {
    final message = messageController.text.trim();
    if (message.isEmpty) return;

    messageController.clear();

    await Supabase.instance.client.from('messages').insert({
      'sender_id': currentUserID,
      'receiver_id': widget.selectedUserID,
      'content': message,
      'created_at': DateTime.now().toIso8601String(),
    });

    await loadMessages();
  }

  String formatLastSeen(String? dbTimeIso) {
    if (dbTimeIso == null || dbTimeIso.isEmpty) return '';
    try {
      final parsed = DateTime.parse(dbTimeIso);
      // Convert to device-local time
      final local = parsed.toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(local);
    } catch (e) {
      print('formatLastSeen: failed to parse "$dbTimeIso": $e');
      return dbTimeIso;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UserProfileScreen(
                  userID: widget.selectedUserID,
                  avatarURL: widget.selectedAvaterURL,
                  userName: widget.selectedUsername,
                ),
              ),
            );
          },
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: widget.selectedAvaterURL != null &&
                    widget.selectedAvaterURL!.isNotEmpty
                    ? NetworkImage(widget.selectedAvaterURL!)
                    : null,
                child: widget.selectedAvaterURL == null ||
                    widget.selectedAvaterURL!.isEmpty
                    ? const Icon(Icons.person)
                    : null,
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.selectedUsername,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(
                    isOnline
                        ? "🟢 Online"
                        : "Last seen: ${formatLastSeen(lastSeen)}",
                    style: TextStyle(
                        fontSize: 12,
                        color: isOnline ? Colors.green : Colors.grey[400]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
          body: (messages.isEmpty)?
          Center(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      SizedBox(
                        height: 200,
                        width: 200,
                        child: Lottie.asset('assets/animations/hello_animation.json'),
                      ),
                      SizedBox(height: 10),
                      Text('Say Hi! to ${widget.selectedUsername}')
                    ],
                  ),


                  // Message Input at Bottom
                  SafeArea(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: messageController,
                              decoration: InputDecoration(
                                hintText: 'Type a message...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.lightGreenAccent.shade100,
                            child: IconButton(
                              icon: Icon(Icons.send, color: Colors.green),
                              onPressed: sendMessage,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          :Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isMe = message['sender_id'] == currentUserID;
                      final isSeen = message['seen'] == true;
                      final timestamp = DateTime.parse(message['created_at']);
                      final time = DateFormat('hh:mm a').format(timestamp);

                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 3,
                                offset: Offset(1, 1)
                              )
                            ],
                            color: isMe ? Color(0xFFA8E4A0) : Color(0xFF48872B),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(12),
                              topRight: Radius.circular(12),
                              bottomLeft: isMe ? Radius.circular(12) : Radius.circular(0),
                              bottomRight: isMe ? Radius.circular(0) : Radius.circular(12),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment:
                            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                            children: [
                              Text(
                                message['content'],
                                style: TextStyle(
                                  color: isMe?Colors.white:Colors.white
                                ),
                              ),
                              SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    DateFormat('hh:mm a').format(DateTime.parse(message['created_at'])),
                                    style: TextStyle(
                                      fontSize: 8,
                                      color: Colors.white
                                    ),
                                  ),
                                  if (isMe) SizedBox(width: 5),
                                  if (isMe)
                                    Icon(
                                      Icons.done_all, // ✅✅ double tick
                                      size: 18,
                                      color: isSeen ? Colors.lightBlueAccent : Colors.grey.shade300,
                                    )
                                ],
                              ),
                            ],
                          ),
                        ),
                      );

                    },
                  ),
                ),
                SafeArea(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: messageController,
                            decoration: InputDecoration(
                              hintText: 'Type a message...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(0xFFA8E4A0),
                          child: IconButton(
                            icon: Icon(
                              Icons.send,
                              color: Color(0xFF48872B),
                            ),
                            onPressed: sendMessage,
                          ),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        );
  }
}
