

import 'dart:io';

import 'image_cleaner.dart';

class ImageCleanerImpl implements ImageCleaner {
  @override
  Future<void> delete(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {

    }
  }
}
