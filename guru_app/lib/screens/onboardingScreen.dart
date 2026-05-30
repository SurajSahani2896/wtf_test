import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:guru_app/screens/chatListScreen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_models/models.dart';

class Onboardingscreen extends StatefulWidget {
  const Onboardingscreen({super.key});

  @override
  State<Onboardingscreen> createState() => _OnboardingscreenState();
}

class _OnboardingscreenState extends State<Onboardingscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Home"),
        centerTitle: true,
      ),
      body: SafeArea(child:
      PageView(
        children: [
          _Slide(title: 'Welcome to WTF', desc: 'Swipe next to setup profile.', onNext: () {}),
          _Slide(title: 'Track Progress Live', desc: 'Sync with elite coaches.', onNext: () {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CreateProfileScreen()));
          }),
        ],
      ),),
    );
  }


}

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});
  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  User? assignedTrainer;

  @override
  void initState() {
    super.initState();
    _fetchAndAssignTrainer();
  }

  void _fetchAndAssignTrainer() async {
    final res = await http.get(Uri.parse('http://10.0.2.2:3000/api/trainers'));
    if (res.statusCode == 200) {
      List trainers = jsonDecode(res.body);
      if (trainers.isNotEmpty) {
        setState(() => assignedTrainer = User.fromJson(trainers.first));
      }
    }
  }

  void _completeProfile() async {
    if (assignedTrainer == null) return;
    
    final dkUser = User(id: 'member_dk_01', role: 'member', name: 'DK', email: 'dk@domain.com', assignedTrainerId: assignedTrainer!.id);
    
    await http.post(
      Uri.parse('http://10.0.2.2:3000/api/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(dkUser.toJson()),
    );

    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MemberHome(user: dkUser, trainer: assignedTrainer!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: assignedTrainer == null 
          ? const CircularProgressIndicator()
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Profile Prefilled: Name: "DK"', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 12),
                Text('Auto-Assigned Trainer: ${assignedTrainer!.name}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: _completeProfile, child: const Text('Enter Workspace'))
              ],
            ),
      ),
    );
  }
}

class MemberHome extends StatelessWidget {
  final User user; final User trainer;
  const MemberHome({super.key, required this.user, required this.trainer});

  void _sendMockInteraction() async {
    // Send a message and create a call request simultaneously to test the cross-app sync pipeline
    final msg = Message(id: 'msg_${DateTime.now().millisecondsSinceEpoch}', chatId: 'chat_1', senderId: user.id, receiverId: trainer.id, text: 'Hey Coach! Quick posture check.', createdAt: DateTime.now(), status: 'sent');
    final req = CallRequest(id: 'req_${DateTime.now().millisecondsSinceEpoch}', memberId: user.id, trainerId: trainer.id, requestedAt: DateTime.now(), scheduledFor: DateTime.now().add(const Duration(days: 1)), note: 'Macro review', status: 'pending');

    await http.post(Uri.parse('http://10.0.2.2:3000/api/messages'), headers: {'Content-Type': 'application/json'}, body: jsonEncode(msg.toJson()));
    await http.post(Uri.parse('http://10.0.2.2:3000/api/requests'), headers: {'Content-Type': 'application/json'}, body: jsonEncode(req.toJson()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Member Portal')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _Card(title: 'Chat with Trainer', desc: 'Coach: ${trainer.name}', icon: Icons.chat, color: Colors.amber, onTap: (){
            Navigator.push(context, MaterialPageRoute(builder: (context)=> ChatListScreen(currentUser: trainer)));
          }),
          const SizedBox(height: 16),
          _Card(title: 'Schedule Call', desc: 'Book interactive syncs', icon: Icons.video_call, color: Colors.amber, onTap: _sendMockInteraction),
          const SizedBox(height: 16),
          _Card(title: 'My Sessions', desc: '0 completed logs', icon: Icons.fitness_center, color: Colors.indigo, onTap: () {}),
        ],
      ),
    );
  }
}


// Layout helper snippets
class _Slide extends StatelessWidget {
  final String title; final String desc; final VoidCallback onNext;
  const _Slide({required this.title, required this.desc, required this.onNext});
  @override
  Widget build(BuildContext context) => Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 12), Text(desc), const SizedBox(height: 24), ElevatedButton(onPressed: onNext, child: const Text('Continue'))]);
}

class _Card extends StatelessWidget {
  final String title; final String desc; final IconData icon; final Color color; final VoidCallback onTap;
  const _Card({required this.title, required this.desc, required this.icon, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => ListTile(tileColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)), leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(desc), trailing: const Icon(Icons.arrow_forward_ios, size: 14), onTap: onTap);
}