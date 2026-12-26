import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/photo.dart';

class PhotoService {
  static const _table = 'photos';
  static const _bucket = 'photos';

  SupabaseClient get _client => Supabase.instance.client;

  Stream<List<Photo>> streamPhotos() {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(_fromRow).toList());
  }

  Future<List<Photo>> getPhotos({String? keyword}) async {
    var query = _client.from(_table).select();
    if (keyword != null && keyword.trim().isNotEmpty) {
      query = query.ilike('title', '%${keyword.trim()}%');
    }
    final rows = await query.order('created_at', ascending: false);
    return rows.map(_fromRow).toList();
  }

  Future<Photo> createPhoto({
    required String title,
    String? description,
    required XFile image,
  }) async {
    final path = await _upload(image);
    try {
      final row = await _client
          .from(_table)
          .insert({
            'title': title,
            'description': description,
            'image_url': _client.storage.from(_bucket).getPublicUrl(path),
            'image_path': path,
          })
          .select()
          .single();
      return _fromRow(row);
    } catch (e) {
      // Hapus file yang sudah terunggah jika penyimpanan data gagal.
      await _client.storage.from(_bucket).remove([path]);
      rethrow;
    }
  }

  Future<Photo> updatePhoto({
    required Photo photo,
    required String title,
    String? description,
    XFile? newImage,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'description': description,
    };

    String? newPath;
    if (newImage != null) {
      newPath = await _upload(newImage);
      data['image_url'] = _client.storage.from(_bucket).getPublicUrl(newPath);
      data['image_path'] = newPath;
    }

    final Map<String, dynamic> row;
    try {
      row = await _client
          .from(_table)
          .update(data)
          .eq('id', photo.id)
          .select()
          .single();
    } catch (e) {
      if (newPath != null) {
        await _client.storage.from(_bucket).remove([newPath]);
      }
      rethrow;
    }

    // Gambar lama dihapus setelah data berhasil diperbarui.
    if (newPath != null) {
      await _client.storage.from(_bucket).remove([photo.imagePath]);
    }
    return _fromRow(row);
  }

  Future<void> deletePhoto(Photo photo) async {
    await _client.from(_table).delete().eq('id', photo.id);
    await _client.storage.from(_bucket).remove([photo.imagePath]);
  }

  Future<String> _upload(XFile image) async {
    final ext = image.name.split('.').last.toLowerCase();
    final path = '${DateTime.now().microsecondsSinceEpoch}.$ext';
    await _client.storage.from(_bucket).uploadBinary(
          path,
          await image.readAsBytes(),
          fileOptions: FileOptions(contentType: image.mimeType),
        );
    return path;
  }

  Photo _fromRow(Map<String, dynamic> row) {
    return Photo(
      id: row['id'] as int,
      title: row['title'] as String,
      description: row['description'] as String?,
      imageUrl: row['image_url'] as String,
      imagePath: row['image_path'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
