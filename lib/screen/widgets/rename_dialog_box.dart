import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/file_explore_controller.dart';
import '../../model/file_node.dart';

void showRenameDialog(BuildContext context, FileNode node){

  TextEditingController controller =
  TextEditingController(text: node.name);

  showDialog(
    context: context,
    builder: (_) {

      return AlertDialog(
        title: const Text("Rename"),

        content: TextField(
          controller: controller,
        ),

        actions: [

          TextButton(
            onPressed: (){
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: (){
              context.read<FileExploreController>()
                  .renameNode(node, controller.text);

              Navigator.pop(context);
            },
            child: const Text("Save"),
          )

        ],
      );
    },
  );
}