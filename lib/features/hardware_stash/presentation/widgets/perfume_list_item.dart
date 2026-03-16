import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/perfume.dart';

class PerfumeListItem extends StatelessWidget {
  final Perfume perfume;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const PerfumeListItem({
    super.key,
    required this.perfume,
    required this.onTap,
    required this.onDelete,
  });

  Widget _buildImage() {
    if (perfume.imagePath == null || perfume.imagePath!.isEmpty) {
      return const Icon(Icons.spa, color: Color(0xFFE91E63));
    }
    
    // Check if it's a URL (for web) or file path (for desktop/mobile)
    final isUrl = perfume.imagePath!.startsWith('http://') || 
                  perfume.imagePath!.startsWith('https://');
    
    if (kIsWeb || isUrl) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          perfume.imagePath!,
          fit: BoxFit.cover,
          width: 50,
          height: 50,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.spa, color: Color(0xFFE91E63)),
        ),
      );
    } else {
      // Desktop/Mobile with file path
      if (File(perfume.imagePath!).existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(perfume.imagePath!),
            fit: BoxFit.cover,
            width: 50,
            height: 50,
          ),
        );
      }
      return const Icon(Icons.spa, color: Color(0xFFE91E63));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Hero(
          tag: 'perfume_icon_${perfume.id}',
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _buildImage(),
          ),
        ),
        title: Text(
          perfume.name,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFC2185B)),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(perfume.brand, style: const TextStyle(color: Color(0xFFF48FB1))),
            Text('${perfume.volumeMl} ml • ${perfume.scentNotes}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Color(0xFFE91E63)),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('ยืนยันการลบ'),
                content: Text('คุณต้องการลบ "${perfume.name}" ใช่หรือไม่?'),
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
                      style: TextStyle(color: Color(0xFFE91E63)),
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
