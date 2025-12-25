import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:path/path.dart' as path;
import 'package:zupppshare/commonWidget.dart';
import 'package:zupppshare/directories.dart';
import 'package:zupppshare/privacypolicy.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

String ? filesuploadAt = '';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zuppp Share',
      theme: ThemeData(primarySwatch: Colors.green, useMaterial3: false),
      home: const PermissionCheck(),
    );
  }
}

class PermissionCheck extends StatefulWidget {
  const PermissionCheck({super.key});

  @override
  State<PermissionCheck> createState() => _PermissionCheckState();
}

class _PermissionCheckState extends State<PermissionCheck> {
  bool isScreen2 = false;
  @override
  void initState() {
    super.initState();
    showRequestScreen();
  }

  void showRequestScreen() async {
    if (await Permission.storage.isGranted ||
        await Permission.manageExternalStorage.isGranted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => FileReceiverPage()),
      );
    } else {}
  }

  Widget showWidgetBeforePermission() {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: MaterialButton(
              color: Colors.green.shade300,
              elevation: 5,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PrivacyPolicyPage()),
                );
              },
              child: Text(
                "Zuppp Share Privacy Policy",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                isScreen2 = true;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Text("Next"),],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget showWidgetBeforePermission2() {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Access Request", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),),
                SizedBox(height: 10,),
                Text("Allow access To Manage all files on your device"),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton(
            onPressed: ()async {
              
    if (await Permission.storage.request().isGranted ||
        await Permission.manageExternalStorage.request().isGranted) {
          
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => FileReceiverPage()),
      );
        }
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Text("Next")],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (isScreen2) {
          setState(() {
            isScreen2 = false;
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Zuppp Share')),
        body: !isScreen2
            ? showWidgetBeforePermission()
            : showWidgetBeforePermission2(),
      ),
    );
  }
}

class FileReceiverPage extends StatefulWidget {
  const FileReceiverPage({super.key});

  @override
  State<FileReceiverPage> createState() => _FileReceiverPageState();
}

class _FileReceiverPageState extends State<FileReceiverPage> {
  static const platform = MethodChannel('storage_paths');
  HttpServer? _server;
  String _status = 'Server not running';
  String _ipAddress = 'Unknown';
  int _port = 8080;
  final List<ReceivedFile> _receivedFiles = [];
  bool _isRunning = false;
  bool permissionGranted = false;
  bool showDirectory = false;
  List<String> roots = [];

  @override
  void initState() {
    super.initState();
    // Enable wakelock when the screen is initialized
    WakelockPlus.enable();
    _fetchRoots();
          _getIpAddress();

  }

  // Future<void> _requestPermissions() async {
  //   if (await Permission.storage.request().isGranted ||
  //       await Permission.manageExternalStorage.request().isGranted) {
  //     _getIpAddress();
  //   } else {
  //     _requestPermissions();
  //   }
  // }
  Future<void> _fetchRoots() async {
    if (Platform.isAndroid) {
      try {
        final result = await platform.invokeMethod<List<dynamic>>('getStoragePaths');
        roots = result?.map((e) => e.toString()).toList() ?? [];
      } on PlatformException catch (e) {
        debugPrint("Error getting storage paths: ${e.message}");
      }
    } else if (Platform.isWindows) {
      roots = Directory("/").listSync().whereType<Directory>().map((d) => d.path).toList();
    } else if (Platform.isMacOS || Platform.isLinux) {
      roots = ["/", "/media", "/mnt", "/Volumes"].where((p) => Directory(p).existsSync()).toList();
    }
    log(' available roots ${roots.toList()}');
    setState(() {});
  }
  Future<void> _getIpAddress() async {
    try {
      final interfaces = await NetworkInterface.list();
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (!addr.isLoopback && addr.type == InternetAddressType.IPv4) {
            setState(() {
              _ipAddress = addr.address;
            });
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('Error getting IP address: $e');
    }
  }

  Future<void> _startServer() async {
    if (_isRunning) return;
    _fetchRoots();
        await  _getIpAddress();

    try {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
      setState(() {
        // _status = 'Server running on $_ipAddress:$_port';
        _status = 'Server Started';
        _isRunning = true;
      });

      _server!.listen((HttpRequest request) async {
        if (request.method == 'GET') {
          if (request.uri.path == '/list') {
            await _handleListRequest(request);
          } else if (request.uri.path == '/download') {
            await _handleDownloadRequest(request);
          } else {
            _handleGetRequest(request);
            // await _handleExplorerRequest(request);
          }
        } else if (request.method == 'POST') {
          if (request.uri.path == '/delete') {
            await _handleDeleteRequest(request);
          } else {
            await _handlePostRequest(request);
          }
        } else {
          request.response
            ..statusCode = HttpStatus.methodNotAllowed
            ..write('Method not allowed')
            ..close();
        }
      });
    } catch (e) {
      setState(() {
        _status = 'Failed to start server: $e';
      });
    }
  }

  void _handleGetRequest(HttpRequest request) {
    final response = request.response;
    response.headers.contentType = ContentType.html;

    // Get requested path or use root
    final requestedPath =
        request.uri.queryParameters['path'] ??  (roots.isNotEmpty ? roots.first :'/storage/emulated/0');
    final rootsList = roots.map((r) => '''<a href="/?path=${Uri.encodeComponent(r)}">${r.contains('emulated/0')?'Internal Storage':'External Storage${roots.indexOf(r)}'}</a>''').toList();
final rootsJson = jsonEncode(rootsList);

    response.write('''
    <!DOCTYPE html>
    <html>
    <head>
      <title>Phone File Manager</title>
      <style>
      
        * { box-sizing: border-box; }
        body { 
          font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; 
          margin: 0; 
          padding: 20px; 
          background-color: #f5f5f5;
          color: #333;
        }
        .container {
          max-width: 1000px;
          margin: 0 auto;
          background: white;
          border-radius: 10px;
          box-shadow: 0 2px 10px rgba(0,0,0,0.1);
          overflow: hidden;
        }
        header {
          background: #4285f4;
          color: white;
          padding: 20px;
          text-align: center;
        }
        header h1 {
          margin: 0;
          font-size: 1.5rem;
        }
        .device-info {
          background: #f1f8ff;
          padding: 10px 20px;
          font-size: 0.9rem;
          border-bottom: 1px solid #e0e0e0;
        }
        .breadcrumb {
          padding: 15px 20px;
          background: #f9f9f9;
          border-bottom: 1px solid #eee;
          font-size: 0.9rem;
        }
        .breadcrumb a {
          color: #4285f4;
          text-decoration: none;
        }
        
        /* Upload Form Styles */
        .upload-section {
          padding: 20px;
          border-bottom: 1px solid #eee;
        }
        .upload-form {
          display: flex;
          gap: 10px;
          margin-top: 10px;
        }
        .upload-form input[type="file"] {
          flex: 1;
          padding: 8px;
          border: 1px solid #ddd;
          border-radius: 4px;
        }
        .upload-form button {
          background: #34a853;
          color: white;
          border: none;
          border-radius: 4px;
          padding: 8px 15px;
          cursor: pointer;
        }
        .progress-container {
          margin-top: 15px;
          width: 100%;
          background-color: #f1f1f1;
          border-radius: 5px;
        }
        .progress-bar {
          height: 20px;
          border-radius: 5px;
          background-color: #4CAF50;
          width: 0%;
          text-align: center;
          line-height: 20px;
          color: white;
          transition: width 0.3s;
        }
        .status {
          margin-top: 10px;
          font-weight: bold;
          text-align: center;
        }
        
        /* File Explorer Styles */
        .file-list {
          padding: 0;
          margin: 0;
        }
        .file-item {
          display: flex;
          align-items: center;
          padding: 12px 20px;
          border-bottom: 1px solid #eee;
          transition: background-color 0.2s;
        }
        .file-item:hover {
          background-color: #f8f9fa;
        }
        .file-icon {
          margin-right: 15px;
          width: 24px;
          text-align: center;
          color: #5f6368;
        }
        .file-name {
          flex: 1;
          font-size: 1rem;
        }
        .file-size {
          width: 100px;
          text-align: right;
          color: #5f6368;
          font-size: 0.9rem;
        }
        .file-actions {
          width: 120px;
          text-align: right;
        }
        .action-btn {
          background: #f1f3f4;
          border: none;
          border-radius: 4px;
          padding: 6px 12px;
          margin-left: 5px;
          cursor: pointer;
          font-size: 0.85rem;
          transition: background-color 0.2s;
        }
        .action-btn:hover {
          background: #e8eaed;
        }
        .dir-icon { color: #4285f4; }
        .file-icon-item { color: #34a853; }
        .empty-state {
          padding: 40px 20px;
          text-align: center;
          color: #5f6368;
        }
        .footer {
          padding: 15px 20px;
          text-align: center;
          font-size: 0.8rem;
          color: #5f6368;
          border-top: 1px solid #eee;
        }
        @media (max-width: 600px) {
          .file-size, .file-date { display: none; }
          .file-actions { width: auto; }
          .upload-form { flex-direction: column; }
        }
      </style>
    </head>
    <body>
      <div class="container">
        <header>
          <h1>Phone File Manager</h1>
        </header>
        
        <div class="device-info">
          Connected to: $_ipAddress | Path: $requestedPath
        </div>

        ${rootsList}

        <div class="breadcrumb">
          ${_buildBreadcrumb(requestedPath)}
        </div>
        
        <!-- File Upload Section -->
        <div class="upload-section">
          <h3>Upload File to Current Folder</h3>
          <form id="uploadForm" class="upload-form" enctype="multipart/form-data">
            <input type="file" name="file" id="file" required>
            <button type="submit">Upload</button>
          </form>
          <div class="progress-container">
            <div id="progressBar" class="progress-bar">0%</div>
          </div>
          <div id="status" class="status"></div>
        </div>
        
        <!-- File Explorer Section -->
        <ul class="file-list">
          ${_buildParentDirItem(requestedPath)}
          ${_buildFileList(requestedPath)}
        </ul>
        
        <div class="footer">
          Phone File Explorer &copy; ${DateTime.now().year}
        </div>
      </div>
      
      <script>
        // Upload functionality
        document.getElementById('uploadForm').onsubmit = async (e) => {
          e.preventDefault();
          const fileInput = document.getElementById('file');
          const file = fileInput.files[0];
          const progressBar = document.getElementById('progressBar');
          const statusDiv = document.getElementById('status');
          
          if (!file) {
            statusDiv.textContent = 'Please select a file first';
            return;
          }
          
          statusDiv.textContent = 'Preparing upload...';
          progressBar.style.width = '0%';
          progressBar.textContent = '0%';
          
          const formData = new FormData();
          formData.append('file', file);
          
          // Add current path to upload to correct directory
          const currentPath = "${requestedPath}";
          if (currentPath) {
            formData.append('path', currentPath);
          }
          
          try {
            const xhr = new XMLHttpRequest();
            
            // Progress tracking
            xhr.upload.onprogress = (event) => {
              if (event.lengthComputable) {
                const percentComplete = Math.round((event.loaded / event.total) * 100);
                progressBar.style.width = percentComplete + '%';
                progressBar.textContent = percentComplete + '%';
                statusDiv.textContent = 'Uploading... ' + percentComplete + '%';
              }
            };
            
            xhr.onload = () => {
              if (xhr.status === 200) {
                statusDiv.textContent = 'Upload complete! Reloading...';
                progressBar.style.backgroundColor = '#4CAF50';
                setTimeout(() => location.reload(), 1500);
              } else {
                statusDiv.textContent = 'Upload failed: ' + xhr.responseText;
                progressBar.style.backgroundColor = '#f44336';
              }
            };
            
            xhr.onerror = () => {
              statusDiv.textContent = 'Upload failed';
              progressBar.style.backgroundColor = '#f44336';
            };
            
            xhr.open('POST', 'http://${_ipAddress}:$_port', true);
            xhr.send(formData);
            
            statusDiv.textContent = 'Upload started...';
            
          } catch (err) {
            statusDiv.textContent = 'Error: ' + err.message;
            progressBar.style.backgroundColor = '#f44336';
          }
        };
        
        // File explorer functions
        function downloadFile(path) {
          window.open('/download?path=' + encodeURIComponent(path), '_blank');
        }
        
        function deleteItem(path, isDirectory) {
          if (confirm('Are you sure you want to delete this ' + (isDirectory ? 'folder and its contents?' : 'file?'))) {
            const form = document.createElement('form');
            form.method = 'POST';
            form.action = '/delete?path=' + encodeURIComponent(path) + '&isDirectory=' + isDirectory;
            document.body.appendChild(form);
            form.submit();
          }
        }
      </script>
    </body>
    </html>
  ''');
    response.close();
  }

  String _buildBreadcrumb(String currentPath) {
    final parts = currentPath.split('/').where((p) => p.isNotEmpty).toList();
    var breadcrumb = '<a href="/">Home</a> / ';
    var current = '';

    for (var i = 0; i < parts.length; i++) {
      current += '/' + parts[i];
      breadcrumb +=
          '<a href="/?path=${Uri.encodeComponent(current)}">${parts[i]}</a>';
      if (i < parts.length - 1) breadcrumb += ' / ';
    }

    return breadcrumb;
  }

  String _buildParentDirItem(String currentPath) {
    if (currentPath == '/storage/emulated/0') return '';

    final parts = currentPath.split('/').where((p) => p.isNotEmpty).toList();
    parts.removeLast();
    final parentPath = parts.isNotEmpty
        ? '/' + parts.join('/')
        : '/storage/emulated/0';

    return '''
    <li class="file-item">
      <div class="file-icon dir-icon">📁</div>
      <div class="file-name">
        <a href="/?path=${Uri.encodeComponent(parentPath)}">.. (Parent Directory)</a>
      </div>
      <div class="file-size"></div>
      <div class="file-actions"></div>
    </li>
  ''';
  }

  String _buildFileList(String requestedPath) {
    final directory = Directory(requestedPath);
    if (!directory.existsSync())
      return '<div class="empty-state">Directory not found</div>';

    try {
      final entities = directory.listSync();
      final contents = entities.map((entity) {
        final stat = entity.statSync();
        return {
          'name': path.basename(entity.path),
          'path': entity.path,
          'isDirectory': stat.type == FileSystemEntityType.directory,
          'size': stat.size,
          'modified': stat.modified.toString(),
        };
      }).toList();

      // Sort directories first, then files
      // contents.sort((a, b) {
      //   if (a['isDirectory'] && !b['isDirectory']) return -1;
      //   if (!a['isDirectory'] && b['isDirectory']) return 1;
      //   return a['name'].toLowerCase().compareTo(b['name'].toLowerCase());
      // });
      contents.sort((a, b) {
        final aIsDir = a['isDirectory'] as bool;
        final bIsDir = b['isDirectory'] as bool;

        if (aIsDir && !bIsDir) return -1;
        if (!aIsDir && bIsDir) return 1;

        final aName = a['name'] as String;
        final bName = b['name'] as String;
        return aName.toLowerCase().compareTo(bName.toLowerCase());
      });

      return contents.map((item) => _buildFileItem(item)).join();
    } catch (e) {
      return '<div class="empty-state">Error loading directory: $e</div>';
    }
  }

  String _buildFileItem(Map<String, dynamic> item) {
    final size = item['isDirectory']
        ? ''
        : '${(item['size'] / 1024).toStringAsFixed(2)} KB';
    final icon = item['isDirectory'] ? '📁' : '📄';
    final iconClass = item['isDirectory'] ? 'dir-icon' : 'file-icon-item';

    return '''
    <li class="file-item">
      <div class="file-icon $iconClass">$icon</div>
      <div class="file-name">
        ${item['isDirectory'] ? '<a href="/?path=${Uri.encodeComponent(item['path'])}">${item['name']}</a>' : item['name']}
      </div>
      <div class="file-size">$size</div>
      <div class="file-actions">
        ${item['isDirectory'] ? '<button class="action-btn" onclick="deleteItem(\'${item['path']}\', true)">Delete</button>' : '<button class="action-btn" onclick="downloadFile(\'${item['path']}\')">Download</button>' +'<br>'+'<br>'+ '<button class="action-btn" onclick="deleteItem(\'${item['path']}\', false)">Delete</button>'}
      </div>
    </li>
  ''';
  }

  // Future<void> _handlePostRequest(HttpRequest request) async {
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
  //       final fileNameMatch = RegExp(
  //         r'filename="([^"]+)"',
  //       ).firstMatch(contentDisposition);
  //       final fileName =
  //           fileNameMatch?.group(1) ??
  //           'uploaded_file_${DateTime.now().millisecondsSinceEpoch}';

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

  //       final appDir = Directory(filesuploadAt??'/storage/emulated/0/$appFolderName');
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
  //         _receivedFiles.add(
  //           ReceivedFile(
  //             name: fileName,
  //             path: filePath,
  //             size: file.lengthSync(),
  //             receivedTime: DateTime.now(),
  //           ),
  //         );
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

  Future<void> _handlePostRequest(HttpRequest request) async {
    try {
      final contentType = request.headers.contentType;
      if (contentType == null || !contentType.mimeType.contains('multipart')) {
        request.response
          ..statusCode = HttpStatus.badRequest
          ..write('Expected multipart content-type')
          ..close();
        return;
      }

      final boundary = contentType.parameters['boundary'] ?? '';
      final parts = MimeMultipartTransformer(boundary).bind(request);

      await for (final part in parts) {
        final contentDisposition = part.headers['content-disposition'] ?? '';
final fileNameMatch = RegExp(r'filename="([^"]+)"').firstMatch(contentDisposition);
final fileName = fileNameMatch?.group(1);

// ✅ Skip if no filename is found — prevents "uploaded_file_" dummy files
if (fileName == null || fileName.trim().isEmpty) {
  continue; // Move to next multipart part
}

// Get the external storage directory
final Directory? externalDir = await getDownloadsDirectory();
if (externalDir == null) {
  throw Exception('Cannot access external storage');
}

const appFolderName = 'Zuppp'; // Change to your app name
final appDir = Directory(filesuploadAt ?? '/storage/emulated/0/$appFolderName');
if (!await appDir.exists()) {
  await appDir.create(recursive: true);
}

final filePath = '${appDir.path}/$fileName';
final file = File(filePath);

final fileStream = file.openWrite();
await part.pipe(fileStream);
await fileStream.close();

setState(() {
  _receivedFiles.add(
    ReceivedFile(
      name: fileName,
      path: filePath,
      size: file.lengthSync(),
      receivedTime: DateTime.now(),
    ),
  );
});

      }

      request.response
        ..statusCode = HttpStatus.ok
        ..write('File uploaded successfully')
        ..close();
    } catch (e) {
      request.response
        ..statusCode = HttpStatus.internalServerError
        ..write('Error uploading file: $e')
        ..close();
    }
  }

  Future<void> _stopServer() async {
    if (_server != null) {
      await _server!.close();
      setState(() {
        _status = 'Server Stopped';
        _isRunning = false;
      });
    }
  }

  Future<void> _openFile(ReceivedFile file) async {
    // You might want to use a package like 'open_file' to handle file opening
    // For simplicity, we'll just show a dialog here
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(file.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Size: ${(file.size / 1024).toStringAsFixed(2)} KB'),
            Text('Received: ${file.receivedTime.toString()}'),
            Text('Path: ${file.path}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleExplorerRequest(HttpRequest request) async {
    final response = request.response;
    response.headers.contentType = ContentType.html;

    // Get requested path or use root
    final requestedPath =
        request.uri.queryParameters['path'] ?? '/storage/emulated/0';
    final currentDir = Directory(requestedPath);

    try {
      final entities = await currentDir.list().toList();
      final contents = await _listDirectoryContents(requestedPath);

      response.write('''
        <!DOCTYPE html>
        <html>
        <head>
          <title>Phone File Explorer</title>
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <style>
            * { box-sizing: border-box; }
            body { 
              font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; 
              margin: 0; 
              padding: 20px; 
              background-color: #f5f5f5;
              color: #333;
            }
            .container {
              max-width: 1000px;
              margin: 0 auto;
              background: white;
              border-radius: 10px;
              box-shadow: 0 2px 10px rgba(0,0,0,0.1);
              overflow: hidden;
            }
            header {
              background: #4285f4;
              color: white;
              padding: 20px;
              text-align: center;
            }
            header h1 {
              margin: 0;
              font-size: 1.5rem;
            }
            .device-info {
              background: #f1f8ff;
              padding: 10px 20px;
              font-size: 0.9rem;
              border-bottom: 1px solid #e0e0e0;
            }
            .breadcrumb {
              padding: 15px 20px;
              background: #f9f9f9;
              border-bottom: 1px solid #eee;
              font-size: 0.9rem;
            }
            .breadcrumb a {
              color: #4285f4;
              text-decoration: none;
            }
            .file-list {
              padding: 0;
              margin: 0;
            }
            .file-item {
              display: flex;
              align-items: center;
              padding: 12px 20px;
              border-bottom: 1px solid #eee;
              transition: background-color 0.2s;
            }
            .file-item:hover {
              background-color: #f8f9fa;
            }
            .file-icon {
              margin-right: 15px;
              width: 24px;
              text-align: center;
              color: #5f6368;
            }
            .file-name {
              flex: 1;
              font-size: 1rem;
            }
            .file-size {
              width: 100px;
              text-align: right;
              color: #5f6368;
              font-size: 0.9rem;
            }
            .file-actions {
              width: 120px;
              text-align: right;
            }
            .action-btn {
              background: #f1f3f4;
              border: none;
              border-radius: 4px;
              padding: 6px 12px;
              margin-left: 5px;
              cursor: pointer;
              font-size: 0.85rem;
              transition: background-color 0.2s;
            }
            .action-btn:hover {
              background: #e8eaed;
            }
            .dir-icon { color: #4285f4; }
            .file-icon { color: #34a853; }
            .back-btn {
              display: inline-block;
              margin-top: 15px;
              padding: 8px 15px;
              background: #4285f4;
              color: white;
              border: none;
              border-radius: 4px;
              cursor: pointer;
              text-decoration: none;
            }
            .empty-state {
              padding: 40px 20px;
              text-align: center;
              color: #5f6368;
            }
            .footer {
              padding: 15px 20px;
              text-align: center;
              font-size: 0.8rem;
              color: #5f6368;
              border-top: 1px solid #eee;
            }
            @media (max-width: 600px) {
              .file-size, .file-date { display: none; }
              .file-actions { width: auto; }
            }
          </style>
        </head>
        <body>
          <div class="container">
            <header>
              <h1>Phone File Explorer</h1>
            </header>
            
            <div class="device-info">
              Connected to: $_ipAddress | Path: $requestedPath
            </div>
            
            <div class="breadcrumb">
              ${_buildBreadcrumb(requestedPath)}
            </div>
            
            <ul class="file-list">
              ${_buildParentDirItem(requestedPath)}
              ${contents.map((item) => _buildFileItem(item)).join()}
            </ul>
            
            ${contents.isEmpty ? '<div class="empty-state">This folder is empty</div>' : ''}
            
            <div class="footer">
              Phone File Explorer &copy; ${DateTime.now().year}
            </div>
          </div>
          
          <script>
            function downloadFile(path) {
              window.open('/download?path=' + encodeURIComponent(path), '_blank');
            }
            
            function deleteItem(path, isDirectory) {
              if (confirm('Are you sure you want to delete this ' + (isDirectory ? 'folder and its contents?' : 'file?'))) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '/delete?path=' + encodeURIComponent(path) + '&isDirectory=' + isDirectory;
                document.body.appendChild(form);
                form.submit();
              }
            }
          </script>
        </body>
        </html>
      ''');
    } catch (e) {
      response.write('Error loading directory: $e');
    }

    response.close();
  }

  Future<List<Map<String, dynamic>>> _listDirectoryContents(
    String dirPath,
  ) async {
    final directory = Directory(dirPath);
    final List<Map<String, dynamic>> contents = [];

    try {
      final entities = await directory.list().toList();
      for (var entity in entities) {
        final stat = await entity.stat();
        contents.add({
          'name': path.basename(entity.path),
          'path': entity.path,
          'isDirectory': stat.type == FileSystemEntityType.directory,
          'size': stat.size,
          'modified': stat.modified.toString(),
        });
      }

      // Sort directories first, then files
      contents.sort((a, b) {
        if (a['isDirectory'] && !b['isDirectory']) return -1;
        if (!a['isDirectory'] && b['isDirectory']) return 1;
        return a['name'].toLowerCase().compareTo(b['name'].toLowerCase());
      });
    } catch (e) {
      debugPrint('Error listing directory: $e');
    }

    return contents;
  }

  Future<void> _handleListRequest(HttpRequest request) async {
    final dirPath =
        request.uri.queryParameters['path'] ?? '/storage/emulated/0';
    final contents = await _listDirectoryContents(dirPath);

    request.response
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(contents))
      ..close();
  }

  Future<void> _handleDownloadRequest(HttpRequest request) async {
    final filePath = Uri.decodeComponent(
      request.uri.queryParameters['path'] ?? '',
    );
    final file = File(filePath);

    if (await file.exists()) {
      request.response
        ..headers.contentType = ContentType.binary
        ..headers.add(
          'Content-Disposition',
          'attachment; filename="${path.basename(filePath)}"',
        )
        ..add(await file.readAsBytes())
        ..close();
    } else {
      request.response
        ..statusCode = HttpStatus.notFound
        ..write('File not found')
        ..close();
    }
  }

  Future<void> _handleDeleteRequest(HttpRequest request) async {
    final filePath = Uri.decodeComponent(
      request.uri.queryParameters['path'] ?? '',
    );
    final isDirectory = request.uri.queryParameters['isDirectory'] == 'true';
    final entity = isDirectory ? Directory(filePath) : File(filePath);

    try {
      if (await entity.exists()) {
        await entity.delete(recursive: true);
        final referer = request.headers.value('referer') ?? '/';
        request.response
          ..statusCode = HttpStatus.found
          ..headers.add('Location', referer)
          ..close();
      } else {
        request.response
          ..statusCode = HttpStatus.notFound
          ..write('Not found')
          ..close();
      }
    } catch (e) {
      request.response
        ..statusCode = HttpStatus.internalServerError
        ..write('Error deleting: $e')
        ..close();
    }
  }

  @override
  void dispose() {
    // Disable wakelock when the screen is disposed
    WakelockPlus.disable();
    _stopServer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zuppp Share'),
        // actions: [
        //   IconButton(
        //     icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
        //     onPressed: _isRunning ? _stopServer : _startServer,
        //   ),
        // ],
      ),
      drawer: myDrawer("Zuppp Share", context),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.black),),
                  onPressed: () {
                    if (_isRunning) {
                      _stopServer();
                    } else {
                      _startServer();
                    }
                  },
                  child: Text(_isRunning ? 'Stop Server' : 'Start Server'),
                ),
               if(_isRunning) ElevatedButton(
                 style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.black),),
                 onPressed: () {
                    showDialog(context: context, builder: (context) => AlertDialog(
                      title: Text('Scan To Go Upload URL'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Center(
                            child: Container(
                              height: 200,
                              width: 200,
                              child: QrImageView(
                                data: 'http://$_ipAddress:$_port',
                                size: 200,
                                backgroundColor: Colors.white,
                                // embeddedImage: AssetImage('assets/logo.png'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),);
                  },
                  child: Row(
                    children: [
                      Icon(Icons.qr_code),
                      Text('Show To Scanner'),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.black),),
                  onPressed: () {
                    setState(() {
                      showDirectory= !showDirectory;
                    });
                  },
                  child: Text(showDirectory ? 'Show Directory' : 'Hide Directory'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              _status,
              style: TextStyle(
                color: _isRunning ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            if(_isRunning) const SizedBox(height: 8),
            if(_isRunning) Text('Access from browser: http://$_ipAddress:$_port', style: TextStyle(color:Colors.green,fontWeight: FontWeight.bold),),
            const SizedBox(height: 16),
            Text('File Will Upload At : ${filesuploadAt??'N/A'}', style: TextStyle(color:Colors.purple,fontWeight: FontWeight.bold),),
            const SizedBox(height: 16),
if(showDirectory) Expanded(child: FileExplorerApp(parentSetState: setState,)),
            // const Text(
            //   'Received Files:',
            //   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            // ),
            // Expanded(
            //   child: _receivedFiles.isEmpty
            //       ? const Center(child: Text('No files received yet'))
            //       : ListView.builder(
            //           itemCount: _receivedFiles.length,
            //           itemBuilder: (context, index) {
            //             final file = _receivedFiles[index];
            //             return ListTile(
            //               title: Text(file.name),
            //               subtitle: Text(
            //                 '${(file.size / 1024).toStringAsFixed(2)} KB - ${file.receivedTime.toString()}',
            //               ),
            //               onTap: () => _openFile(file),
            //             );
            //           },
            //         ),
            // ),
           
            //  if(_isRunning) Expanded(child: FileExplorerPage(server: _server, ipAddress: _ipAddress)),
          
          ],
        ),
      ),
    );
  }
}

class ReceivedFile {
  final String name;
  final String path;
  final int size;
  final DateTime receivedTime;

  ReceivedFile({
    required this.name,
    required this.path,
    required this.size,
    required this.receivedTime,
  });
}

