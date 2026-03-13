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

                  trailing: PopupMenuButton(
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: "rename",
                        child: Text("Rename"),
                      ),
                      const PopupMenuItem(
                        value: "delete",
                        child: Text("Delete"),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == "rename") {
                        showRenameDialog(context, node);
                      }

                      if (value == "delete") {
                        context.read<FileExploreController>().deleteNode(node);
                      }
                    },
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
}
