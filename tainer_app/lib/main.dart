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
