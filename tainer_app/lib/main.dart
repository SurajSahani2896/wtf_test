import 'package:flutter/material.dart';
import 'package:tainer_app/screens/home.dart';
import 'package:tainer_app/screens/login.dart';
// import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tainer_app/services/sync_stream_service.dart';
import 'models/models.dart';
import 'services/sync_stream_service.dart';

final syncService = SyncStreamService();
// final syncService = SyncStreamService();

void main() async{
  syncService.startPollingPipeline();
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register Formats/Adapters
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(MessageAdapter());
  Hive.registerAdapter(CallRequestAdapter());
  Hive.registerAdapter(SessionLogAdapter());
  Hive.registerAdapter(RoomMetaAdapter());

  // 3. Open Required Database Boxes
  final userBox = await Hive.openBox<User>('users');
  final messageBox = await Hive.openBox<Message>('messages');
  final requestBox = await Hive.openBox<CallRequest>('requests');
  final sessionBox = await Hive.openBox<SessionLog>('sessions');

  // 4. Seed Trainer Data (First Run Only)
  if (userBox.isEmpty) {
    final seedTrainer = User(
      id: 'trainer_aarav_01',
      role: 'trainer',
      name: 'Aarav (Lead Trainer)',
      email: 'aarav@fitness.com',
      avatarUrl: 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?q=80&w=200',
    );
    await userBox.put(seedTrainer.id, seedTrainer);
    
    // Seed some mock pending data for structural realism on first run
    await requestBox.put('req_1', CallRequest(
      id: 'req_1',
      memberId: 'mem_1',
      trainerId: 'trainer_aarav_01',
      requestedAt: DateTime.now(),
      scheduledFor: DateTime.now().add(const Duration(days: 1)),
      note: 'Need to review my macro breakdown and posture check.',
      status: 'pending',
    ));
    
    await messageBox.put('msg_1', Message(
      id: 'msg_1',
      chatId: 'chat_mem_1',
      senderId: 'mem_1',
      receiverId: 'trainer_aarav_01',
      text: 'Hey Coach! Ready for the new workout routine?',
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      status: 'sent',
    ));
  }

  // 5. Initialize Live Reactive Stream Pipeline
  // syncService = SyncStreamService(
  //   messageBox: messageBox,
  //   requestBox: requestBox,
  //   sessionBox: sessionBox,
  // );

  runApp(const MyApp());
}

//  late String? email;
//  late String? password;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const Login(),
    );
  }
}
