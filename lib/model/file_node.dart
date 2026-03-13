class FileNode {
  String id;
  String name;
  bool isFolder;
  String? extension;
  String? filePath;
  FileNode? parent;
  List<FileNode> children;

  FileNode({
    required this.id,
    required this.name,
    required this.isFolder,
    this.extension,
    this.filePath,
    this.parent,
    List<FileNode>? children,
  }) : children = children ?? [];
}