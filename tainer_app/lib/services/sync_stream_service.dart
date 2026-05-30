import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_models/models.dart';

class SyncStreamService {
  final String serverUrl = 'http://10.0.2.2:3000/api'; // Android emulator localhost map
  
  final _msgController = StreamController<List<Message>>.broadcast();
  final _reqController = StreamController<List<CallRequest>>.broadcast();
  final _sessController = StreamController<List<SessionLog>>.broadcast();

  Stream<List<Message>> get liveMessages => _msgController.stream;
  Stream<List<CallRequest>> get liveCallRequests => _reqController.stream;
  Stream<List<SessionLog>> get liveSessions => _sessController.stream;

  void startPollingPipeline() {
    Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        final mRes = await http.get(Uri.parse('$serverUrl/messages'));
        final rRes = await http.get(Uri.parse('$serverUrl/requests'));
        final sRes = await http.get(Uri.parse('$serverUrl/sessions'));

        if (mRes.statusCode == 200) {
          final List dec = jsonDecode(mRes.body);
          _msgController.add(dec.map((e) => Message.fromJson(e)).toList());
        }
        if (rRes.statusCode == 200) {
          final List dec = jsonDecode(rRes.body);
          _reqController.add(dec.map((e) => CallRequest.fromJson(e)).toList());
        }
        if (sRes.statusCode == 200) {
          final List dec = jsonDecode(sRes.body);
          _sessController.add(dec.map((e) => SessionLog.fromJson(e)).toList());
        }
      } catch (_) {} // Gracefully catch network dropouts
    });
  }
}