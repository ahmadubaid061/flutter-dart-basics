import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  // Fill in these two. Never put the API secret in the app.
  static const _cloudName = 'dosnhbqff';
  static const _uploadPreset = 'eventhub_uploads';

  /// Uploads a picked image or video and returns its web link.
  Future<String> upload(XFile file) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/auto/upload'),
    )
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        await file.readAsBytes(),
        filename: file.name,
      ));

    final response = await http.Response.fromStream(await request.send());
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(body['error']?['message'] ?? 'Upload failed');
    }
    return body['secure_url'] as String;
  }
}