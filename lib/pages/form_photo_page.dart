import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/photo.dart';
import '../services/services.dart';

class FormPhotoPage extends StatefulWidget {
  final Photo? photo; // null = mode tambah, terisi = mode edit
  const FormPhotoPage({super.key, this.photo});

  @override
  State<FormPhotoPage> createState() => _FormPhotoPageState();
}

class _FormPhotoPageState extends State<FormPhotoPage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _title;
  late final TextEditingController _description;

  XFile? _image;
  Uint8List? _preview;
  bool _loading = false;

  bool get _isEdit => widget.photo != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.photo?.title ?? '');
    _description =
        TextEditingController(text: widget.photo?.description ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null) return; // pengguna batal memilih
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _image = file;
        _preview = bytes;
      });
    } catch (e) {
      if (mounted) _showMessage('Gagal mengambil foto: $e');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEdit && _image == null) {
      _showMessage('Pilih foto terlebih dahulu');
      return;
    }

    setState(() => _loading = true);
    try {
      final title = _title.text.trim();
      final text = _description.text.trim();
      final description = text.isEmpty ? null : text;

      if (_isEdit) {
        await photoService.updatePhoto(
          photo: widget.photo!,
          title: title,
          description: description,
          newImage: _image,
        );
      } else {
        await photoService.createPhoto(
          title: title,
          description: description,
          image: _image!,
        );
      }

      if (!mounted) return;
      _showMessage(_isEdit ? 'Foto diperbarui' : 'Foto ditambahkan');
      setState(() => _loading = false);
      if (Navigator.canPop(context)) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage('Gagal menyimpan: $e');
    }
  }

  Widget _buildPreview() {
    if (_preview != null) {
      return Image.memory(_preview!, fit: BoxFit.cover);
    }
    if (_isEdit) {
      return Image.network(
        widget.photo!.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
        const Icon(Icons.broken_image, size: 48),
      );
    }
    return const Center(child: Text('Belum ada foto'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Foto' : 'Tambah Foto')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(height: 220, child: _buildPreview()),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                    _loading ? null : () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galeri'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                    _loading ? null : () => _pick(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Kamera'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              enabled: !_loading,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Judul',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Judul wajib diisi'
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _description,
              enabled: !_loading,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}