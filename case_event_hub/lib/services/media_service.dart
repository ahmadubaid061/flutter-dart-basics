import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

import 'cloudinary_service.dart';

class MediaService {
  static const _maxBytes = 50 * 1024 * 1024; // 50 MB per file

  CollectionReference<Map<String, dynamic>> get _media =>
      FirebaseFirestore.instance.collection('media');

  Stream<QuerySnapshot<Map<String, dynamic>>> forEvent(String eventId) =>
      _media.where('eventId', isEqualTo: eventId).snapshots();

  /// Returns false if nothing was picked.
  Future<bool> upload(String eventId, {bool isVideo = false}) async {
    final picker = ImagePicker();
    final picked = isVideo
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(
            source: ImageSource.gallery, maxWidth: 1600, imageQuality: 75);
    if (picked == null) return false;

    if (await picked.length() > _maxBytes) {
      throw Exception('Choose a file smaller than 50 MB');
    }

    final url = await CloudinaryService().upload(picked);
    await _media.add({
      'eventId': eventId,
      'type': isVideo ? 'video' : 'photo',
      'url': url,
      'uploadedAt': FieldValue.serverTimestamp(),
    });
    return true;
  }

  /// Removes it from the app. The file itself stays in Cloudinary.
  Future<void> remove(String mediaId) => _media.doc(mediaId).delete();
}