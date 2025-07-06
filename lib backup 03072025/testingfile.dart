
// import 'dart:async';
// import 'dart:developer' as developer;
// import 'dart:io';

// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:network_info_plus/network_info_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:web_socket_channel/io.dart';

// // Sets a platform override for desktop to avoid exceptions. See
// // https://flutter.dev/desktop#target-platform-override for more info.
// void _enablePlatformOverrideForDesktop() {
//   if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
//     debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia;
//   }
// }

// class TestingFile extends StatelessWidget {
//   const TestingFile({Key? key}) : super(key: key);

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(
//         useMaterial3: true,
//         colorSchemeSeed: const Color(0x9f4376f8),
//       ),
//       home: const MyHomePage(title: 'Flutter Demo Home Page'),
//     );
//   }
// }

// class MyHomePage extends StatefulWidget {
//   const MyHomePage({Key? key, this.title}) : super(key: key);

//   final String? title;

//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }

// class _MyHomePageState extends State<MyHomePage> {
//   String _connectionStatus = 'Unknown';
//   final NetworkInfo _networkInfo = NetworkInfo();

//   @override
//   void initState() {
//     super.initState();
//     _enablePlatformOverrideForDesktop();
//     requestPermissions();
//   }
//   Future<void> requestPermissions() async {
//     var status = await Permission.location.request();
//     if (status.isGranted) {
//       // Access WiFi information
//       _initNetworkInfo();

//     } else {
//       // Handle permission denial
//     }
//   }

//   void startwork()async{
// print('start');
//       // Access storage
//       FilePickerResult? result = await FilePicker.platform.pickFiles();
//       if (result != null) {
//         File file = File(result.files.single.path!);
//         // Send the file using the chosen protocol
//         //
//         // File file = File(filePath);
//         List<int> fileBytes = await file.readAsBytes();
//         IOWebSocketChannel channel = IOWebSocketChannel.connect(
//           'ws://${await _networkInfo.getWifiIP()}:8080',
//         );
//         channel.sink.add(fileBytes);
// // Send a file
// //         channel.sink.add(fileBytes);

//     } else {
//       // Handle permission denial
//     }



// // Client-side
// //     channel.stream.listen(
// //           (data)async {
// //         // Receive a file
// //             Directory appDocDir = await getApplicationDocumentsDirectory();
// //             File file = File('${appDocDir.path}/received_file.txt');
// //             await file.writeAsBytes(data);
// //             // IOWebSocketChannel channel = IOWebSocketChannel.connect('ws://server_ip:8080');
// //       },
// //       onDone: () {
// //         // Handle connection closure
// //       },
// //       onError: (error) {
// //         // Handle errors
// //       },
// //     );
//   }


//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('NetworkInfoPlus example1'),
//         elevation: 4,
//       ),
//       body: Center(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text(
//                 'Network info',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Text(_connectionStatus),
//             ],
//           )),
//     );
//   }

//   Future<void> _initNetworkInfo() async {
//     String? wifiName,
//         wifiBSSID,
//         wifiIPv4,
//         wifiIPv6,
//         wifiGatewayIP,
//         wifiBroadcast,
//         wifiSubmask;

//     try {
//       if (!kIsWeb && Platform.isIOS) {
//         // ignore: deprecated_member_use
//         var status = await _networkInfo.getLocationServiceAuthorization();
//         if (status == LocationAuthorizationStatus.notDetermined) {
//           // ignore: deprecated_member_use
//           status = await _networkInfo.requestLocationServiceAuthorization();
//         }
//         if (status == LocationAuthorizationStatus.authorizedAlways ||
//             status == LocationAuthorizationStatus.authorizedWhenInUse) {
//           wifiName = await _networkInfo.getWifiName();
//         } else {
//           wifiName = await _networkInfo.getWifiName();
//         }
//       } else {
//         wifiName = await _networkInfo.getWifiName();
//       }
//     } on PlatformException catch (e) {
//       developer.log('Failed to get Wifi Name', error: e);
//       wifiName = 'Failed to get Wifi Name';
//     }

//     try {
//       if (!kIsWeb && Platform.isIOS) {
//         // ignore: deprecated_member_use
//         var status = await _networkInfo.getLocationServiceAuthorization();
//         if (status == LocationAuthorizationStatus.notDetermined) {
//           // ignore: deprecated_member_use
//           status = await _networkInfo.requestLocationServiceAuthorization();
//         }
//         if (status == LocationAuthorizationStatus.authorizedAlways ||
//             status == LocationAuthorizationStatus.authorizedWhenInUse) {
//           wifiBSSID = await _networkInfo.getWifiBSSID();
//         } else {
//           wifiBSSID = await _networkInfo.getWifiBSSID();
//         }
//       } else {
//         wifiBSSID = await _networkInfo.getWifiBSSID();
//       }
//     } on PlatformException catch (e) {
//       developer.log('Failed to get Wifi BSSID', error: e);
//       wifiBSSID = 'Failed to get Wifi BSSID';
//     }

//     try {
//       wifiIPv4 = await _networkInfo.getWifiIP();
//     } on PlatformException catch (e) {
//       developer.log('Failed to get Wifi IPv4', error: e);
//       wifiIPv4 = 'Failed to get Wifi IPv4';
//     }

//     try {
//       if (!Platform.isWindows) {
//         wifiIPv6 = await _networkInfo.getWifiIPv6();
//       }
//     } on PlatformException catch (e) {
//       developer.log('Failed to get Wifi IPv6', error: e);
//       wifiIPv6 = 'Failed to get Wifi IPv6';
//     }

//     try {
//       if (!Platform.isWindows) {
//         wifiSubmask = await _networkInfo.getWifiSubmask();
//       }
//     } on PlatformException catch (e) {
//       developer.log('Failed to get Wifi submask address', error: e);
//       wifiSubmask = 'Failed to get Wifi submask address';
//     }

//     try {
//       if (!Platform.isWindows) {
//         wifiBroadcast = await _networkInfo.getWifiBroadcast();
//       }
//     } on PlatformException catch (e) {
//       developer.log('Failed to get Wifi broadcast', error: e);
//       wifiBroadcast = 'Failed to get Wifi broadcast';
//     }

//     try {
//       if (!Platform.isWindows) {
//         wifiGatewayIP = await _networkInfo.getWifiGatewayIP();
//       }
//     } on PlatformException catch (e) {
//       developer.log('Failed to get Wifi gateway address', error: e);
//       wifiGatewayIP = 'Failed to get Wifi gateway address';
//     }

//     setState(() {
//       _connectionStatus = 'Wifi Name: $wifiName\n'
//           'Wifi BSSID: $wifiBSSID\n'
//           'Wifi IPv4: $wifiIPv4\n'
//           'Wifi IPv6: $wifiIPv6\n'
//           'Wifi Broadcast: $wifiBroadcast\n'
//           'Wifi Gateway: $wifiGatewayIP\n'
//           'Wifi Submask: $wifiSubmask\n';
//     });
//     startwork();
//   }

// }