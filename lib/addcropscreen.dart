import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'cropservice.dart';

class AddCropScreen extends StatefulWidget {
  const AddCropScreen({super.key});

  @override
  State<AddCropScreen> createState() => _AddCropScreenState();
}

class _AddCropScreenState extends State<AddCropScreen> {
  String name = '';
  double price = 0.0;
  int quantity = 0;
  String unit = '';
  File? image;
  bool _loading = false;

  Future<void> _pickImage(BuildContext context) async {
    var cameraStatus = await Permission.camera.request();
    var storageStatus = await Permission.storage.request();
    if (cameraStatus.isGranted && storageStatus.isGranted) {
      final picker = ImagePicker();
      showModalBottomSheet(
        context: context,
        builder: (_) {
          return Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () async {
                  final pickedFile = await picker.pickImage(source: ImageSource.camera);
                  if (pickedFile != null) setState(() => image = File(pickedFile.path));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pick from Gallery'),
                onTap: () async {
                  final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) setState(() => image = File(pickedFile.path));
                  Navigator.pop(context);
                },
              ),
            ],
          );
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permissions denied. Enable camera and storage.')),
      );
      openAppSettings();
    }
  }

  Future<void> _submit() async {
    if (name.isEmpty || price <= 0 || quantity <= 0 || unit.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields correctly')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // ✅ No manual upload needed anymore — CropService handles it.
      await context.read<CropService>().addCrop(
        name,
        price,
        quantity,
        unit,
        image, // can be null
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Crop added successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Failed to add crop: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Crop')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                icon: Icon(Icons.grass, size: 40),
                labelText: 'Crop Name',
              ),
              onChanged: (v) => name = v,
              style: const TextStyle(fontSize: 24),
            ),
            TextField(
              decoration: const InputDecoration(
                icon: Icon(Icons.money, size: 40),
                labelText: 'Price',
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) => price = double.tryParse(v) ?? 0.0,
              style: const TextStyle(fontSize: 24),
            ),
            TextField(
              decoration: const InputDecoration(
                icon: Icon(Icons.scale, size: 40),
                labelText: 'Quantity',
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) => quantity = int.tryParse(v) ?? 0,
              style: const TextStyle(fontSize: 24),
            ),
            TextField(
              decoration: const InputDecoration(
                icon: Icon(Icons.straighten, size: 40),
                labelText: 'Unit',
              ),
              onChanged: (v) => unit = v,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.camera_alt, size: 40, color: Colors.green),
                label: const Text('Pick Image (optional)', style: TextStyle(fontSize: 24)),
                onPressed: () => _pickImage(context),
              ),
            ),
            if (image != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Image.file(image!, height: 150, fit: BoxFit.cover),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Submit', style: TextStyle(fontSize: 24)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
