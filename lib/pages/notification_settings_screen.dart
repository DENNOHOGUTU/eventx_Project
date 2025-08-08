import 'package:eventx/pages/profile.dart' show AppColors, SettingsSection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _eventReminders = true;
  bool _promotionalOffers = false;
  bool _newEvents = true;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.grey[100],
      appBar: AppBar(
        title: const Text("Notification Settings"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          SettingsSection(
            title: "Event Updates",
            tiles: [
              SwitchListTile(
                title: const Text(
                  "Event Reminders",
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: const Text(
                  "Receive a push notification before an event starts.",
                ),
                value: _eventReminders,
                onChanged: (val) => setState(() => _eventReminders = val),
                activeColor: AppColors.primary,
                secondary: const Icon(
                  CupertinoIcons.calendar_badge_plus,
                  color: AppColors.lightText,
                ),
              ),
              SwitchListTile(
                title: const Text(
                  "New Events In My Interests",
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: const Text(
                  "Get notified when new events match your interests.",
                ),
                value: _newEvents,
                onChanged: (val) => setState(() => _newEvents = val),
                activeColor: AppColors.primary,
                secondary: const Icon(
                  CupertinoIcons.sparkles,
                  color: AppColors.lightText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SettingsSection(
            title: "Promotions",
            tiles: [
              SwitchListTile(
                title: const Text(
                  "Promotional Offers",
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: const Text(
                  "Receive news about discounts and special offers.",
                ),
                value: _promotionalOffers,
                onChanged: (val) => setState(() => _promotionalOffers = val),
                activeColor: AppColors.primary,
                secondary: const Icon(
                  CupertinoIcons.tag,
                  color: AppColors.lightText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
