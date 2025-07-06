// // import 'package:flutter/material.dart';
// // import 'package:network_info_plus/network_info_plus.dart';
// // import 'package:flutter_ftp/flutter_ftp.dart';
// //
// // void main() => runApp(MyApp());
// //
// // class MyApp extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       title: 'Wi-Fi File Explorer',
// //       theme: ThemeData(
// //         primarySwatch: Colors.blue,
// //       ),
// //       home: MyHomePage(title: 'Wi-Fi File Explorer'),
// //     );
// //   }
// // }
// //
// // class MyHomePage extends StatefulWidget {
// //   MyHomePage({Key? key, required this.title}) : super(key: key);
// //
// //   final String title;
// //
// //   @override
// //   _MyHomePageState createState() => _MyHomePageState();
// // }
// //
// // class _MyHomePageState extends State<MyHomePage> {
// //   String ? _ipAddress = '';
// //   String ? _hostname = '';
// //   List<String> _files = [];
// //   FTPClient? _ftpClient;
// //     final NetworkInfo _networkInfo = NetworkInfo();
// //
// //
// //   void _discoverDevices() async {
// //     String ? ipAddress = await _networkInfo.getWifiIP();
// //     String ? hostname = await _networkInfo.getWifiName();
// //
// //     setState(() {
// //       _ipAddress = ipAddress;
// //       _hostname = hostname;
// //     });
// //   }
// //
// //   void _connectToTV() async {
// //     _ftpClient = FTPClient();
// //     final client = FtpClient(
// //         socketInitOptions: FtpSocketInitOptions(
// //           host: config['host'],
// //           port: config['port'],
// //         ),
// //     await _ftpClient?.connect(host: _ipAddress, user: 'anonymous', pass: 'anonymous');
// //
// //     if (_ftpClient?.isConnected == true) {
// //       _loadFiles();
// //     } else {
// //       print('Connection failed');
// //     }
// //   }
// //
// //   void _loadFiles() async {
// //     List<String> files = await _ftpClient?.list('/');
// //
// //     setState(() {
// //       _files = files;
// //     });
// //   }
// //
// //   void _downloadFile(String fileName) async {
// //     String filePath = '/storage/emulated/0/Download/$fileName';
// //     await _ftpClient?.download(fileName, filePath);
// //   }
// //
// //   void _uploadFile(String filePath) async {
// //     String fileName = filePath.split('/').last;
// //     await _ftpClient?.upload(filePath, '/$fileName');
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text(widget.title),
// //       ),
// //       body: Column(
// //         children: [
// //           Text('IP Address: $_ipAddress'),
// //           Text('Hostname: $_hostname'),
// //           ElevatedButton(
// //             onPressed: _discoverDevices,
// //             child: Text('Discover Devices'),
// //           ),
// //           ElevatedButton(
// //             onPressed: _connectToTV,
// //             child: Text('Connect to TV'),
// //           ),
// //           Expanded(
// //             child: ListView.builder(
// //               itemCount: _files.length,
// //               itemBuilder: (context, index) {
// //                 String file = _files[index];
// //                 return ListTile(
// //                   title: Text(file),
// //                   trailing: Row(
// //                     mainAxisSize: MainAxisSize.min,
// //                     children: [
// //                       ElevatedButton(
// //                         onPressed: () => _downloadFile(file),
// //                         child: Text('Download'),
// //                       ),
// //                       ElevatedButton(
// //                         onPressed: () => _uploadFile(file),
// //                         child: Text('Upload'),
// //                       ),
// //                     ],
// //                   ),
// //                 );
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// //
// //     authOptions: FtpAuthOptions(
// //       username: config['username'],
// //       password: config['password'],
// //       account: config['account'],
// //     ),
// //     logCallback: print,
// //   );
// //   await client.connect();
// //
// //   await client.currentDirectory.listNames().then(print);
// //
// //   await _getDirList(client);
// //
// //   try {
// //     client.fs.listType = ListType.MLSD;
// //     await _getDirList(client);
// //   } catch (e) {
// //     // maybe server doesn't support MLSD
// //     print(e);
// //   }
// //
// //   await client.disconnect();
// // }
// //
// // Future<void> _getDirList(FtpClient client) async {
// //   final list = await client.fs.listDirectory();
// //   list.forEach(print);
// //   for (final entry in list) {
// //     if (entry is FtpLink) {
// //       print('LinkTarget: ${entry.path} -> ${await entry.linkTarget}');
// //     }
// //   }
// // }
//
//
// //===================================================================
//
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// //
// // class ServerScreen extends StatefulWidget {
// //   @override
// //   _ServerScreenState createState() => _ServerScreenState();
// // }
// //
// // class _ServerScreenState extends State<ServerScreen> {
// //   late HttpServer _server;
// //   String _serverInfo = 'Server not started';
// //
// //   void startServer() async {
// //     try {
// //       _server = await HttpServer.bind('192.168.1.10', 8080);
// //       setState(() {
// //         _serverInfo =
// //         'Server running on IP ${_server.address} and port ${_server.port}';
// //       });
// //
// //       await for (var request in _server) {
// //         request.response.write('Hello, client! You accessed: ${request.uri}');
// //         await request.response.close();
// //       }
// //     } catch (e) {
// //       setState(() {
// //         _serverInfo = 'Error starting server: $e';
// //         print('Error starting server: $e');
// //       });
// //     }
// //   }
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     startServer();
// //   }
// //
// //   @override
// //   void dispose() {
// //     _server.close();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text('Flutter Server'),
// //       ),
// //       body: Center(
// //         child: Text(
// //           _serverInfo,
// //           textAlign: TextAlign.center,
// //         ),
// //       ),
// //     );
// //   }
// // }
//
//
// //========================================================================================
//
// // import 'dart:async';
// // import 'dart:io';
// // import 'dart:typed_data';
// //
// // import 'package:flutter/material.dart';
// // import 'package:network_info_plus/network_info_plus.dart';
// // import 'package:permission_handler/permission_handler.dart';
// //
// //
// //
// // class ServerScreen extends StatefulWidget {
// //   @override
// //   _ServerScreenState createState() => _ServerScreenState();
// // }
// //
// // class _ServerScreenState extends State<ServerScreen> {
// //   ServerSocket ? _serverSocket;
// //   final int _port = 8080;
// //   final NetworkInfo _networkInfo = NetworkInfo();
// //
// //   void startServer() async {
// //     try {
// //       _serverSocket = await ServerSocket.bind(
// //         '192.168.224.224',
// //         // '192.168.224.224',
// //         // await _networkInfo.getWifiIP(),
// //         _port,
// //       );
// //       print('Server running on port $_port');
// //
// //       _serverSocket!.listen((Socket client) {
// //         print('Client connected: ${client.remoteAddress}:${client.remotePort}');
// //         client.write('Hello from server!');
// //
// //         client.listen(
// //               (Uint8List data) {
// //             print('Received: ${String.fromCharCodes(data)}');
// //           },
// //           onDone: () {
// //             print('Client disconnected');
// //           },
// //         );
// //       });
// //       setState(() {
// //
// //       });
// //     } catch (e) {
// //       print('Error starting server: $e');
// //     }
// //   }
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     // _requestInternetPermission();
// //     startServer();
// //   }
// //
// //
// //   @override
// //   void dispose() {
// //     _serverSocket!.close();
// //     super.dispose();
// //   }
// //   // Future<void> _requestInternetPermission() async {
// //   //   if (await Permission.internet.request().isGranted) {
// //   //     startServer();
// //   //     // Permission Granted! You can start server or perform network operations here
// //   //   } else {
// //   //     // Permission Denied! Handle the denial case
// //   //   }
// //   // }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text('Flutter Server Simulation'),
// //       ),
// //       body: Center(
// //         child: Text(
// //           'Server running on port ${_serverSocket != null ? _serverSocket!.address.address : 'adf' }$_port',
// //           textAlign: TextAlign.center,
// //         ),
// //       ),
// //     );
// //   }
// // }
//
//
// //=========================================================================================================
//
// import 'dart:developer';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:shelf/shelf.dart';
// import 'package:path/path.dart' as path1;
//
// import 'package:shelf/shelf_io.dart' as shelf_io;
//
//
// class ServerScreen extends StatefulWidget {
//   ServerScreen({Key? key, required this.title}) : super(key: key);
//
//   final String title;
//
//   @override
//   _ServerScreenState createState() => _ServerScreenState();
// }
//
// class _ServerScreenState extends State<ServerScreen> {
//   // Create a server socket
//   ServerSocket? serverSocket;
//   String serverAddress = '';
//
//   @override
//   void initState() {
//     super.initState();
//     // Get the device's IP address
//     Future.delayed(Duration(seconds: 1),() async {
//       try {
//         await requestStoragePermission();
//
//         Directory ? a = await getExternalStorageDirectory();
//         Directory ? b = await getApplicationDocumentsDirectory();
//         Directory ? c = await getDownloadsDirectory();
//         Directory ? d = await getApplicationSupportDirectory();
//         print('getExternalStorageDirectory ${a!.path}');
//         print('getApplicationDocumentsDirectory ${b.path}');
//         print('getDownloadsDirectory ${c!.path}');
//         print('getApplicationSupportDirectory ${d!.path}');
//         String ipAddress = await _getIPAddress();
//         setState(() {
//           serverAddress = 'http://$ipAddress:8080';
//           print(serverAddress);
//         });
//       } catch (e) {
//         print('Error getting IP address: ${e.toString()}');
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     // Close the server socket
//     serverSocket?.close();
//     super.dispose();
//   }
//
//   Future<String> _getIPAddress() async {
//     // Get the local network interfaces
//     List<NetworkInterface> interfaces = await NetworkInterface.list();
//
//     // Find the first IPv4 interface with a non-null address
//     for (NetworkInterface interface in interfaces) {
//       for (InternetAddress address in interface.addresses) {
//         if (address.type == InternetAddressType.IPv4 && address.address != '0.0.0.0') {
//           return address.address;
//         }
//       }
//     }
//
//     // If no suitable interface found, throw an error
//     throw Exception('No valid IP address found');
//   }
//
//   Future<Response> _handleFileUpload(Request request) async {
//     try {
//       print('object ${request.url} ');
//       if(request.url.path == 'upload.html'){
//
//         final assetPath = request.url.path;
//         final assetString = await rootBundle.loadString('public/upload.html');
//         return Response.ok(assetString, headers: {'Content-Type': 'text/html'});
//       }else
//       if(request.url.path == 'upload'){
//         print('uploading data');
//         // Parse request body to extract file data and metadata
//         final uploadedFile = await request
//             .read()
//             .first;
//         // log('request.headers  ${requestheaders['Content-Type']}');
//         // final filename = path1.basename(
//         //     request.headers['content-disposition']!.split(';')[1].split(
//         //         '=')[1]);
//
//         // Save file to designated location
//         final savedFile = File(path1.join(
//             '/storage/emulated/0/', 'filename.jpg'));
//         await savedFile.writeAsBytes(uploadedFile);
//
//         return Response.ok('File uploaded successfully');
//       }else
//         // Ensure request is a POST with multipart/form-data encoding
//       if (request.method != 'POST'){
//         // ||
//         // !request.headers.containsKey('content-type') ||
//         // !request.headers['content-type']!.startsWith('multipart/form-data')) {
//         return Response.badRequest(body: 'Invalid request type or content type');
//       }else {
//         // Parse request body to extract file data and metadata
//         final uploadedFile = await request
//             .read()
//             .first;
//         final filename = path1.basename(
//             request.headers['content-disposition']!.split(';')[1].split(
//                 '=')[1]);
//
//         // Save file to designated location
//         final savedFile = File(path1.join(
//             '/storage/emulated/0/', filename));
//         await savedFile.writeAsBytes(uploadedFile);
//
//         return Response.ok('File uploaded successfully');
//       }
//     } catch (error) {
//       print('Error handling file upload: $error');
//       return Response.internalServerError(body: 'Failed to upload file');
//     }
//
//   }
//
//   void handleRequest(HttpRequest request) async {
//     // ... other request handling
//
//     if (request.uri.path == '/upload.html') {
//       // Serve the HTML file
//       // final ByteData data = await rootBundle.load('assets/images/my_image.png');
//       // return data.buffer.asUint8List();
//       final file = File('public/upload.html');
//       final response = await file.readAsString();
//       request.response.write(response);
//       await request.response.close();
//     } else {
//       // ... handle other requests
//     }
//   }
//   Future<Response> serveAsset(Request request) async {
//     final assetPath = request.url.path;
//     final assetString = await rootBundle.loadString('public/upload.html');
//     return Response.ok(assetString, headers: {'Content-Type': 'text/html'});
//   }
//   Future<bool> requestStoragePermission() async {
//     print('storage request ');
//
//     var status = await Permission.manageExternalStorage.status;
//     print('storage request ${status}');
//
//     if (status.isDenied) {
//       print('storage request isDenied');
//
//       status = await Permission.manageExternalStorage.request();
//       print('storage request1 ${status}');
//
//       // if (status.isDenied) {
//       //   // Handle denied permission
//       // }
//     }else{
//       print('storage request accepted');
//     }
//     return true;
//   }
//   void _startServer() async {
//     // Create a server socket and listen for connections
//     try {
//       // final handler = const Pipeline()
//       //     .addMiddleware(logRequests())
//       //     // .addHandler(_handleFileUpload);
//       //     .addHandler(serveAsset);
//       var handler =
//       const Pipeline().addMiddleware(logRequests()).addHandler(_handleFileUpload);
//       // const Pipeline().addMiddleware(logRequests()).addHandler(serveAsset);
//
//       var server = await shelf_io.serve(handler, '${await _getIPAddress()}', 8080);
//
//       // Enable content compression
//       server.autoCompress = true;
//
//       print('Serving at http://${server.address.host}:${server.port}');
//
//
//       Response _echoRequest(Request request) =>
//           Response.ok('Request for "${request.url}"');
//       // serverSocket = await ServerSocket.bind('${await _getIPAddress()}', 8080);
//       // serverSocket?.listen((socket) => _handleClientConnection(socket));
//       print('File server started on $serverAddress');
//     } catch (e) {
//       print('Error starting server: ${e.toString()}');
//     }
//   }
//
//   void _stopServer() {
//     // Close the server socket
//     serverSocket?.close();
//     print('File server stopped');
//   }
//
//   void _handleClientConnection(Socket clientSocket) {
//     // Receive file data from the client
//     clientSocket.listen((
//         data)async {
//       // Receive a file
//       log(data.toString());
//       Directory appDocDir = await getApplicationDocumentsDirectory();
//       File file = File('${appDocDir.path}/received_file.txt');
//       await file.writeAsBytes(data);
//       // IOWebSocketChannel channel = IOWebSocketChannel.connect('ws://server_ip:8080');
//     },
//       onDone: () {
//         // Handle connection closure
//       },
//       onError: (error) {
//         // Handle errors
//       },);
//
//     // Send a response to the client
//     clientSocket.add([1,2,3]);
//     // clientSocket.add('[SERVER] File received successfully.');
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.title),
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: <Widget>[
//             Text('File Server Address: $serverAddress'),
//             ElevatedButton(
//               onPressed: _startServer,
//               child: Text('Start Server'),
//             ),
//             ElevatedButton(
//               onPressed: _stopServer,
//               child: Text('Stop Server'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
