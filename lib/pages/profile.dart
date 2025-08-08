// 📁 lib/pages/profile.dart

import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventx/pages/edit_profile_page.dart';
import 'package:eventx/pages/interests_screen.dart';
import 'package:eventx/pages/notification_settings_screen.dart';
import 'package:eventx/pages/payment_methods_screen.dart';
import 'package:eventx/services/auth.dart';
import 'package:eventx/widgets/theme_toggle_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// --- Placeholder Screen ---
class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text("My Tickets")),
        body: const Center(child: Text("Upcoming and Past Tickets List")),
      );
}

// --- App Colors ---
class AppColors {
  static const Color primary = Color(0xFF6A5AE0);
  static const Color darkBackground = Color(0xFF1C1C2E);
  static const Color darkCard = Color(0xFF2A2A41);
  static const Color lightText = Color(0xFF9E9E9E);
  static const Color error = Colors.redAccent;
  static const Color gold = Color(0xFFFFD700);
}

class Profile extends StatefulWidget {
  const Profile({super.key});
  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final String? userId = FirebaseAuth.instance.currentUser?.uid;
  late Future<Map<String, dynamic>> _profileDataFuture;

  @override
  void initState() {
    super.initState();
    _profileDataFuture = _fetchProfileData();
  }

  Future<Map<String, dynamic>> _fetchProfileData() async {
    if (userId == null) throw Exception("User not logged in");
    final results = await Future.wait([
      FirebaseFirestore.instance.collection('users').doc(userId).get(),
      FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('Booking')
          .count()
          .get(),
    ]);
    final userDoc = results[0] as DocumentSnapshot;
    final bookingCount = (results[1] as AggregateQuerySnapshot?)?.count ?? 0;
    if (!userDoc.exists) throw Exception("User document not found");
    return {'userDoc': userDoc, 'bookingCount': bookingCount};
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: false, // Left align the title
        title: Text(
          "Profile",
          style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.bold,
              fontSize: 28),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profileDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerLoading();
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text("Could not load profile."));
          }
          return _buildProfileView(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildProfileView(Map<String, dynamic> data) {
    final DocumentSnapshot userDoc = data['userDoc'];
    final int bookingCount = data['bookingCount'] ?? 0;
    final name = userDoc.get('name') ?? "EventX User";
    final email = userDoc.get('email') ?? "No Email";
    final imageUrl = userDoc.get('photoUrl') ?? '';

    return RefreshIndicator(
      onRefresh: () async =>
          setState(() => _profileDataFuture = _fetchProfileData()),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          // --- NEW: Clean Header Card ---
          FadeInDown(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _buildAvatar(imageUrl, name, userDoc),
                  const SizedBox(height: 16),
                  Text(name,
                      style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(email,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.lightText)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- Stats Section with Left-Aligned Title ---
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4.0, bottom: 12.0),
                  child: Text("STATS",
                      style: TextStyle(
                          color: AppColors.lightText,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 0.5)),
                ),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      StatItem(
                        value: bookingCount.toString(),
                        label: "Tickets Booked",
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const MyTicketsScreen())),
                      ),
                      const VerticalDivider(width: 16, indent: 8, endIndent: 8),
                      StatItem(value: "0", label: "Events Attended"),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // --- All your original sections are here, just styled consistently ---
          FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: SettingsSection(
                  title: "Achievements", tiles: [_BadgeTile()])),
          const SizedBox(height: 16),
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: Column(
              children: [
                SettingsSection(
                  title: "App Preferences",
                  tiles: [
                    const ThemeToggleCard(),
                    ActionTile(
                        title: "My Interests",
                        icon: CupertinoIcons.heart,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    InterestsScreen(userDoc: userDoc)))),
                  ],
                ),
                const SizedBox(height: 16),
                SettingsSection(
                  title: "Notifications",
                  tiles: [
                    ActionTile(
                        title: "Notification Settings",
                        icon: CupertinoIcons.bell,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const NotificationSettingsScreen()))),
                  ],
                ),
                const SizedBox(height: 16),
                SettingsSection(
                  title: "Account",
                  tiles: [
                    ActionTile(
                        title: "Edit Profile",
                        icon: Icons.person_outline,
                        onTap: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      EditProfilePage(userDoc: userDoc)));
                          setState(
                              () => _profileDataFuture = _fetchProfileData());
                        }),
                    ActionTile(
                        title: "Payment Methods",
                        icon: Icons.credit_card_outlined,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PaymentMethodsScreen()))),
                  ],
                ),
              ],
            ),
          ),
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: ElevatedButton.icon(
                onPressed: () => AuthMethods().signOut(context),
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text("Log Out",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String imageUrl, String name, DocumentSnapshot userDoc) {
    return Stack(
      alignment: Alignment.center,
      children: [
        CircleAvatar(
          radius: 52,
          backgroundColor: AppColors.primary.withOpacity(0.2),
          child: CircleAvatar(
            radius: 48,
            backgroundColor: Colors.grey.shade300,
            backgroundImage:
                imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
            child: imageUrl.isEmpty
                ? Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style:
                        const TextStyle(fontSize: 40, color: AppColors.primary))
                : null,
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: () async {
              await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => EditProfilePage(userDoc: userDoc)));
              setState(() => _profileDataFuture = _fetchProfileData());
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor, width: 2),
              ),
              child: const Icon(Icons.edit, color: Colors.white, size: 18),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          Container(
            height: 200, // Shimmer for the header card
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20)),
          ),
          const SizedBox(height: 24),
          Row(
            children: List.generate(
                    2,
                    (_) => Expanded(
                        child: Container(
                            height: 80,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16)))))
                .expand((w) => [w, const SizedBox(width: 16)])
                .toList()
              ..removeLast(),
          ),
          const SizedBox(height: 30),
          ...List.generate(
              3,
              (_) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Container(
                        width: double.infinity,
                        height: 100,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12))),
                  )),
        ],
      ),
    );
  }
}

// --- REUSABLE WIDGETS ---
class StatItem extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;
  const StatItem(
      {super.key, required this.value, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(value,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(label,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.lightText)),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> tiles;
  const SettingsSection({super.key, required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.lightText,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDarkMode ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tiles.length,
            itemBuilder: (context, index) => tiles[index],
            separatorBuilder: (context, index) =>
                const Divider(height: 1, indent: 56),
          ),
        ),
      ],
    );
  }
}

class ActionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;
  const ActionTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.lightText),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: trailing ??
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: AppColors.lightText,
          ),
      onTap: onTap,
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile();

  @override
  Widget build(BuildContext context) {
    final badges = [
      _BadgeIcon(icon: CupertinoIcons.ticket_fill, label: "First Steps"),
      _BadgeIcon(icon: CupertinoIcons.flame_fill, label: "Night Owl"),
      _BadgeIcon(
        icon: CupertinoIcons.compass_fill,
        label: "Explorer",
        earned: false,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Recent Badges",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: badges
                .map(
                  (badge) => Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: badge,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool earned;
  const _BadgeIcon({
    required this.icon,
    required this.label,
    this.earned = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: earned ? 1.0 : 0.4,
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor:
                earned ? AppColors.gold.withOpacity(0.2) : Colors.grey.shade700,
            child: Icon(icon, color: earned ? AppColors.gold : Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: earned
                  ? Theme.of(context).textTheme.bodyMedium?.color
                  : AppColors.lightText,
            ),
          ),
        ],
      ),
    );
  }
}

/*
import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventx/pages/edit_profile_page.dart';
import 'package:eventx/services/auth.dart';
import 'package:eventx/widgets/theme_toggle_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// --- Placeholders (as before) ---
class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("My Tickets")),
    body: const Center(child: Text("Upcoming and Past Tickets List")),
  );
}
// ... other placeholder screens

// --- Updated AppColors ---
// It's good practice to keep these for non-text, brand-specific colors.
class AppColors {
  static const Color primary = Color(0xFF6A5AE0);
  static const Color darkBackground = Color(0xFF1C1C2E);
  static const Color darkCard = Color(0xFF2A2A41);
  static const Color lightText = Color(
    0xFF9E9E9E,
  ); // Good for subtitles/icons that are always gray
  static const Color error = Colors.redAccent;
  static const Color gold = Color(0xFFFFD700);
}

class Profile extends StatefulWidget {
  const Profile({super.key});
  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final String? userId = FirebaseAuth.instance.currentUser?.uid;
  late Future<Map<String, dynamic>> _profileDataFuture;

  @override
  void initState() {
    super.initState();
    _profileDataFuture = _fetchProfileData();
  }

  Future<Map<String, dynamic>> _fetchProfileData() async {
    // ... No changes needed here
    if (userId == null) throw Exception("User not logged in");
    final results = await Future.wait([
      FirebaseFirestore.instance.collection('users').doc(userId).get(),
      FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('Booking')
          .count()
          .get(),
    ]);
    final userDoc = results[0] as DocumentSnapshot;
    final bookingCount = (results[1] as AggregateQuerySnapshot?)?.count ?? 0;
    if (!userDoc.exists) throw Exception("User document not found");
    return {'userDoc': userDoc, 'bookingCount': bookingCount};
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          "Profile & Settings",
          style: TextStyle(
            // FIX: Use theme-aware color
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profileDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerLoading();
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text("Could not load profile."));
          }
          return _buildProfileView(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildProfileView(Map<String, dynamic> data) {
    final DocumentSnapshot userDoc = data['userDoc'];
    final int bookingCount = data['bookingCount'] ?? 0;

    final name = userDoc.get('name') ?? "EventX User";
    final email = userDoc.get('email') ?? "No Email";
    final imageUrl = userDoc.get('photoUrl') ?? '';

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _profileDataFuture = _fetchProfileData();
        });
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          FadeInDown(
            child: Column(
              children: [
                _buildAvatar(imageUrl, name, userDoc),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: TextStyle(
                    // FIX: Use theme-aware color
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.lightText, // Subtitles can often stay gray
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatItem(
                    value: bookingCount.toString(),
                    label: "Tickets Booked",
                    onTap:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyTicketsScreen(),
                          ),
                        ),
                  ),
                  const VerticalDivider(width: 1, indent: 8, endIndent: 8),
                  _StatItem(value: "0", label: "Events Attended"),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),

          // ... (The rest of your FadeInUp sections and widgets remain the same) ...
          // The fixes are inside the reusable widgets below.
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _SettingsSection(
              title: "Achievements",
              tiles: [_BadgeTile()],
            ),
          ),
          const SizedBox(height: 16),
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: Column(
              children: [
                _SettingsSection(
                  title: "App Preferences",
                  tiles: [
                    const ThemeToggleCard(),
                    _ActionTile(
                      title: "My Interests",
                      icon: CupertinoIcons.heart,
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SettingsSection(
                  title: "Account",
                  tiles: [
                    _ActionTile(
                      title: "Edit Profile",
                      icon: Icons.person_outline,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfilePage(userDoc: userDoc),
                          ),
                        );
                        setState(
                          () => _profileDataFuture = _fetchProfileData(),
                        );
                      },
                    ),
                    _ActionTile(
                      title: "Payment Methods",
                      icon: Icons.credit_card_outlined,
                      onTap: () {},
                    ),
                    _ActionTile(
                      title: "Security",
                      icon: Icons.shield_outlined,
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SettingsSection(
                  title: "Support",
                  tiles: [
                    _ActionTile(
                      title: "Help & Support",
                      icon: Icons.help_outline,
                      onTap: () {},
                    ),
                    _ActionTile(
                      title: "About",
                      trailing: const Text("v1.0.0"),
                      icon: Icons.info_outline,
                      onTap:
                          () => showAboutDialog(
                            context: context,
                            applicationName: "EventX",
                            applicationVersion: "1.0.0",
                            applicationLegalese: "© 2025 EventX Inc.",
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          FadeInUp(
            delay: const Duration(milliseconds: 600),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: ElevatedButton.icon(
                onPressed: () => AuthMethods().signOut(context),
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text(
                  "Log Out",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String imageUrl, String name, DocumentSnapshot userDoc) {
    /* No changes needed */
    return Stack(
      alignment: Alignment.center,
      children: [
        CircleAvatar(
          radius: 52,
          backgroundColor: AppColors.primary.withOpacity(0.2),
          child: CircleAvatar(
            radius: 48,
            backgroundColor: Colors.grey.shade300,
            backgroundImage:
                imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
            child:
                imageUrl.isEmpty
                    ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontSize: 40,
                        color: AppColors.primary,
                      ),
                    )
                    : null,
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfilePage(userDoc: userDoc),
                ),
              );
              setState(() => _profileDataFuture = _fetchProfileData());
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 2,
                ),
              ),
              child: const Icon(Icons.edit, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    /* No changes needed */
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView(
        // Your existing shimmer layout
      ),
    );
  }
}

// --- REUSABLE WIDGETS ---

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;
  const _StatItem({required this.value, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: TextStyle(
                  // FIX: Use theme-aware color
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.lightText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> tiles;
  const _SettingsSection({required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.lightText,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDarkMode ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tiles.length,
            itemBuilder: (context, index) => tiles[index],
            separatorBuilder:
                (context, index) => const Divider(height: 1, indent: 56),
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;
  const _ActionTile({
    required this.title,
    required this.icon,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.lightText),
      // The ListTile's default text color is already theme-aware,
      // so no change is needed for the title here. It will automatically adapt.
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing:
          trailing ??
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: AppColors.lightText,
          ),
      onTap: onTap,
    );
  }
}

class _BadgeTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final badges = [
      _BadgeIcon(icon: CupertinoIcons.ticket_fill, label: "First Steps"),
      _BadgeIcon(icon: CupertinoIcons.flame_fill, label: "Night Owl"),
      _BadgeIcon(
        icon: CupertinoIcons.compass_fill,
        label: "Explorer",
        earned: false,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Recent Badges",
            // The ListTile's default text color will be used by this Text widget as well
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children:
                badges
                    .map(
                      (badge) => Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: badge,
                      ),
                    )
                    .toList(),
          ),
        ],
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool earned;
  const _BadgeIcon({
    required this.icon,
    required this.label,
    this.earned = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: earned ? 1.0 : 0.4,
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor:
                earned ? AppColors.gold.withOpacity(0.2) : Colors.grey.shade700,
            child: Icon(icon, color: earned ? AppColors.gold : Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              // FIX: Use theme-aware color for earned badges, gray for unearned
              color:
                  earned
                      ? Theme.of(context).textTheme.bodyMedium?.color
                      : AppColors.lightText,
            ),
          ),
        ],
      ),
    );
  }
}
*/
