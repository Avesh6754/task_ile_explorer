import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_ile_explorer/screen/widgets/breadcrumbBar.dart';
import 'package:task_ile_explorer/screen/widgets/rename_dialog_box.dart';
import 'package:task_ile_explorer/screen/widgets/search_widget.dart';
import '../controller/file_explore_controller.dart';
import '../model/file_node.dart';
import '../utils/global.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FileExploreController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("File Explorer"),
        leading: controller.currentNode.parent != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  controller.navigateBack();
                },
              )
            : null,
        actions: [
          if (controller.selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.drive_file_move),
              tooltip: "Move selected",
              onPressed: () async {
                final ctrl = context.read<FileExploreController>();
                final dest = await _showMoveDialog(context);
                if (dest != null) {
                  await ctrl.moveNodes(dest);
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: FileSearchDelegate());
            },
          ),
        ],
      ),

      body: Column(
        children: [
          /// Breadcrumb Navigation
          breadcrumbBar(context),

          Expanded(
            child: ListView.builder(
              itemCount: controller.currentNode.children.length,
              itemBuilder: (context, index) {
                FileNode node = controller.currentNode.children[index];

                bool selected = controller.selectedIds.contains(node.id);

                return ListTile(
                  selected: selected,

                  leading: Icon(
                    node.isFolder ? Icons.folder : getFileIcon(node.extension),
                    color: node.isFolder ? Colors.orange : Colors.blue,
                  ),

                  title: Text(node.name),

                  onTap: () {
                    context.read<FileExploreController>().openNode(node);
                  },

                  onLongPress: () {
                    context.read<FileExploreController>().toggleSelection(node);
                  },

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: selected,
                        onChanged: (_) {
                          context
                              .read<FileExploreController>()
                              .toggleSelection(node);
                        },
                      ),
                      PopupMenuButton(
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: "rename",
                            child: Text("Rename"),
                          ),
                          PopupMenuItem(
                            value: "delete",
                            child: Text("Delete"),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == "rename") {
                            showRenameDialog(context, node);
                          }
                          if (value == "delete") {
                            context
                                .read<FileExploreController>()
                                .deleteNode(node);
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),

      /// Upload + Create Folder Buttons
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "upload",
            child: const Icon(Icons.upload_file),
            onPressed: () {
              context.read<FileExploreController>().pickFiles();
            },
          ),

          const SizedBox(height: 12),

          FloatingActionButton(
            heroTag: "folder",
            child: const Icon(Icons.create_new_folder),
            onPressed: () {
              _showCreateFolderDialog(context);
            },
          ),
        ],
      ),
    );
  }

  /// Breadcrumb Widget

  /// Create Folder Dialog
  void _showCreateFolderDialog(BuildContext context) {
    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Create Folder"),

          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "Folder name"),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                context.read<FileExploreController>().createFolder(
                  controller.text,
                );

                Navigator.pop(context);
              },
              child: const Text("Create"),
            ),
          ],
        );
      },
    );
  }

  Future<FileNode?> _showMoveDialog(BuildContext context) async {
    final ctrl = context.read<FileExploreController>();
    final folders = <FileNode>[];
    void collect(FileNode n) {
      if (n.isFolder) folders.add(n);
      for (final c in n.children) {
        collect(c);
      }
    }
    collect(ctrl.root);
    return showDialog<FileNode>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Select Destination Folder"),
          content: SizedBox(
            width: 400,
            height: 400,
            child: ListView.builder(
              itemCount: folders.length,
              itemBuilder: (_, i) {
                final f = folders[i];
                return ListTile(
                  leading: const Icon(Icons.folder, color: Colors.orange),
                  title: Text(f.name),
                  subtitle: Text(_pathFor(f)),
                  onTap: () => Navigator.pop(context, f),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text("Cancel"),
            ),
          ],
        );
      },
    );
  }

  String _pathFor(FileNode node) {
    final segments = <String>[];
    FileNode? n = node;
    while (n != null) {
      segments.insert(0, n.name);
      n = n.parent;
    }
    return segments.join(" / ");
  }
}
