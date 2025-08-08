import 'dart:io' show File;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // <-- IMPORT THIS
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class UploadEvent extends StatefulWidget {
  const UploadEvent({super.key});

  @override
  State<UploadEvent> createState() => _UploadEventState();
}

class _UploadEventState extends State<UploadEvent> {
  // Use a GlobalKey for form validation
  final _formKey = GlobalKey<FormState>();

  // Controllers for each text field
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _detailController = TextEditingController();
  final _locationController = TextEditingController();

  // State variables
  final List<String> eventCategory = ["Music", "Clothing", "Food", "Festival"];
  String? _selectedCategory;
  XFile? _selectedImage; // <-- CHANGE: Use XFile instead of File
  final ImagePicker _picker = ImagePicker();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 19, minute: 00);
  bool _isUploading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _detailController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  /// Opens the image gallery to pick an image.
  Future<void> _getImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image != null) {
      setState(() {
        _selectedImage = image; // <-- CHANGE: Store XFile directly
      });
    }
  }

  /// Shows the date picker dialog.
  Future<void> _pickDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() => _selectedDate = pickedDate);
    }
  }

  /// Shows the time picker dialog.
  Future<void> _pickTime() async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (pickedTime != null) {
      setState(() => _selectedTime = pickedTime);
    }
  }

  /// Validates the form, uploads the image and event data to Firebase.
  Future<void> _uploadEvent() async {
    if (!_formKey.currentState!.validate() || _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields and select an image"),
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";
      final storageRef = FirebaseStorage.instance
          .ref()
          .child("event_images")
          .child(fileName);

      // <-- CHANGE: Use putData with readAsBytes for universal compatibility
      await storageRef.putData(await _selectedImage!.readAsBytes());

      final imageUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance.collection("events").add({
        "name": _nameController.text.trim(),
        "price": _priceController.text.trim(),
        "location": _locationController.text.trim(),
        "category": _selectedCategory,
        "date": DateFormat('yyyy-MM-dd').format(_selectedDate),
        "time": _selectedTime.format(context),
        "detail": _detailController.text.trim(),
        "imageUrl": imageUrl,
        "timestamp": FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Event uploaded successfully!")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... your build method remains the same ...
    // The only change is calling the new _buildImagePicker
    // which is already done.
    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload New Event"),
        centerTitle: true,
        backgroundColor: const Color(0xFFF0F0F8),
        elevation: 0.5,
      ),
      backgroundColor: const Color(0xFFF0F0F8),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildImagePicker(), // This now calls the fixed widget
              const SizedBox(height: 24),
              _buildTextFormField(
                controller: _nameController,
                labelText: "Event Name",
                icon: Icons.celebration_outlined,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _priceController,
                labelText: "Ticket Price (e.g., 35 or Free)",
                icon: Icons.attach_money_outlined,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _locationController,
                labelText: "Location",
                icon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 16),
              _buildCategoryDropdown(),
              const SizedBox(height: 16),
              _buildDateTimePicker(),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _detailController,
                labelText: "Event Details",
                icon: Icons.description_outlined,
                maxLines: 4,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _isUploading ? null : _uploadEvent,
                icon:
                    _isUploading
                        ? const SizedBox.shrink()
                        : const Icon(
                          Icons.cloud_upload_outlined,
                          color: Colors.white,
                        ),
                label:
                    _isUploading
                        ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                        : const Text(
                          "Upload Event",
                          style: TextStyle(color: Colors.white),
                        ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF6351EC),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  // <-- CHANGE: The new, fixed image picker widget
  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _getImage,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child:
            _selectedImage != null
                ? ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child:
                      kIsWeb
                          ? Image.network(
                            _selectedImage!.path,
                            fit: BoxFit.cover,
                          )
                          : Image.file(
                            File(_selectedImage!.path),
                            fit: BoxFit.cover,
                          ),
                )
                : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.camera_alt_outlined,
                      size: 50,
                      color: Color(0xFF8A8A8E),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Tap to select event image",
                      style: TextStyle(fontSize: 16, color: Color(0xFF8A8A8E)),
                    ),
                  ],
                ),
      ),
    );
  }

  // Other helper widgets remain the same
  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'This field cannot be empty';
        }
        return null;
      },
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: "Category",
        prefixIcon: const Icon(Icons.category_outlined),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      value: _selectedCategory,
      hint: const Text("Select a category"),
      isExpanded: true,
      items:
          eventCategory
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
      onChanged: (val) => setState(() => _selectedCategory = val),
      validator: (value) => value == null ? 'Please select a category' : null,
    );
  }

  Widget _buildDateTimePicker() {
    return Row(
      children: [
        Expanded(
          child: _buildDateTimeTile(
            label: "Date",
            value: DateFormat('EEE, MMM d').format(_selectedDate),
            icon: Icons.calendar_today_outlined,
            onTap: _pickDate,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildDateTimeTile(
            label: "Time",
            value: _selectedTime.format(context),
            icon: Icons.access_time_outlined,
            onTap: _pickTime,
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeTile({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, color: Color(0xFF6351EC)),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF8A8A8E),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
