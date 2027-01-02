import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class MediaService {
  Future<void> upload(String eventId, {bool isVideo = false}) async {
    if (kIsWeb) throw UnsupportedError('Upload works on Android only');

    // 1. Pick
    final picker = ImagePicker();
    final picked = isVideo
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(
            source: ImageSource.gallery, imageQuality: 70);
    if (picked == null) return;

    // 2. Copy into the app folder
    final dir = await getApplicationDocumentsDirectory();
    final path = 'events/$eventId/'
        '${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
    final target = File(p.join(dir.path, path));
    await target.parent.create(recursive: true);
    await File(picked.path).copy(target.path);

    // 3. Record it in Firestore
    await FirebaseFirestore.instance.collection('media').add({
      'eventId': eventId,
      'type': isVideo ? 'video' : 'photo',
      'localPath': path,
      'uploadedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Returns null if the file isn't on this device.
  Future<File?> find(String path) async {
    if (kIsWeb) return null;
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, path));
    return await file.exists() ? file : null;
  }
}