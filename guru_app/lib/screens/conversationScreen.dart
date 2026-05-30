import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_models/models.dart';

class ConversationScreen extends StatefulWidget {
  final String chatId;
  final User currentUser;
  final String receiverId;

  const ConversationScreen({
    super.key,
    required this.chatId,
    required this.currentUser,
    required this.receiverId,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final List<Message> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  Timer? _pollingTimer;
  bool _isTyping = false;
  final String _apiUrl = 'http://10.0.2.2:3000/api/messages';

  @override
  void initState() {
    super.initState();
    _fetchHistory();
    // Establish synchronization polling engine loop (1.5s refresh pace)
    _pollingTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) => _fetchHistory());
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Pull down data history array matrices
  Future<void> _fetchHistory() async {
    try {
      final res = await http.get(Uri.parse('$_apiUrl?chatId=${widget.chatId}'));
      if (res.statusCode == 200) {
        final List parsed = jsonDecode(res.body);
        final fetchedMsgs = parsed.map((e) => Message.fromJson(e)).toList();

        if (mounted) {
          setState(() {
            _messages.clear();
            _messages.addAll(fetchedMsgs);
          });
          // Perform structural check updates if unread data strings hit the viewing window
          _markMessagesAsRead();
        }
      }
    } catch (_) {}
  }

  void _markMessagesAsRead() {
    for (var msg in _messages) {
      if (msg.receiverId == widget.currentUser.id && msg.status != 'read') {
        msg.status = 'read';
        // Fire remote patch status to server tracking schema engine array
        http.post(
          Uri.parse('$_apiUrl/update-status'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'id': msg.id, 'status': 'read'}),
        );
      }
    }
  }

  // Pipeline dispatch method sequence blocks
  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    _inputController.clear();

    final localMsg = Message(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: widget.chatId,
      senderId: widget.currentUser.id,
      receiverId: widget.receiverId,
      text: text,
      createdAt: DateTime.now(),
      status: 'sending',
    );

    // Optimistic UI Update: Render right away locally
    setState(() {
      _messages.add(localMsg);
    });
    _scrollToBottom();

    // Fire network payload package to central core engine Node base
    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(localMsg.toJson()),
      );

print("data from backend ${jsonDecode(response.body)}");
      if (response.statusCode == 201) {
        setState(() {
          localMsg.status = 'sent';
        });
      }
    } catch (_) {}

    // Simulated Typing Echo Machine (400-800ms pipeline delay loop)
    _simulateOpponentTyping();
  }

  void _simulateOpponentTyping() {
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _isTyping = true);
      _scrollToBottom();
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(
            Message(
              id: 'echo_${DateTime.now().millisecondsSinceEpoch}',
              chatId: widget.chatId,
              senderId: widget.receiverId,
              receiverId: widget.currentUser.id,
              text: 'Got it! Working on updates now.',
              createdAt: DateTime.now(),
              status: 'read',
            ),
          );
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Theme colors matching user access rules
    final bool isTrainer = widget.currentUser.role == 'member';
    final Color memberColor = Colors.blue.shade600;
    final Color trainerColor = Colors.red.shade600;

    return Scaffold(
      appBar: AppBar(
        title: Text(isTrainer ?  'Coach Workspace (Aarav)' : 'Member Workspace (DK)' ),
      ),
      body: Column(
        children: [
          // Message Container Panel
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchHistory,
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length && _isTyping) {
                    return _buildTypingIndicator();
                  }

                  final msg = _messages[index];
                  final bool isMe = msg.senderId == widget.currentUser.id;

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isMe 
                            ? (isTrainer ? trainerColor : memberColor) 
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(12),
                          topRight: const Radius.circular(12),
                          bottomLeft: Radius.circular(isMe ? 12 : 0),
                          bottomRight: Radius.circular(isMe ? 0 : 12),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              msg.text,
                              style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (isMe) _buildStatusTick(msg.status),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Quick Replies Smart Bar Chips Layout
          _buildQuickRepliesBar(),

          // Text Field Entry Input Drawer Controls
          _buildInputField(),
        ],
      ),
    );
  }

  Widget _buildStatusTick(String status) {
    if (status == 'sending') {
      return const Icon(Icons.access_time, size: 12, color: Colors.white70);
    }
    return Icon(
      status == 'read' ? Icons.done_all : Icons.done,
      size: 13,
      color: status == 'read' ? Colors.greenAccent : Colors.white70,
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
        child: const Text('Typing...', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black54)),
      ),
    );
  }

  Widget _buildQuickRepliesBar() {
    final List<String> chips = ['Got it 👍', 'Can we talk at 6?', 'Share plan?'];
    return Container(
      height: 48,
      color: Colors.grey.shade50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: chips.map((replyText) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: ActionChip(
            label: Text(replyText, style: const TextStyle(fontSize: 13)),
            backgroundColor: Colors.white,
            shape: StadiumBorder(side: BorderSide(color: Colors.grey.shade300)),
            onPressed: () => _sendMessage(replyText),
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              decoration: InputDecoration(
                hintText: 'Type your message...',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                fillColor: Colors.grey.shade100,
                filled: true,
              ),
              onSubmitted: _sendMessage,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blue),
            onPressed: () => _sendMessage(_inputController.text),
          ),
        ],
      ),
    );
  }
}