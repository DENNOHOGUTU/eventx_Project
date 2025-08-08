import 'package:eventx/admin/ticket_event.dart'; // Make sure this path is correct
import 'package:eventx/admin/upload_event.dart'; // Make sure this path is correct
import 'package:flutter/material.dart';

class HomeAdminPage extends StatelessWidget {
  const HomeAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        centerTitle: true,
        backgroundColor: Colors.grey[100],
        elevation: 0.5,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Button to navigate to Upload Event page ---
            _AdminActionButton(
              label: "Upload New Event",
              icon: Icons.cloud_upload_outlined,
              color: const Color(0xFF6351EC), // A purple color
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UploadEvent()),
                );
              },
            ),
            const SizedBox(height: 16),

            // --- Button to navigate to Ticket Event page ---
            _AdminActionButton(
              label: "Manage Event Tickets",
              icon: Icons.local_activity_outlined,
              color: Colors.orange.shade700,
              onTap: () {
                // NOTE: Replace 'TicketEventPage' with the actual class name
                // from your 'ticket_event.dart' file.
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TicketEvent()),
                );
              },
            ),
            // Add more admin action buttons here if needed
          ],
        ),
      ),
    );
  }

  // A reusable button widget for the admin actions
  Widget _AdminActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(width: 20),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
