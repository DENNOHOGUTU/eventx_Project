import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class AppColors {
  static const Color primary = Color(0xFF6351EC);
  static const Color secondary = Color(0xFFF0F0F8);
  static const Color darkText = Color(0xFF333333);
  static const Color lightText = Color(0xFF8A8A8E);
}

class AppTextStyles {
  static const TextStyle heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.darkText,
  );
  static const TextStyle subtitle = TextStyle(
    fontSize: 16,
    color: AppColors.lightText,
  );
}

class AppDecorations {
  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

class Booking extends StatefulWidget {
  const Booking({super.key});

  @override
  State<Booking> createState() => _BookingState();
}

class _BookingState extends State<Booking> {
  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      appBar: AppBar(
        title: const Text("My Bookings"),
        backgroundColor: AppColors.secondary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.heading2,
      ),
      body:
          userId == null
              ? _buildErrorState("Could not find user. Please log in again.")
              : _buildBookingList(userId!),
    );
  }

  Widget _buildBookingList(String userId) {
    final bookingRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('Booking');

    return StreamBuilder<QuerySnapshot>(
      stream: bookingRef.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerLoading();
        }

        if (snapshot.hasError) {
          return _buildErrorState("Failed to load bookings.");
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20.0),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = snapshot.data!.docs[index];
            return GestureDetector(
              onTap: () => _showBookingDetailsModal(context, ds),
              child: _BookingCard(ds: ds),
            );
          },
        );
      },
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      itemCount: 3,
      padding: const EdgeInsets.all(20.0),
      itemBuilder:
          (context, index) => Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              height: 100,
              decoration: AppDecorations.cardDecoration,
            ),
          ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_seat_outlined, size: 80, color: AppColors.lightText),
          SizedBox(height: 16),
          Text("No Bookings Yet", style: AppTextStyles.heading2),
          SizedBox(height: 8),
          Text(
            "Your booked events will appear here.",
            style: AppTextStyles.subtitle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text(
          message,
          style: AppTextStyles.subtitle,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  void _showBookingDetailsModal(BuildContext context, DocumentSnapshot ds) {
    final event = ds.get('Event') ?? 'No Title';
    final location = ds.get('Location') ?? 'Unknown';
    final date = ds.get('Date') ?? 'Unknown';
    final tickets = ds.get('Number')?.toString() ?? '0';
    final total = ds.get('Total')?.toString() ?? '0';
    final imageUrl = ds.get('EventImage') ?? '';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (imageUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      imageUrl,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 16),
                Text(event, style: AppTextStyles.heading2),
                const SizedBox(height: 8),
                Text("Location: $location", style: AppTextStyles.subtitle),
                const SizedBox(height: 4),
                Text("Date: $date", style: AppTextStyles.subtitle),
                const SizedBox(height: 4),
                Text("Tickets: $tickets", style: AppTextStyles.subtitle),
                const SizedBox(height: 4),
                Text("Total Paid: \$${total}", style: AppTextStyles.subtitle),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ],
            ),
          ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final DocumentSnapshot ds;
  const _BookingCard({required this.ds});

  @override
  Widget build(BuildContext context) {
    final event = ds.get('Event') ?? 'No Title';
    final location = ds.get('Location') ?? 'No Location';
    final date = ds.get('Date') ?? 'Unknown';
    final tickets = ds.get('Number')?.toString() ?? '0';
    final total = ds.get('Total')?.toString() ?? '0';
    final imageUrl = ds.get('EventImage') ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.cardDecoration,
      child: Row(
        children: [
          imageUrl.isNotEmpty
              ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              )
              : Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event,
                  color: AppColors.lightText,
                  size: 40,
                ),
              ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(date, style: AppTextStyles.subtitle),
                Text(
                  "$tickets Tickets - \$$total",
                  style: AppTextStyles.subtitle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
