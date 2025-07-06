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