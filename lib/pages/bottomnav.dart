import 'package:eventx/ai/chat_screen';
import 'package:eventx/ai/chat_screen.dart' hide ChatScreen;
import 'package:flutter/material.dart';

import 'home.dart';
import 'booking.dart';
import 'profile.dart';

class Bottomnav extends StatefulWidget {
  const Bottomnav({super.key});

  @override
  State<Bottomnav> createState() => _BottomnavState();
}

class _BottomnavState extends State<Bottomnav> {
  int _currentIndex = 0;

  // --- The list of 4 pages ---
  final List<Widget> _pages = [
    const Home(),
    const Booking(),
    const ChatScreen(),
    const Profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(20),
        height: 65,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.15),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
          borderRadius: BorderRadius.circular(50),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: BottomNavigationBar(
            backgroundColor: Colors.white,
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFF6351EC),
            unselectedItemColor: Colors.grey.shade400,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            elevation: 0,

            // --- This section correctly defines your 4 buttons ---
            items: [
              BottomNavigationBarItem(
                label: 'Home',
                icon: Icon(
                  _currentIndex == 0 ? Icons.home_filled : Icons.home_outlined,
                  size: 30,
                ),
              ),
              BottomNavigationBarItem(
                label: 'Bookings',
                icon: Icon(
                  _currentIndex == 1
                      ? Icons.confirmation_number
                      : Icons.confirmation_number_outlined,
                  size: 30,
                ),
              ),
              BottomNavigationBarItem(
                label: 'Chat',
                icon: Icon(
                  _currentIndex == 2
                      ? Icons.chat_bubble
                      : Icons.chat_bubble_outline,
                  size: 30,
                ),
              ),
              BottomNavigationBarItem(
                label: 'Profile',
                icon: Icon(
                  _currentIndex == 3 ? Icons.person : Icons.person_outline,
                  size: 30,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
