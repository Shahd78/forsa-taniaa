import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/styles/app_colors.dart';
import '../product_form_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<File> _capturedImages = [];

  @override
  void initState() {
    super.initState();
  
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openCameraDirectly();
    });
  }

  Future<void> _openCameraDirectly() async {
    final photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (photo != null) {
      setState(() => _capturedImages.add(File(photo.path)));
    } else {
     
      if (mounted && _capturedImages.isEmpty) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _capture(ImageSource source) async {
    final photo = await _picker.pickImage(source: source, imageQuality: 85);
    if (photo != null) {
      setState(() => _capturedImages.add(File(photo.path)));
    }
  }

  void _proceed() {
    if (_capturedImages.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(images: _capturedImages),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: _capturedImages.isEmpty
                ? const Center(
                    child: Icon(Icons.camera_alt_outlined, color: Colors.white54, size: 72),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _capturedImages.length,
                    itemBuilder: (context, index) => ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(_capturedImages[index], fit: BoxFit.cover),
                    ),
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: () => _capture(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, color: Colors.white, size: 28),
                ),
                GestureDetector(
                  onTap: () => _capture(ImageSource.camera),
                  child: Container(
                    height: 70,
                    width: 70,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _capturedImages.isEmpty ? null : _proceed,
                  icon: Icon(
                    Icons.check_circle,
                    color: _capturedImages.isEmpty ? Colors.white24 : AppColors.secondary,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}