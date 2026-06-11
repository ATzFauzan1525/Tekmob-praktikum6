import 'dart:io';
import 'package:image_picker/image_picker.dart';

class FotoService {
  static final _picker = ImagePicker();

  static Future<File?> ambilDariKamera() async {
    try {
      final hasil = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      return hasil != null ? File(hasil.path) : null;
    } catch (e) {
      throw 'Gagal membuka kamera: $e';
    }
  }

  static Future<File?> ambilDariGaleri() async {
    try {
      final hasil = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      return hasil != null ? File(hasil.path) : null;
    } catch (e) {
      throw 'Gagal membuka galeri: $e';
    }
  }
}
