import 'package:flutter/material.dart';
import 'package:zupppshare/models/received_file.dart';
import 'package:zupppshare/services/file_receiver_service.dart';

class FileReceiverPage extends StatefulWidget {
  const FileReceiverPage({super.key});

  @override
  State<FileReceiverPage> createState() => _FileReceiverPageState();
}

class _FileReceiverPageState extends State<FileReceiverPage> {
  final FileReceiverService _service = FileReceiverService();
  final List<ReceivedFile> _receivedFiles = [];

  @override
  void initState() {
    super.initState();
    _service.initialize(setState);
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _openFile(ReceivedFile file) async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local File Receiver'),
        actions: [
          IconButton(
            icon: Icon(_service.isRunning ? Icons.stop : Icons.play_arrow),
    
            onPressed: (){
              _service.isRunning ? _service.stopServer(setState) : _service.startServer(setState);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _service.status,
              style: TextStyle(
                color: _service.isRunning ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Access from browser: http://${_service.ipAddress}:${_service.port}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (_service.isRunning) {
                  _service.stopServer(setState);
                } else {
                  _service.startServer(setState);
                }
              },
              child: Text(_service.isRunning ? 'Stop Server' : 'Start Server'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Received Files:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Expanded(
              child: _receivedFiles.isEmpty
                  ? const Center(child: Text('No files received yet'))
                  : ListView.builder(
                      itemCount: _receivedFiles.length,
                      itemBuilder: (context, index) {
                        final file = _receivedFiles[index];
                        return ListTile(
                          title: Text(file.name),
                          subtitle: Text(
                              '${(file.size / 1024).toStringAsFixed(2)} KB - ${file.receivedTime.toString()}'),
                          onTap: () => _openFile(file),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}