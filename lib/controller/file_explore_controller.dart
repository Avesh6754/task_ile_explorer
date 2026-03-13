import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import '../model/file_node.dart';

class FileExploreController extends ChangeNotifier {

  late FileNode root;
  late FileNode currentNode;
  Set<String> selectedIds = {};
  FileExploreController(){
    _initMockData();
  }

  void _initMockData(){

    root = FileNode(
      id: "root",
      name: "Root",
      isFolder: true,
    );

    FileNode documents = FileNode(
      id: "1",
      name: "Documents",
      isFolder: true,
      parent: root,
    );

    FileNode images = FileNode(
      id: "2",
      name: "Images",
      isFolder: true,
      parent: root,
    );

    FileNode resume = FileNode(
      id: "3",
      name: "resume.pdf",
      isFolder: false,
      extension: "pdf",
      parent: documents,
    );

    documents.children.add(resume);

    root.children.addAll([documents, images]);

    currentNode = root;
  }

  void openNode(FileNode node){
    if(node.isFolder){
      currentNode=node;
      notifyListeners();
    }
  }
  void toggleSelection(FileNode node){

    if(selectedIds.contains(node.id)){
      selectedIds.remove(node.id);
    }else{
      selectedIds.add(node.id);
    }

    notifyListeners();
  }
  void navigateBack()
  {
    if(currentNode.parent != null){
      currentNode = currentNode.parent!;
      notifyListeners();
    }
  }
  void moveNodes(FileNode destination){

    List<FileNode> selectedNodes = [];

    for(var id in selectedIds){

      FileNode node = _findNodeById(root, id)??FileNode(id: '', name: '', isFolder: false);

      selectedNodes.add(node);
    }

    for(var node in selectedNodes){

      node.parent?.children.remove(node);

      node.parent = destination;

      destination.children.add(node);
    }

    selectedIds.clear();

    notifyListeners();
  }
  FileNode? _findNodeById(FileNode node, String id) {

    if(node.id == id) return node;

    for(var child in node.children){

      final result = _findNodeById(child,id);

      if(result != null) return result;
    }

    return null;
  }
  List<FileNode> searchNodes(String query){

    List<FileNode> results = [];

    void search(FileNode node){

      if(node.name
          .toLowerCase()
          .contains(query.toLowerCase())){

        results.add(node);
      }

      for(var child in node.children){
        search(child);
      }

    }

    search(root);

    return results;
  }


  Future<void> pickFiles() async {

    FilePickerResult? result =
    await FilePicker.platform.pickFiles(
      allowMultiple: true,
    );

    if(result == null) return;

    for(var file in result.files){

      String extension = extensionFromPath(file.name);

      currentNode.children.add(
        FileNode(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: file.name,
          isFolder: false,
          extension: extension,
          filePath: file.path,
          parent: currentNode,
        ),
      );
    }

    notifyListeners();
  }

  String extensionFromPath(String name){
    return extension(name).replaceAll(".", "");
  }

  void createFolder(String name){
    String newId = Random().nextInt(20).toString();
    FileNode newFolder = FileNode(
      id: newId,
      name: name,
      isFolder: true,
      parent: currentNode,
    );

    currentNode.children.add(newFolder);
    notifyListeners();
  }

  void setCurrentNode(FileNode node){
    currentNode = node;
    notifyListeners();
  }

  List<FileNode> getBreadcrumb(){

    List<FileNode> path = [];

    FileNode? node = currentNode;

    while(node != null){
      path.insert(0, node);
      node = node.parent;
    }

    return path;
  }

  void deleteNode(FileNode node){

    node.parent?.children.remove(node);

    notifyListeners();
  }
  void renameNode(FileNode node, String newName){

    node.name = newName;

    notifyListeners();
  }

}