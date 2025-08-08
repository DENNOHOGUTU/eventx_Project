import 'package:chips_choice/chips_choice.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventx/pages/profile.dart' show AppColors, SettingsSection;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class InterestsScreen extends StatefulWidget {
  final DocumentSnapshot userDoc;
  const InterestsScreen({super.key, required this.userDoc});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  List<String> _selectedInterests = [];
  bool _isSaving = false;

  final List<String> _allInterests = [
    'Music',
    'Tech',
    'Art & Culture',
    'Sports',
    'Food & Drink',
    'Business',
    'Health & Wellness',
    'Workshops',
    'Comedy',
    'Festivals',
  ];

  @override
  void initState() {
    super.initState();
    final data = widget.userDoc.data() as Map<String, dynamic>? ?? {};
    _selectedInterests = List<String>.from(data['interests'] ?? []);
  }

  Future<void> _saveInterests() async {
    setState(() => _isSaving = true);
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'interests': _selectedInterests,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.primary,
            content: Text("Interests Saved!"),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.grey[100],
      appBar: AppBar(
        title: const Text("My Interests"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          _isSaving
              ? const Padding(
                padding: EdgeInsets.all(16.0),
                child: CupertinoActivityIndicator(),
              )
              : TextButton(
                onPressed: _saveInterests,
                child: const Text(
                  "Save",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: SettingsSection(
          title: "Select topics you're interested in",
          tiles: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ChipsChoice<String>.multiple(
                value: _selectedInterests,
                onChanged: (val) => setState(() => _selectedInterests = val),
                choiceItems: C2Choice.listFrom<String, String>(
                  source: _allInterests,
                  value: (i, v) => v,
                  label: (i, v) => v,
                ),
                choiceStyle: C2ChipStyle.filled(
                  selectedStyle: const C2ChipStyle(
                    backgroundColor: AppColors.primary,
                    checkmarkColor: Colors.white,
                  ),
                  color: isDarkMode ? Colors.white24 : Colors.black26,
                ),
                wrapped: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
