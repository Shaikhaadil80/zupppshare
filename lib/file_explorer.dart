import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as path;



class FileExplorerPage extends StatefulWidget {
 final HttpServer? server;
 final String ? ipAddress;
 

  const FileExplorerPage({super.key, required this.server, required this.ipAddress});

  @override
  State<FileExplorerPage> createState() => _FileExplorerPageState();
}

class _FileExplorerPageState extends State<FileExplorerPage> {
  // HttpServer? _server;
  // String _status = 'Server not running';
  String _ipAddress = 'Unknown';
  // int _port = 8080;
  // bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    // _requestPermissions();
    // _getIpAddress();
_ipAddress = widget.ipAddress??"";
      widget.server!.listen((HttpRequest request) async {
        if (request.method == 'GET') {
          if (request.uri.path == '/list') {
            await _handleListRequest(request);
          } else if (request.uri.path == '/download') {
            await _handleDownloadRequest(request);
          } else {
            await _handleExplorerRequest(request);
          }
        } else if (request.method == 'POST') {
          if (request.uri.path == '/delete') {
            await _handleDeleteRequest(request);
          }
        } else {
          request.response
            ..statusCode = HttpStatus.methodNotAllowed
            ..write('Method not allowed')
            ..close();
        }
      });
  }

  // Future<void> _requestPermissions() async {
  //   await Permission.storage.request();
  //   await Permission.manageExternalStorage.request();
  // }

  // Future<void> _getIpAddress() async {
  //   try {
  //     final interfaces = await NetworkInterface.list();
  //     for (var interface in interfaces) {
  //       for (var addr in interface.addresses) {
  //         if (!addr.isLoopback && addr.type == InternetAddressType.IPv4) {
  //           setState(() {
  //             _ipAddress = addr.address;
  //           });
  //           return;
  //         }
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('Error getting IP address: $e');
  //   }
  // }

  // Future<void> _startServer() async {
  //   if (_isRunning) return;

  //   try {
  //     _server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
  //     setState(() {
  //       _status = 'Server running on $_ipAddress:$_port';
  //       _isRunning = true;
  //     });

  //     _server!.listen((HttpRequest request) async {
  //       if (request.method == 'GET') {
  //         if (request.uri.path == '/list') {
  //           await _handleListRequest(request);
  //         } else if (request.uri.path == '/download') {
  //           await _handleDownloadRequest(request);
  //         } else {
  //           await _handleExplorerRequest(request);
  //         }
  //       } else if (request.method == 'POST') {
  //         if (request.uri.path == '/delete') {
  //           await _handleDeleteRequest(request);
  //         }
  //       } else {
  //         request.response
  //           ..statusCode = HttpStatus.methodNotAllowed
  //           ..write('Method not allowed')
  //           ..close();
  //       }
  //     });
  //   } catch (e) {
  //     setState(() {
  //       _status = 'Failed to start server: $e';
  //     });
  //   }
  // }

  Future<void> _handleExplorerRequest(HttpRequest request) async {
    final response = request.response;
    response.headers.contentType = ContentType.html;
    
    // Get requested path or use root
    final requestedPath = request.uri.queryParameters['path'] ?? '/storage/emulated/0';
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

  Future<List<Map<String, dynamic>>> _listDirectoryContents(String dirPath) async {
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

  String _buildBreadcrumb(String currentPath) {
    final parts = currentPath.split('/').where((p) => p.isNotEmpty).toList();
    var breadcrumb = '<a href="/">Home</a> / ';
    var current = '';
    
    for (var i = 0; i < parts.length; i++) {
      current += '/' + parts[i];
      breadcrumb += '<a href="/?path=${Uri.encodeComponent(current)}">${parts[i]}</a>';
      if (i < parts.length - 1) breadcrumb += ' / ';
    }
    
    return breadcrumb;
  }

  String _buildParentDirItem(String currentPath) {
    if (currentPath == '/storage/emulated/0') return '';
    
    final parts = currentPath.split('/').where((p) => p.isNotEmpty).toList();
    parts.removeLast();
    final parentPath = parts.isNotEmpty ? '/' + parts.join('/') : '/storage/emulated/0';
    
    return '''
      <li class="file-item">
        <div class="file-icon">📁</div>
        <div class="file-name">
          <a href="/?path=${Uri.encodeComponent(parentPath)}">.. (Parent Directory)</a>
        </div>
        <div class="file-size"></div>
        <div class="file-actions"></div>
      </li>
    ''';
  }

  String _buildFileItem(Map<String, dynamic> item) {
    final size = item['isDirectory'] ? '' : '${(item['size'] / 1024).toStringAsFixed(2)} KB';
    final icon = item['isDirectory'] ? '📁' : '📄';
    final iconClass = item['isDirectory'] ? 'dir-icon' : 'file-icon';
    
    return '''
      <li class="file-item">
        <div class="file-icon $iconClass">$icon</div>
        <div class="file-name">
          ${item['isDirectory'] 
            ? '<a href="/?path=${Uri.encodeComponent(item['path'])}">${item['name']}</a>' 
            : item['name']}
        </div>
        <div class="file-size">$size</div>
        <div class="file-actions">
          ${item['isDirectory'] 
            ? '<button class="action-btn" onclick="deleteItem(\'${item['path']}\', true)">Delete</button>' 
            : '<button class="action-btn" onclick="downloadFile(\'${item['path']}\')">Download</button>' +
              '<button class="action-btn" onclick="deleteItem(\'${item['path']}\', false)">Delete</button>'}
        </div>
      </li>
    ''';
  }

  Future<void> _handleListRequest(HttpRequest request) async {
    final dirPath = request.uri.queryParameters['path'] ?? '/storage/emulated/0';
    final contents = await _listDirectoryContents(dirPath);
    
    request.response
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(contents))
      ..close();
  }

  Future<void> _handleDownloadRequest(HttpRequest request) async {
    final filePath = Uri.decodeComponent(request.uri.queryParameters['path'] ?? '');
    final file = File(filePath);

    if (await file.exists()) {
      request.response
        ..headers.contentType = ContentType.binary
        ..headers.add('Content-Disposition', 'attachment; filename="${path.basename(filePath)}"')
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
    final filePath = Uri.decodeComponent(request.uri.queryParameters['path'] ?? '');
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

  // Future<void> _stopServer() async {
  //   if (_server != null) {
  //     await _server!.close();
  //     setState(() {
  //       _status = 'Server stopped';
  //       _isRunning = false;
  //     });
  //   }
  // }

  // @override
  // void dispose() {
  //   _stopServer();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Phone File Explorer'),
      //   actions: [
      //     IconButton(
      //       icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
      //       onPressed: _isRunning ? _stopServer : _startServer,
      //     ),
      //   ],
      // ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card(
            //   child: Padding(
            //     padding: const EdgeInsets.all(20.0),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Text(
            //           _status,
            //           style: TextStyle(
            //             fontSize: 18,
            //             color: _isRunning ? Colors.green : Colors.red,
            //             fontWeight: FontWeight.bold,
            //           ),
            //         ),
            //         const SizedBox(height: 10),
            //         Text(
            //           'Access from browser: http://$_ipAddress:$_port',
            //           style: const TextStyle(fontSize: 16),
            //         ),
            //         const SizedBox(height: 20),
            //         ElevatedButton.icon(
            //           icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
            //           label: Text(_isRunning ? 'Stop Server' : 'Start Server'),
            //           onPressed: _isRunning ? _stopServer : _startServer,
            //           style: ElevatedButton.styleFrom(
            //             padding: const EdgeInsets.symmetric(vertical: 15),
            //           ),
            //         ),
            //       ],
            //     ),
            //   ),
            // ),
            const SizedBox(height: 20),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to Use:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text('1. Connect your laptop and phone to the same Wi-Fi network'),
                    Text('2. Start the server on your phone'),
                    Text('3. Open the provided URL in your laptop browser'),
                    Text('4. Explore your phone storage without USB!'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}