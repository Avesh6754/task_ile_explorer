import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import '../model/file_node.dart';
import '../service/local_data_base.dart';

class FileExploreController extends ChangeNotifier {

  late FileNode root;
  late FileNode currentNode;
  Set<String> selectedIds = {};
  FileExploreController(){
    _initMockData();
  }

  void _initMockData(){
    // Synchronous default root to avoid LateInitializationError
    root = FileNode(id: "root", name: "Root", isFolder: true);
    currentNode = root;
    notifyListeners();

    final db = DatabaseService();
    () async {
      final count = await db.countRows();
      if (count > 0) {
        final rows = await db.getAllRows();
        root = _buildTreeFromRows(rows);
        currentNode = root;
        notifyListeners();
        return;
      }
      const String mockJson = '''
      {
        "id": "root",
        "name": "Root",
        "isFolder": true,
        "children": [
          {
            "id": "1",
            "name": "Documents",
            "isFolder": true,
            "children": [
              {
                "id": "3",
                "name": "resume.pdf",
                "isFolder": false,
                "extension": "pdf"
              }
            ]
          },
          {
            "id": "2",
            "name": "Images",
            "isFolder": true,
            "children": [
              {
                "id": "4",
                "name": "holiday.jpg",
                "isFolder": false,
                "extension": "jpg"
              }
            ]
          }
        ]
      }
      ''';
      final Map<String, dynamic> data = jsonDecode(mockJson);
      root = _buildTreeFromJson(data);
      currentNode = root;
      await _insertAllToDb(root, db);
      notifyListeners();
    }();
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
  Future<void> moveNodes(FileNode destination) async {

    List<FileNode> selectedNodes = [];

    for(var id in selectedIds){

      FileNode node = _findNodeById(root, id)??FileNode(id: '', name: '', isFolder: false);

      selectedNodes.add(node);
    }

    for(var node in selectedNodes){

      if (node.id == destination.id || _isDescendant(node, destination)) {
        continue;
      }
      node.parent?.children.remove(node);

      node.parent = destination;

      destination.children.add(node);
      await DatabaseService().updateParent(node.id, destination.id);
    }

    selectedIds.clear();

    notifyListeners();
  }
  bool _isDescendant(FileNode ancestor, FileNode possibleDescendant) {
    FileNode? n = possibleDescendant.parent;
    while (n != null) {
      if (n.id == ancestor.id) return true;
      n = n.parent;
    }
    return false;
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
      final node = FileNode(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: file.name,
        isFolder: false,
        extension: extension,
        filePath: file.path,
        parent: currentNode,
      );
      currentNode.children.add(node);
      await DatabaseService().insertNode(node);
      
    }

    notifyListeners();
  }

  String extensionFromPath(String name){
    return extension(name).replaceAll(".", "");
  }
  Future<void> createFolder(String name) async {
    final newId = DateTime.now().microsecondsSinceEpoch.toString();
    final newFolder = FileNode(
      id: newId,
      name: name,
      isFolder: true,
      parent: currentNode,
    );
    currentNode.children.add(newFolder);
    await DatabaseService().insertNode(newFolder);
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
  Future<void> deleteNode(FileNode node) async {
    node.parent?.children.remove(node);
    await DatabaseService().deleteNodeCascade(node.id);
    notifyListeners();
  }
  Future<void> renameNode(FileNode node, String newName) async {
    node.name = newName;
    await DatabaseService().updateNodeName(node.id, newName);
    notifyListeners();
  }
  FileNode _buildTreeFromJson(Map<String, dynamic> json, {FileNode? parent}) {
    final node = FileNode(
      id: json['id'] as String,
      name: json['name'] as String,
      isFolder: json['isFolder'] as bool,
      extension: json['extension'] as String?,
      parent: parent,
    );
    final children = (json['children'] as List<dynamic>?) ?? [];
    for (final child in children) {
      node.children.add(_buildTreeFromJson(child as Map<String, dynamic>, parent: node));
    }
    return node;
  }
  FileNode _buildTreeFromRows(List<Map<String, Object?>> rows) {
    final byId = <String, FileNode>{};
    final parentMap = <String, String?>{};
    for (final r in rows) {
      final id = r["id"] as String;
      final node = FileNode(
        id: id,
        name: (r["name"] as String?) ?? "",
        isFolder: ((r["isFolder"] as int?) ?? 0) == 1,
        extension: r["extension"] as String?,
        filePath: r["filePath"] as String?,
      );
      byId[id] = node;
      parentMap[id] = r["parentId"] as String?;
    }
    FileNode? rootNode;
    byId.forEach((id, node) {
      final parentId = parentMap[id];
      if (parentId == null) {
        rootNode = node;
      } else {
        final parent = byId[parentId];
        if (parent != null) {
          node.parent = parent;
          parent.children.add(node);
        }
      }
    });
    return rootNode ?? byId.values.first;
  }
  Future<void> _insertAllToDb(FileNode node, DatabaseService db) async {
    await db.insertNode(node);
    for (final child in node.children) {
      await _insertAllToDb(child, db);
    }
  }
}

