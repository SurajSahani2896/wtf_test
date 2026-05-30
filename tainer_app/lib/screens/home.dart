import 'package:flutter/material.dart';
import 'package:shared_models/models.dart';
import 'package:tainer_app/main.dart';
import 'package:tainer_app/screens/chat.dart';
import 'package:tainer_app/screens/chatListScreen.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aarav Workspace')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16,
          children: [
            const _Tile(title: 'Members', value: '1 Active', color: Colors.indigo),
            StreamBuilder<List<Message>>(
              stream: syncService.liveMessages,
              builder: (context, snap) => _Tile(title: 'Chats', value: '${snap.data?.length ?? 0} Messages', color: Colors.amber),
            ),
            StreamBuilder<List<CallRequest>>(
              stream: syncService.liveCallRequests,
              builder: (context, snap) => _Tile(title: 'Requests', value: '${snap.data?.length ?? 0} Pending', color: Colors.amber),
            ),
            StreamBuilder<List<SessionLog>>(
              stream: syncService.liveSessions,
              builder: (context, snap) => _Tile(title: 'Sessions', value: '${snap.data?.length ?? 0} Logged', color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final String title; final String value; final Color color;
  const _Tile({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color)),
      child: GestureDetector(
        onTap: (){
          if(title == 'Chats'){
            // Navigator.push(context, MaterialPageRoute(builder: (context)=> ChatListScreen()));
          } 
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 14, color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}