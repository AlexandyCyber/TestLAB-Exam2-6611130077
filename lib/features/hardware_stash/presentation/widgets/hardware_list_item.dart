import 'dart:io';

import 'package:flutter/material.dart';

import '../../domain/entities/hardware_item.dart';

class HardwareListItem extends StatelessWidget {
  final HardwareItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const HardwareListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Hero(
          tag: 'item_icon_${item.id}',
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(8),
              image:
                  item.imagePath != null && File(item.imagePath!).existsSync()
                  ? DecorationImage(
                      image: FileImage(File(item.imagePath!)),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: item.imagePath == null || !File(item.imagePath!).existsSync()
                ? const Icon(Icons.memory, color: Colors.blue)
                : null,
          ),
        ),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('จำนวน: ${item.quantity}'),
            if (item.description.isNotEmpty)
              Text(
                item.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('ยืนยันการลบ'),
                content: Text('คุณต้องการลบ "${item.name}" ใช่หรือไม่?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('ยกเลิก'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onDelete();
                    },
                    child: const Text(
                      'ลบ',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        onTap: onTap,
      ),
    );
  }
}
