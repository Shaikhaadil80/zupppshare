// import 'dart:async';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:mime/mime.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Local File Receiver',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         useMaterial3: true,
//       ),
//       home: const FileReceiverPage(),
//     );
//   }
// }

// class FileReceiverPage extends StatefulWidget {
//   const FileReceiverPage({super.key});

//   @override
//   State<FileReceiverPage> createState() => _FileReceiverPageState();
// }

// class _FileReceiverPageState extends State<FileReceiverPage> {
//   HttpServer? _server;
//   String _status = 'Server not running';
//   String _ipAddress = 'Unknown';
//   int _port = 8080;
//   final List<ReceivedFile> _receivedFiles = [];
//   bool _isRunning = false;

//   @override
//   void initState() {
//     super.initState();
//     _requestPermissions();
//     _getIpAddress();
//   }

//   Future<void> _requestPermissions() async {
//     await Permission.storage.request();
//     await Permission.manageExternalStorage.request();
//   }

//   Future<void> _getIpAddress() async {
//     try {
//       final interfaces = await NetworkInterface.list();
//       for (var interface in interfaces) {
//         for (var addr in interface.addresses) {
//           if (!addr.isLoopback && addr.type == InternetAddressType.IPv4) {
//             setState(() {
//               _ipAddress = addr.address;
//             });
//             return;
//           }
//         }
//       }
//     } catch (e) {
//       debugPrint('Error getting IP address: $e');
//     }
//   }

//   Future<void> _startServer() async {
//     if (_isRunning) return;

//     try {
//       _server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
//       setState(() {
//         _status = 'Server running on $_ipAddress:$_port';
//         _isRunning = true;
//       });

//       _server!.listen((HttpRequest request) async {
//         if (request.method == 'GET') {
//           _handleGetRequest(request);
//         } else if (request.method == 'POST') {
//           await _handlePostRequest(request);
//         } else {
//           request.response
//             ..statusCode = HttpStatus.methodNotAllowed
//             ..write('Method not allowed')
//             ..close();
//         }
//       });
//     } catch (e) {
//       setState(() {
//         _status = 'Failed to start server: $e';
//       });
//     }
//   }

//   // void _handleGetRequest(HttpRequest request) {
//   //   final response = request.response;
//   //   response.headers.contentType = ContentType.html;
//   //   response.write('''
//   //     <!DOCTYPE html>
//   //     <html>
//   //     <head>
//   //       <title>Upload File</title>
//   //       <style>
//   //         body { font-family: Arial, sans-serif; margin: 20px; }
//   //         .container { max-width: 500px; margin: 0 auto; }
//   //         form { border: 1px solid #ddd; padding: 20px; border-radius: 5px; }
//   //         input, button { margin-top: 10px; }
//   //         .progress { margin-top: 10px; }
//   //       </style>
//   //     </head>
//   //     <body>
//   //       <div class="container">
//   //         <h2>Upload File to Phone</h2>
//   //         <form id="uploadForm" enctype="multipart/form-data">
//   //           <input type="file" name="file" id="file" required><br>
//   //           <button type="submit">Upload</button>
//   //         </form>
//   //         <div id="progress" class="progress"></div>
//   //       </div>
//   //       <script>
//   //         document.getElementById('uploadForm').onsubmit = async (e) => {
//   //           e.preventDefault();
//   //           const formData = new FormData();
//   //           const fileInput = document.getElementById('file');
//   //           formData.append('file', fileInput.files[0]);
            
//   //           const progressDiv = document.getElementById('progress');
//   //           progressDiv.innerHTML = 'Uploading...';
            
//   //           try {
//   //             const response = await fetch('http://${_ipAddress}:$_port', {
//   //               method: 'POST',
//   //               body: formData
//   //             });
              
//   //             if (response.ok) {
//   //               progressDiv.innerHTML = 'Upload successful!';
//   //             } else {
//   //               progressDiv.innerHTML = 'Upload failed: ' + await response.text();
//   //             }
//   //           } catch (err) {
//   //             progressDiv.innerHTML = 'Error: ' + err.message;
//   //           }
//   //         };
//   //       </script>
//   //     </body>
//   //     </html>
//   //   ''');
//   //   response.close();
//   // }
// void _handleGetRequest(HttpRequest request) {
//   final response = request.response;
//   response.headers.contentType = ContentType.html;
//   response.write('''
//     <!DOCTYPE html>
//     <html>
//     <head>
//       <title>Upload File</title>
//       <style>
//         body { font-family: Arial, sans-serif; margin: 20px; }
//         .container { max-width: 500px; margin: 0 auto; }
//         form { border: 1px solid #ddd; padding: 20px; border-radius: 5px; }
//         input, button { margin-top: 10px; }
//         .progress-container {
//           margin-top: 15px;
//           width: 100%;
//           background-color: #f1f1f1;
//           border-radius: 5px;
//         }
//         .progress-bar {
//           height: 20px;
//           border-radius: 5px;
//           background-color: #4CAF50;
//           width: 0%;
//           text-align: center;
//           line-height: 20px;
//           color: white;
//           transition: width 0.3s;
//         }
//         .status {
//           margin-top: 10px;
//           font-weight: bold;
//         }
//       </style>
//     </head>
//     <body>
//       <div class="container">
//         <h2>Upload File to Phone</h2>
//         <form id="uploadForm" enctype="multipart/form-data">
//           <input type="file" name="file" id="file" required><br>
//           <button type="submit">Upload</button>
//         </form>
//         <div class="progress-container">
//           <div id="progressBar" class="progress-bar">0%</div>
//         </div>
//         <div id="status" class="status"></div>
//       </div>
//         <script>
//     document.getElementById('uploadForm').onsubmit = async (e) => {
//       e.preventDefault();
//       const fileInput = document.getElementById('file');
//       const file = fileInput.files[0];
//       const progressBar = document.getElementById('progressBar');
//       const statusDiv = document.getElementById('status');
      
//       if (!file) {
//         statusDiv.textContent = 'Please select a file first';
//         return;
//       }
      
//       statusDiv.textContent = 'Preparing upload...';
//       progressBar.style.width = '0%';
//       progressBar.textContent = '0%';
      
//       const formData = new FormData();
//       formData.append('file', file);
      
//       try {
//         const xhr = new XMLHttpRequest();
        
//         // Progress tracking
//         xhr.upload.onprogress = (event) => {
//           if (event.lengthComputable) {
//             const percentComplete = Math.round((event.loaded / event.total) * 100);
//             progressBar.style.width = percentComplete + '%';
//             progressBar.textContent = percentComplete + '%';
//             statusDiv.textContent = 'Uploading... ' + percentComplete + '%';
//           }
//         };
        
//         xhr.onload = () => {
//           if (xhr.status === 200) {
//             statusDiv.textContent = 'Upload complete!';
//             progressBar.style.backgroundColor = '#4CAF50';
//           } else {
//             statusDiv.textContent = 'Upload failed: ' + xhr.responseText;
//             progressBar.style.backgroundColor = '#f44336';
//           }
//         };
        
//         xhr.onerror = () => {
//           statusDiv.textContent = 'Upload failed';
//           progressBar.style.backgroundColor = '#f44336';
//         };
        
//         xhr.open('POST', 'http://${_ipAddress}:$_port', true);
//         xhr.send(formData);
        
//         statusDiv.textContent = 'Upload started...';
        
//       } catch (err) {
//         statusDiv.textContent = 'Error: ' + err.message;
//         progressBar.style.backgroundColor = '#f44336';
//       }
//     };
//   </script>
//     </body>
//     </html>
//   ''');
//   response.close();
// }
  
//   Future<void> _handlePostRequest(HttpRequest request) async {
//   try {
//     final contentType = request.headers.contentType;
//     if (contentType == null || !contentType.mimeType.contains('multipart')) {
//       request.response
//         ..statusCode = HttpStatus.badRequest
//         ..write('Expected multipart content-type')
//         ..close();
//       return;
//     }

//     final boundary = contentType.parameters['boundary'] ?? '';
//     final parts = MimeMultipartTransformer(boundary).bind(request);

//     await for (final part in parts) {
//       final contentDisposition = part.headers['content-disposition'] ?? '';
//       final fileNameMatch = RegExp(r'filename="([^"]+)"')
//           .firstMatch(contentDisposition);
//       final fileName = fileNameMatch?.group(1) ?? 'uploaded_file_${DateTime.now().millisecondsSinceEpoch}';

//       // Get the external storage directory (root directory)
//       final Directory? externalDir = await getDownloadsDirectory();
//       if (externalDir == null) {
//         throw Exception('Cannot access external storage');
//       }

//       // Create app-specific folder if it doesn't exist
//       const appFolderName = 'Zuppp'; // Change this to your app's name
//       // // commented for root directory
//       // final appDir = Directory('${externalDir.path}/$appFolderName');
//       // // commented for root directory

//       final appDir = Directory('/storage/emulated/0/$appFolderName');
//       if (!await appDir.exists()) {
//         await appDir.create(recursive: true);
//       }

//       // Save the file
//       final filePath = '${appDir.path}/$fileName';
//       final file = File(filePath);

//       // Write the file
//       final fileStream = file.openWrite();
//       await part.pipe(fileStream);
//       await fileStream.close();

//       setState(() {
//         _receivedFiles.add(ReceivedFile(
//           name: fileName,
//           path: filePath,
//           size: file.lengthSync(),
//           receivedTime: DateTime.now(),
//         ));
//       });
//     }

//     request.response
//       ..statusCode = HttpStatus.ok
//       ..write('File uploaded successfully')
//       ..close();
//   } catch (e) {
//     request.response
//       ..statusCode = HttpStatus.internalServerError
//       ..write('Error uploading file: $e')
//       ..close();
//   }
// }
//   Future<void> _stopServer() async {
//     if (_server != null) {
//       await _server!.close();
//       setState(() {
//         _status = 'Server stopped';
//         _isRunning = false;
//       });
//     }
//   }

//   Future<void> _openFile(ReceivedFile file) async {
//     // You might want to use a package like 'open_file' to handle file opening
//     // For simplicity, we'll just show a dialog here
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(file.name),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Size: ${(file.size / 1024).toStringAsFixed(2)} KB'),
//             Text('Received: ${file.receivedTime.toString()}'),
//             Text('Path: ${file.path}'),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _stopServer();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Local File Receiver'),
//         actions: [
//           IconButton(
//             icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
//             onPressed: _isRunning ? _stopServer : _startServer,
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               _status,
//               style: TextStyle(
//                 color: _isRunning ? Colors.green : Colors.red,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text('Access from browser: http://$_ipAddress:$_port'),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () {
//                 if (_isRunning) {
//                   _stopServer();
//                 } else {
//                   _startServer();
//                 }
//               },
//               child: Text(_isRunning ? 'Stop Server' : 'Start Server'),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Received Files:',
//               style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//             Expanded(
//               child: _receivedFiles.isEmpty
//                   ? const Center(child: Text('No files received yet'))
//                   : ListView.builder(
//                       itemCount: _receivedFiles.length,
//                       itemBuilder: (context, index) {
//                         final file = _receivedFiles[index];
//                         return ListTile(
//                           title: Text(file.name),
//                           subtitle: Text(
//                               '${(file.size / 1024).toStringAsFixed(2)} KB - ${file.receivedTime.toString()}'),
//                           onTap: () => _openFile(file),
//                         );
//                       },
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class ReceivedFile {
//   final String name;
//   final String path;
//   final int size;
//   final DateTime receivedTime;

//   ReceivedFile({
//     required this.name,
//     required this.path,
//     required this.size,
//     required this.receivedTime,
//   });
// }