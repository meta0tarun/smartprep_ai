// lib/screens/upload_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';

class UploadScreen extends StatefulWidget {
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> with SingleTickerProviderStateMixin {
  List<File> _pickedFiles = [];
  bool _isPicking = false;

  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickFromCamera() async {
    setState(() => _isPicking = true);
    try {
      final XFile? xf = await _imagePicker.pickImage(source: ImageSource.camera, imageQuality: 80);
      if (xf != null) {
        setState(() => _pickedFiles = [File(xf.path)]);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Camera error: $e')));
    } finally {
      setState(() => _isPicking = false);
    }
  }

  Future<void> _pickFromGallery() async {
    setState(() => _isPicking = true);
    try {
      final XFile? xf = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (xf != null) {
        setState(() => _pickedFiles = [File(xf.path)]);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gallery error: $e')));
    } finally {
      setState(() => _isPicking = false);
    }
  }

  Future<void> _pickMultipleFiles() async {
    setState(() => _isPicking = true);
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.custom, allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png']);
      if (result != null && result.files.isNotEmpty) {
        setState(() => _pickedFiles = result.paths.map((p) => File(p!)).toList());
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('File pick error: $e')));
    } finally {
      setState(() => _isPicking = false);
    }
  }

  void _clearSelection() {
    setState(() {
      _pickedFiles = [];
    });
  }

  void _startProcessing() {
    if (_pickedFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select one or more files first')));
      return;
    }
    Navigator.pushNamed(context, '/processing', arguments: _pickedFiles);
  }

  Widget _fileTile(File f) {
    final name = f.path.split(Platform.pathSeparator).last;
    final isImage = ['.jpg', '.jpeg', '.png'].contains(name.toLowerCase().split('.').last);
    return ListTile(
      leading: isImage ? Image.file(f, width: 48, height: 48, fit: BoxFit.cover) : Icon(Icons.picture_as_pdf, size: 36),
      title: Text(name, style: TextStyle(color: Colors.white)),
      subtitle: Text('${(f.lengthSync() / 1024).toStringAsFixed(0)} KB', style: TextStyle(color: Colors.white70, fontSize: 12)),
      trailing: IconButton(
        icon: Icon(Icons.delete_outline),
        onPressed: () {
          setState(() {
            _pickedFiles.remove(f);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgStart = const Color(0xFF5B86E5);
    final bgEnd = const Color(0xFF36D1DC);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Upload Paper'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(colors: [bgStart, bgEnd], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select one or more papers', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Images or PDF files supported. Upload multiple files to improve analysis.', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 18),

                // Preview list or placeholder
                if (_pickedFiles.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 14),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.05))),
                    child: Column(
                      children: [
                        Icon(Icons.upload_file, size: 48, color: Colors.white70),
                        const SizedBox(height: 12),
                        Text('No file selected', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text('Tap Camera / Gallery or choose multiple files (PDF, images).', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  )
                else
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.02), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.04))),
                      child: ListView.separated(
                        itemCount: _pickedFiles.length,
                        itemBuilder: (_, i) => _fileTile(_pickedFiles[i]),
                        separatorBuilder: (_, __) => const Divider(color: Colors.white12, height: 8),
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isPicking ? null : _pickFromCamera,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Camera'),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isPicking ? null : _pickFromGallery,
                        icon: const Icon(Icons.photo),
                        label: const Text('Gallery'),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: Colors.white.withOpacity(0.06), foregroundColor: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 56,
                      child: ElevatedButton(
                        onPressed: _isPicking ? null : _pickMultipleFiles,
                        child: const Icon(Icons.folder_open),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), backgroundColor: Colors.white.withOpacity(0.03), foregroundColor: Colors.white70),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _pickedFiles.isEmpty ? null : _startProcessing,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 5),
                        child: Text('Analyze', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: _pickedFiles.isEmpty ? null : _clearSelection,
                      child: const Text('Clear'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(child: Text('Tip: Prefer well-lit photos for best OCR.', style: TextStyle(color: Colors.white70, fontSize: 12))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
