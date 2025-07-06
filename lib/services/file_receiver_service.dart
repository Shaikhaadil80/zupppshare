import 'package:flutter/material.dart';
import 'package:zupppshare/models/received_file.dart';
import 'package:zupppshare/services/server_service.dart';

class FileReceiverService {
  final ServerService _serverService = ServerService();
  final List<ReceivedFile> _receivedFiles = [];

  bool get isRunning => _serverService.isRunning;
  String get status => _serverService.status;
  String get ipAddress => _serverService.ipAddress;
  int get port => _serverService.port;

  Future<void> initialize(setState) async {
    await _serverService.initialize();
    startServer(setState);
  }

  Future<void> startServer(setState) async {
    await _serverService.startServer();
    setState((){});
  }

  Future<void> stopServer(setState) async {
    await _serverService.stopServer();
    setState((){});
  }

  void dispose() {
    _serverService.dispose();
  }
}