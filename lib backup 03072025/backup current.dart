// import 'dart:convert';
// import 'dart:developer';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:shelf/shelf.dart';
// import 'package:path/path.dart' as path1;

// import 'package:shelf_multipart/multipart.dart';

// import 'package:shelf/shelf_io.dart' as shelf_io;

// class ServerScreen extends StatefulWidget {
//   ServerScreen({Key? key, required this.title}) : super(key: key);

//   final String title;

//   @override
//   _ServerScreenState createState() => _ServerScreenState();
// }

// class _ServerScreenState extends State<ServerScreen> {
//   // Create a server socket
//   ServerSocket? serverSocket;
//   String serverAddress = '';

//   @override
//   void initState() {
//     super.initState();
//     // Get the device's IP address
//     Future.delayed(Duration(seconds: 1),() async {
//       try {
//         await requestStoragePermission();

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
//           _startServer();
//         });
//       } catch (e) {
//         print('Error getting IP address: ${e.toString()}');
//       }
//     });
//   }

//   @override
//   void dispose() {
//     // Close the server socket
//     serverSocket?.close();
//     super.dispose();
//   }

//   Future<String> _getIPAddress() async {
//     // Get the local network interfaces
//     List<NetworkInterface> interfaces = await NetworkInterface.list();

//     // Find the first IPv4 interface with a non-null address
//     for (NetworkInterface interface in interfaces) {
//       for (InternetAddress address in interface.addresses) {
//         if (address.type == InternetAddressType.IPv4 && address.address != '0.0.0.0') {
//           return address.address;
//         }
//       }
//     }

//     // If no suitable interface found, throw an error
//     throw Exception('No valid IP address found');
//   }

//   // Future<Response> _handleFileUpload(Request request) async {
//   //   try {
//   //     print('object ${request.url} ');
//   //     if(request.url.path == 'upload.html'){
//   //
//   //       final assetPath = request.url.path;
//   //       final assetString = await rootBundle.loadString('public/upload.html');
//   //       return Response.ok(assetString, headers: {'Content-Type': 'text/html'});
//   //     }else
//   //     if(request.url.path == 'upload' && request.headers.containsKey('content-type') && request.headers['content-type']!.startsWith('multipart/form-data')){
//   //       print('uploading data');
//   //       // Parse request body to extract file data and metadata
//   //       final uploadedFile = await request
//   //           .read()
//   //           .first;
//   //       // log('request.headers  ${requestheaders['Content-Type']}');
//   //       // final filename = path1.basename(
//   //       //     request.headers['content-disposition']!.split(';')[1].split(
//   //       //         '=')[1]);
//   //
//   //       // Save file to designated location
//   //       final savedFile = File(path1.join(
//   //           '/storage/emulated/0/', 'filename.jpg'));
//   //       await savedFile.writeAsBytes(uploadedFile);
//   //
//   //       return Response.ok('File uploaded successfully');
//   //     }else
//   //     // Ensure request is a POST with multipart/form-data encoding
//   //     // if (request.method != 'POST')
//   //     {
//   //         // ||
//   //         // !request.headers.containsKey('content-type') ||
//   //         // !request.headers['content-type']!.startsWith('multipart/form-data')) {
//   //       return Response.badRequest(body: 'Invalid request type or content type');
//   //     }
//   //   } catch (error) {
//   //     print('Error handling file upload: $error');
//   //     return Response.internalServerError(body: 'Failed to upload file');
//   //   }
//   //
//   // }
//   //


//   Future<Response> _handleFileUpload(Request request) async {
//     try {
//       if (request.url.path == 'upload.html') {
//         // Serve the upload.html file
//         final assetString = await rootBundle.loadString('public/upload.html');
//         return Response.ok(assetString, headers: {'Content-Type': 'text/html'});
//       } else if (request.url.path == 'upload' &&
//           request.method == 'POST' &&
//           request.headers.containsKey('content-type') &&
//           request.headers['content-type']!.startsWith('multipart/form-data')) {
//         // Handle file upload request

//         // Parse request body to extract file data and metadata
//         final uploadedFile = await request.read().first;

//         // Determine the file name (this is just an example, adjust this logic)
//         final fileName = 'uploaded_file.png';

//         // Save file to a designated location
//         final savedFile = File(path1.join('/storage/emulated/0/', fileName));
//         await savedFile.writeAsBytes(uploadedFile);

//         return Response.ok('File uploaded successfully');
//       } else {
//         return Response.badRequest(body: 'Invalid request type or content type');
//       }
//     } catch (error) {
//       print('Error handling file upload: $error');
//       return Response.internalServerError(body: 'Failed to upload file');
//     }
//   }

//   // Future<Response> _handleFileUpload(Request request) async {
//   //   try {
//   //     if (request.url.path == 'upload.html') {
//   //       // Serve the upload.html file
//   //       final assetString = await rootBundle.loadString('public/upload.html');
//   //       return Response.ok(assetString, headers: {'Content-Type': 'text/html'});
//   //     } else   if (request.method == 'POST' && request.url.path == 'upload') {
//   //       // Get the content type header
//   //       var contentType = request.headers['content-type'];
//   //
//   //       if (contentType != null && contentType.startsWith('multipart/form-data')) {
//   //         // Process multipart/form-data
//   //         var body = await request.read().first; // Read the request body
//   //         var boundary = contentType.split('boundary=')[1]; // Extract the boundary
//   //
//   //         // Decode the body bytes
//   //         var formData = utf8.decode(await body.toList());
//   //
//   //         // Split the form data using the boundary
//   //         var parts = formData.split('--$boundary').skip(1).toList();
//   //
//   //         for (var part in parts) {
//   //           // Split each part to extract headers and content
//   //           var separatorIndex = part.indexOf('\r\n\r\n');
//   //           if (separatorIndex != -1) {
//   //             var headers = part.substring(0, separatorIndex).trim();
//   //             var content = part.substring(separatorIndex + 4).trim();
//   //
//   //             // Extract filename and content from headers
//   //             var filenameMatch = RegExp(r'filename="([^"]*)"').firstMatch(headers);
//   //             if (filenameMatch != null) {
//   //               var filename = filenameMatch.group(1);
//   //               var file = File('${(await getApplicationDocumentsDirectory()).path}/$filename');
//   //               await file.writeAsBytes(utf8.encode(content)); // Save file content
//   //             }
//   //           }
//   //         }
//   //
//   //         return Response.ok('Files uploaded successfully');
//   //       }
//   //     } else {
//   //       return Response.badRequest(body: 'Invalid request type or content type');
//   //     }
//   //   } catch (error) {
//   //     print('Error handling file upload: $error');
//   //     return Response.internalServerError(body: 'Failed to upload file');
//   //   }
//   //
//   //   return Response(404, body: 'Not Found');
//   // }
//   //
//   Future<bool> requestStoragePermission() async {
//     print('storage request ');

//     var status = await Permission.manageExternalStorage.status;
//     // var status = await Permission.storage.status;
//     print('storage request ${status}');

//     if (status.isDenied) {
//       print('storage request isDenied');

//       status = await Permission.storage.request();
//       // status = await Permission.manageExternalStorage.request();
//       print('storage request1 ${status}');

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

//       var server = await shelf_io.serve(handler, '${await _getIPAddress()}', 8080);

//       // Enable content compression
//       server.autoCompress = true;

//       print('Serving at http://${server.address.host}:${server.port}');


//     Response _echoRequest(Request request) =>
//         Response.ok('Request for "${request.url}"');
//       // serverSocket = await ServerSocket.bind('${await _getIPAddress()}', 8080);
//       // serverSocket?.listen((socket) => _handleClientConnection(socket));
//       print('File server started on $serverAddress');
//     } catch (e) {
//       print('Error starting server: ${e.toString()}');
//     }
//   }

//   void _stopServer() {
//     // Close the server socket
//     serverSocket?.close();
//     print('File server stopped');
//   }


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
