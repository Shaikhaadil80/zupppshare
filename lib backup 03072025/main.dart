// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:zupppshare/testingfile.dart';

// import 'package:web_socket_channel/io.dart';
// import 'dart:async';
// import 'dart:developer' as developer;
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:network_info_plus/network_info_plus.dart';
// import 'package:zupppshare/networkinfo.dart';
// import 'package:web_socket_channel/web_socket_channel.dart';

// void main()async {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return Shortcuts(
//       shortcuts: <LogicalKeySet,Intent>{
//         LogicalKeySet(LogicalKeyboardKey.select): const ActivateIntent()
//       },
//       child: MaterialApp(
//         title: 'Flutter Demo',
//         theme: ThemeData(
//           // This is the theme of your application.
//           //
//           // TRY THIS: Try running your application with "flutter run". You'll see
//           // the application has a blue toolbar. Then, without quitting the app,
//           // try changing the seedColor in the colorScheme below to Colors.green
//           // and then invoke "hot reload" (save your changes or press the "hot
//           // reload" button in a Flutter-supported IDE, or press "r" if you used
//           // the command line to start the app).
//           //
//           // Notice that the counter didn't reset back to zero; the application
//           // state is not lost during the reload. To reset the state, use hot
//           // restart instead.
//           //
//           // This works for code too, not just values: Most code changes can be
//           // tested with just a hot reload.
//           colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//           useMaterial3: true,
//         ),
//         // home: ServerScreen(),
//         // home: TestingFile(),
//         home:  ServerScreen(title: 'Flutter Demo Home Page'),
//       ),
//     );
//   }
// }


// class ServerScreen1 extends StatelessWidget {
//   final WebSocketChannel channel = IOWebSocketChannel.connect('ws://192.168.1.10:8080');

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Mobile Server Simulation',
//       home: Scaffold(
//         appBar: AppBar(
//           title: Text('Mobile Server Simulation'),
//         ),
//         body: Center(
//           child: StreamBuilder(
//             stream: channel.stream,
//             builder: (BuildContext context, AsyncSnapshot snapshot) {
//               return Text(snapshot.hasData ? '${snapshot.data}' : 'No data');
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }