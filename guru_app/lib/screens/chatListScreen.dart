import 'package:flutter/material.dart';
import 'package:guru_app/screens/conversationScreen.dart';
import 'package:shared_models/models.dart'; 
// import 'conversation_screen.dart'; //// Import the screen below

class ChatListScreen extends StatelessWidget {
  final User currentUser; // The logged-in user profile (Trainer or Member)

  const ChatListScreen({super.key, required this.currentUser});

  // Mock data representing structural chat headers
  final List<Map<String, dynamic>> mockChannels = const [
    {
      'chatId': 'chat_channel_abc',
      'otherPartyName': 'Aarav (Trainer)',
      'lastMessage': 'Hey Coach! Quick posture check.',
      'unreadCount': 3,
      'minutesAgo': 5,
      'targetId': 'member_dk_01'
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0.5,
      ),
      body: ListView.separated(
        itemCount: mockChannels.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
        itemBuilder: (context, index) {
          final channel = mockChannels[index];
          
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: currentUser.role == 'trainer' ? Colors.blue.shade100 : Colors.red.shade100,
              child: Text(channel['otherPartyName'][0], style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(channel['otherPartyName'], style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  '${channel['minutesAgo']}m ago',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                channel['lastMessage'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            trailing: channel['unreadCount'] > 0
                ? Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Text(
                      '${channel['unreadCount']}',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  )
                : const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ConversationScreen(
                    chatId: channel['chatId'],
                    currentUser: currentUser,
                    receiverId: channel['targetId'],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}