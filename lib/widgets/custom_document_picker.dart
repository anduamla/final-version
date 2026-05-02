import 'dart:typed_data';
import 'package:flutter/material.dart';

class CustomDocumentPicker extends StatelessWidget {
  final String title;
  final Uint8List? imageBytes;
  final VoidCallback onTap;
  final String uploadActionText;

  const CustomDocumentPicker({
    super.key,
    required this.title,
    this.imageBytes,
    required this.onTap,
    required this.uploadActionText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: imageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(imageBytes!, fit: BoxFit.cover),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_upload_outlined, color: Colors.grey),
                      const SizedBox(height: 4),
                      Text(uploadActionText, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
