import 'package:flutter/material.dart';

class NotificationSettingsTile extends StatefulWidget {
  const NotificationSettingsTile({super.key});

  @override
  State<NotificationSettingsTile> createState() =>
      _NotificationSettingsTileState();
}

class _NotificationSettingsTileState extends State<NotificationSettingsTile> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SwitchListTile(
        title: const Text("Notifications"),
        secondary: const Icon(Icons.notifications_none_rounded),
        value: _enabled,
        onChanged: (val) {
          setState(() {
            _enabled = val;
          });
          // Optional: Save to shared prefs or Firestore
        },
      ),
    );
  }
}
