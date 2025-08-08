import 'package:eventx/pages/profile.dart'
    show AppColors, ActionTile, SettingsSection; // FIX: Use public names
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final savedCards = [
      {'brand': 'Visa', 'last4': '4242'},
      {'brand': 'Mastercard', 'last4': '5512'},
    ];

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.grey[100],
      appBar: AppBar(
        title: const Text("Payment Methods"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SettingsSection(
              // FIX: Use public name
              title: "Saved Cards",
              tiles: List.generate(savedCards.length, (index) {
                final card = savedCards[index];
                return ActionTile(
                  // FIX: Use public name
                  title: "${card['brand']} ending in ${card['last4']}",
                  icon: CupertinoIcons.creditcard_fill,
                  onTap: () {
                    /* Show options to delete or set as default */
                  },
                  trailing:
                      index == 0
                          ? const Text(
                            "Default",
                            style: TextStyle(color: AppColors.lightText),
                          )
                          : null,
                );
              }),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () {
                /* Trigger Stripe to add a new card */
              },
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                "Add New Payment Method",
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
