
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';
import 'package:zupppshare/main.dart';

// void main() {
//   runApp(const MaterialApp(home: FileExplorerApp()));
// }

class FileExplorerApp extends StatefulWidget {
  final void Function(VoidCallback) ? parentSetState;
  const FileExplorerApp({super.key, required this.parentSetState});

  @override
  State<FileExplorerApp> createState() => _FileExplorerAppState();
}

class _FileExplorerAppState extends State<FileExplorerApp> {
  static const platform = MethodChannel('storage_paths');
  List<String> roots = [];
  Directory? currentDir;
  List<FileSystemEntity> children = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _initExplorer();
  }

  Future<void> _initExplorer() async {
    if (Platform.isAndroid) {
      await Permission.storage.request();
    }
    await _fetchRoots();
    if (roots.isNotEmpty) {
      _changeDir(Directory(roots.first));
    }
  }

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
    setState(() {});
  }

  void _changeDir(Directory dir) {
    setState(() {
      loading = true;
      currentDir = dir;
      filesuploadAt = currentDir?.path;
      if(widget.parentSetState!=null && mounted ){
        widget.parentSetState!((){});
      }
    });
    try {
      final list = dir.listSync();
      list.sort((a, b) {
        final ad = a is Directory;
        final bd = b is Directory;
        if (ad && !bd) return -1;
        if (!ad && bd) return 1;
        return a.path.toLowerCase().compareTo(b.path.toLowerCase());
      });
      setState(() {
        children = list;
        loading = false;
      });
    } catch (e) {
      setState(() {
        children = [];
        loading = false;
      });
    }
  }

  void _openEntity(FileSystemEntity entity) async {
    if (entity is Directory) {
      _changeDir(entity);
    } else {
      await OpenFile.open(entity.path);
    }
  }

  void _goUp() {
    if (currentDir == null) return;
    final parent = currentDir!.parent;
    if (parent.path != currentDir!.path) {
      _changeDir(parent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text(currentDir?.path ?? "File Explorer", overflow: TextOverflow.ellipsis),
      //   leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _goUp),
      //   actions: [
      //     if (roots.isNotEmpty)
      //       PopupMenuButton<String>(
      //         icon: const Icon(Icons.sd_storage),
      //         onSelected: (r) => _changeDir(Directory(r)),
      //         itemBuilder: (_) => roots.map((r) => PopupMenuItem(value: r, child: Text(r))).toList(),
      //       ),
      //   ],
      // ),
      body: Column(
        children: [
          // show paths
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade400, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                // Back button
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _goUp,
                ),

                // Title
                Expanded(
                  child: Text(
                    currentDir?.path ?? "File Explorer",
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),

                // Storage popup
                if (roots.isNotEmpty)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.sd_storage, color: Colors.black),
                    onSelected: (r) => _changeDir(Directory(r)),
                    itemBuilder: (_) => roots
                        .map(
                          (r) => PopupMenuItem(
                        value: r,
                        child: Text(r.contains('emulated/0') ?'Internal Storage':'External Storage${roots.indexOf(r)==0?1:roots.indexOf(r)}'),
                      ),
                    )
                        .toList(),
                  ),
              ],
            ),
          )
,
          // show paths
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: children.length,
                    itemBuilder: (context, i) {
                      final e = children[i];
                      final name = e.path.split(Platform.pathSeparator).last;
                      final isDir = e is Directory;
                      return ListTile(
                        leading: Icon(isDir ? Icons.folder : Icons.insert_drive_file),
                        title: Text(name),
                        onTap: () => _openEntity(e),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}


// <style>
//   .name-card-container {
//     display: flex;
//     flex-wrap: wrap;
//     gap: 12px;
//   }
//   .name-card {
//     padding: 14px 20px; /* Added padding */
//     border-radius: 8px;
//     background-color: #f3f3f3;
//     box-shadow: 0 2px 4px rgba(0,0,0,0.1);
//     font-weight: bold;
//     font-family: Arial, sans-serif;
//     cursor: pointer;
//     transition: transform 0.2s, background-color 0.2s;
//   }
//   .name-card:hover {
//     transform: scale(1.05);
//     background-color: #e0f7e9;
//   }
// </style>

//         <h1> avaiable Storage </h1>        
//         <!-- for available storage -->
// <div id="nameCards" class="name-card-container"></div>
//         <!-- for available storage -->

//                 <!-- for available storage -->

// <script>
//   // Your dynamic list of names
//   const names = $rootsJson;
//  <!--  const names = ["Aadil Shaikh", "John Doe", "Jane Smith", "Alex Johnson"]; -->

//   const container = document.getElementById("nameCards");

//   names.forEach(name => {
//     const card = document.createElement("div");
//     card.className = "name-card";
//     card.textContent = name;
//     container.appendChild(card);
//   });
// </script>
//         <!-- for available storage -->

