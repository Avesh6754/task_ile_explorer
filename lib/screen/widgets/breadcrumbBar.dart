import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/file_explore_controller.dart';

Widget breadcrumbBar(BuildContext context) {

  final controller = context.watch<FileExploreController>();

  final path = controller.getBreadcrumb();

  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: path.map((node) {

        return GestureDetector(
          onTap: (){
            controller.setCurrentNode(node);
          },
          child: Row(
            children: [
              Text(node.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(" / ")
            ],
          ),
        );

      }).toList(),
    ),
  );
}