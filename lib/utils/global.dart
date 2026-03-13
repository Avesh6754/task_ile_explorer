import 'package:flutter/material.dart';

IconData getFileIcon(String? ext){

  switch(ext){

    case "pdf":
      return Icons.picture_as_pdf;

    case "jpg":
    case "jpeg":
    case "png":
      return Icons.image;

    case "doc":
    case "docx":
      return Icons.description;

    case "mp4":
      return Icons.video_file;

    case "mp3":
      return Icons.music_note;

    default:
      return Icons.insert_drive_file;
  }
}