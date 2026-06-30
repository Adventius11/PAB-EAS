import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb; // Tambahan untuk cek Web vs Android

class ProfileCameraScreen extends StatefulWidget {
  const ProfileCameraScreen({super.key});

  @override
  State<ProfileCameraScreen> createState() => _ProfileCameraScreenState();
}

class _ProfileCameraScreenState extends State<ProfileCameraScreen> {
  File? _imageFile;
  String? _webImagePath; // Khusus kalau di-run di Chrome
  final ImagePicker _picker = ImagePicker();

  Future<void> _takePhoto() async {
    try {
      // 1. Handling khusus kalau aplikasi di-run di Web (Chrome)
      if (kIsWeb) {
        final XFile? photo =
            await _picker.pickImage(source: ImageSource.camera);
        if (photo != null) {
          setState(() {
            _webImagePath = photo.path;
          });
        }
        return; // Stop di sini kalau di Web, karena Web nggak pakai permission_handler
      }

      // 2. Handling untuk Android / iOS (Native)
      var status = await Permission.photos.request();

      if (status.isGranted) {
        final XFile? photo =
            await _picker.pickImage(source: ImageSource.camera);
        if (photo != null) {
          setState(() {
            _imageFile = File(photo.path);
          });
        }
      } else if (status.isPermanentlyDenied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Izin akses foto ditolak. Harap aktifkan di Pengaturan.'),
              action:
                  SnackBarAction(label: 'Setting', onPressed: openAppSettings),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izin akses foto dibutuhkan.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka kamera')),
        );
      }
    }
  }

  // INI ADALAH FUNGSI BUILD YANG SEMPAT HILANG
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Foto Profil')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Cek apakah ada foto yang diambil
            _imageFile != null || _webImagePath != null
                ? CircleAvatar(
                    radius: 80,
                    // FileImage bakal crash di Web, jadi kita pisah logic-nya
                    backgroundImage: kIsWeb
                        ? NetworkImage(_webImagePath!) as ImageProvider
                        : FileImage(_imageFile!),
                  )
                : const CircleAvatar(
                    radius: 80, child: Icon(Icons.person, size: 80)),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              icon: const Icon(Icons.camera),
              label: const Text('Buka Kamera Native'),
              onPressed: _takePhoto,
            ),
          ],
        ),
      ),
    );
  }
}
