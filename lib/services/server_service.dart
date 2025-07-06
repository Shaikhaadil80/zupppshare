import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class ServerService {
  HttpServer? _server;
  String _status = 'Server not running';
  String _ipAddress = 'Unknown';
  int _port = 8080;
  bool _isRunning = false;

  bool get isRunning => _isRunning;
  String get status => _status;
  String get ipAddress => _ipAddress;
  int get port => _port;

  Future<void> initialize() async {
    await _requestPermissions();
    await _getIpAddress();
  }

  Future<void> _requestPermissions() async {
    await Permission.storage.request();
    await Permission.manageExternalStorage.request();
  }

  Future<void> _getIpAddress() async {
    try {
      final interfaces = await NetworkInterface.list();
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (!addr.isLoopback && addr.type == InternetAddressType.IPv4) {
            _ipAddress = addr.address;
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('Error getting IP address: $e');
    }
  }

  Future<void> startServer() async {
    if (_isRunning) return;

    try {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
      _status = 'Server running on $_ipAddress:$_port';
      _isRunning = true;

      _server!.listen((HttpRequest request) async {
        if (request.method == 'GET') {
          _handleGetRequest(request);
        } else if (request.method == 'POST') {
          await _handlePostRequest(request);
        } else {
          request.response
            ..statusCode = HttpStatus.methodNotAllowed
            ..write('Method not allowed')
            ..close();
        }
      });
    } catch (e) {
      _status = 'Failed to start server: $e';
    }
  }

  void _handleGetRequest(HttpRequest request) {
    final response = request.response;
    response.headers.contentType = ContentType.html;
    response.write('''
      <!DOCTYPE html>
      <html>
      <head>
        <title>Upload File</title>
        <style>
          body { font-family: Arial, sans-serif; margin: 20px; }
          .container { max-width: 500px; margin: 0 auto; }
          form { border: 1px solid #ddd; padding: 20px; border-radius: 5px; }
          input, button { margin-top: 10px; }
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
          }
        </style>
      </head>
      <body>
        <div class="container">
          <h2>Upload File to Phone</h2>
          <form id="uploadForm" enctype="multipart/form-data">
            <input type="file" name="file" id="file" required><br>
            <button type="submit">Upload</button>
          </form>
          <div class="progress-container">
            <div id="progressBar" class="progress-bar">0%</div>
          </div>
          <div id="status" class="status"></div>
        </div>
          <script>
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
          
          try {
            const xhr = new XMLHttpRequest();
            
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
                statusDiv.textContent = 'Upload complete!';
                progressBar.style.backgroundColor = '#4CAF50';
              } else {
                statusDiv.textContent = 'Upload failed: ' + xhr.responseText;
                progressBar.style.backgroundColor = '#f44336';
              }
            };
            
            xhr.onerror = () => {
              statusDiv.textContent = 'Upload failed';
              progressBar.style.backgroundColor = '#f44336';
            };
            
            xhr.open('POST', 'http://$_ipAddress:$_port', true);
            xhr.send(formData);
            
            statusDiv.textContent = 'Upload started...';
            
          } catch (err) {
            statusDiv.textContent = 'Error: ' + err.message;
            progressBar.style.backgroundColor = '#f44336';
          }
        };
      </script>
      </body>
      </html>
    ''');
    response.close();
  }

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
        final fileName = fileNameMatch?.group(1) ?? 'uploaded_file_${DateTime.now().millisecondsSinceEpoch}';

        final Directory? externalDir = await getDownloadsDirectory();
        if (externalDir == null) {
          throw Exception('Cannot access external storage');
        }

        final appDir = Directory('/storage/emulated/0/Zuppp');
        if (!await appDir.exists()) {
          await appDir.create(recursive: true);
        }

        final filePath = '${appDir.path}/$fileName';
        final file = File(filePath);

        final fileStream = file.openWrite();
        await part.pipe(fileStream);
        await fileStream.close();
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

  Future<void> stopServer() async {
    if (_server != null) {
      await _server!.close();
      _status = 'Server stopped';
      _isRunning = false;
    }
  }

  void dispose() {
    stopServer();
  }
}