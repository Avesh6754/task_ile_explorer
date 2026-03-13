import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controller/file_explore_controller.dart';
import '../../model/file_node.dart';


class FileSearchDelegate extends SearchDelegate {

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = "";
        },
      )
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {

    final controller = context.read<FileExploreController>();

    List<FileNode> results = controller.searchNodes(query);

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {

        FileNode node = results[index];

        return ListTile(
          leading: Icon(
            node.isFolder
                ? Icons.folder
                : Icons.insert_drive_file,
          ),

          title: Text(node.name),

          subtitle: Text(_getPath(node)),

          onTap: () {

            if(node.parent != null){
              controller.setCurrentNode(node.parent!);
            }

            close(context, null);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return buildResults(context);
  }

  String _getPath(FileNode node){

    List<String> path = [];

    FileNode? current = node;

    while(current != null){
      path.insert(0, current.name);
      current = current.parent;
    }

    return path.join(" / ");
  }
}