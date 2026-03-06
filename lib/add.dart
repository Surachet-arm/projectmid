import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

const String baseUrl = "http://localhost/projectmid/php_api/";

class AddplacesPage extends StatefulWidget {
  const AddplacesPage({super.key});

  @override
  State<AddplacesPage> createState() => _AddplacesPageState();
}

class _AddplacesPageState extends State<AddplacesPage> {
  ////////////////////////////////////////////////////////////
  // ✅ Controllers
  ////////////////////////////////////////////////////////////

  
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController provinceController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  

  ////////////////////////////////////////////////////////////
  // ✅ Image (ใช้ XFile รองรับ Web)
  ////////////////////////////////////////////////////////////

  XFile? selectedImage;

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        selectedImage = pickedFile;
      });
    }
  }

  ////////////////////////////////////////////////////////////
  // ✅ Save places + Upload Image
  ////////////////////////////////////////////////////////////

  Future<void> saveplaces() async {
    if (selectedImage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("กรุณาเลือกรูปภาพ")));
      return;
    }

    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("กรอกชื่อสถานที่")));
      return;
    }

    if (addressController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("กรอกที่อยู่")));
      return;
    }

    if (descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("กรอกคำอธิบาย")));
      return;
    }

    if (provinceController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("กรอกจังหวัด")));
      return;
    }

    final url = Uri.parse("${baseUrl}insert.php");

    var request = http.MultipartRequest('POST', url);

    ////////////////////////////////////////////////////////////
    // ✅ Fields
    ////////////////////////////////////////////////////////////

    request.fields['name'] = nameController.text;
    request.fields['address'] = addressController.text;
    request.fields['province'] = provinceController.text;
    request.fields['description'] = descriptionController.text;

    ////////////////////////////////////////////////////////////
    // ✅ Upload Image (แยก Web / Mobile)
    ////////////////////////////////////////////////////////////

    if (kIsWeb) {
      final bytes = await selectedImage!.readAsBytes();

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: selectedImage!.name,
        ),
      );
    } else {
      request.files.add(
        await http.MultipartFile.fromPath('image', selectedImage!.path),
      );
    }

    ////////////////////////////////////////////////////////////
    // ✅ Execute
    ////////////////////////////////////////////////////////////

    try {
      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      debugPrint("Response: $responseData");

      final data = json.decode(responseData);

      if (data["success"] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("เพิ่มเรียบร้อย")),
          );

          Navigator.pop(context, true);
        }
      } else {
        String errorMsg = data["error"] ?? "Unknown error";
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error: $errorMsg")));
        }
      }
    } catch (e) {
      debugPrint("Exception: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  ////////////////////////////////////////////////////////////
  // ✅ UI
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("เพิ่มสถานที่")),

      body: Padding(
        padding: const EdgeInsets.all(16.0),

        child: SingleChildScrollView(
          child: Column(
            children: [
              ////////////////////////////////////////////////////////////
              // 🖼 Image Preview (สำคัญมาก)
              ////////////////////////////////////////////////////////////
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(border: Border.all()),
                  child: selectedImage == null
                      ? const Center(child: Text("แตะเพื่อเลือกรูป"))
                      : kIsWeb
                      ? Image.network(
                          selectedImage!.path, // ✅ Web
                          fit: BoxFit.cover,
                        )
                      : Image.file(
                          File(selectedImage!.path), // ✅ Mobile
                          fit: BoxFit.cover,
                        ),
                ),
              ),

              const SizedBox(height: 15),

              ////////////////////////////////////////////////////////////
              // 🏷 Name
              ////////////////////////////////////////////////////////////
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "ชื่อ",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              ////////////////////////////////////////////////////////////
              // � Address
              ////////////////////////////////////////////////////////////
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: "ที่อยู่",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              ////////////////////////////////////////////////////////////
              // 📝 province
              ////////////////////////////////////////////////////////////
              TextField(
                controller: provinceController,
                decoration: const InputDecoration(
                  labelText: "จังหวัด",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              ////////////////////////////////////////////////////////////
              // 📝 description
              ////////////////////////////////////////////////////////////
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "คำอธิบาย",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              ////////////////////////////////////////////////////////////
              // ✅ Button
              ////////////////////////////////////////////////////////////
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveplaces,
                  child: const Text("บันทึก"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}