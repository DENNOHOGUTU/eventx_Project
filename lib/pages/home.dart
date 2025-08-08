import 'package:eventx/pages/booking.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eventx/pages/detail_page.dart';
import 'package:eventx/pages/profile.dart';
import 'package:eventx/ai/chat_screen.dart'; // Add these two lines with your other imports
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

// Event model
class Event {
  final String name;
  final String location;
  final String date;
  final String time;
  final String price;
  final String image;
  final String category;
  final String detail;

  const Event({
    required this.name,
    required this.location,
    required this.date,
    required this.time,
    required this.price,
    required this.image,
    required this.category,
    required this.detail,
  });
}

// Theme colors
class AppColors {
  static const Color primary = Color(0xFF6351EC);
  static const Color secondary = Color(0xFFF5F5FA);
  static const Color darkText = Color(0xFF2B2B2B);
  static const Color lightText = Color(0xFF8A8A8E);
}

// Sample event data
final List<Event> allEvents = [
  const Event(
    name: 'Mombasa Music Festival',
    location: 'Mombasa Beach Hotel',
    date: '2025-06-15',
    time: '6:00 PM',
    price: '25',
    image: 'images/jesse-vigil-hx837l3ND7Q-unsplash.jpg',
    category: 'Music',
    detail: 'Enjoy live performances by top Kenyan artists at Mombasa Beach!',
  ),
  const Event(
    name: 'Tech Innovators Meetup',
    location: 'Swahilipot Hub, Mombasa',
    date: '2025-06-20',
    time: '2:00 PM',
    price: '10',
    image: 'images/chuttersnap-aEnH4hJ_Mrs-unsplash.jpg',
    category: 'Festival',
    detail:
        'A networking event for developers, designers, and tech enthusiasts.',
  ),
  const Event(
    name: 'Swahili Food Fair',
    location: 'Mama Ngina Waterfront',
    date: '2025-06-25',
    time: '12:00 PM',
    price: 'Free',
    image: 'images/andrea-mininni-VLlkOJdzLG0-unsplash.jpg',
    category: 'Food',
    detail: 'Come enjoy traditional Swahili dishes, drinks, and desserts.',
  ),
  const Event(
    name: 'Swahili Attire',
    location: 'Mama Ngina Waterfront',
    date: '2025-06-25',
    time: '12:00 PM',
    price: '40',
    image: 'images/md-duran-rE9vgD_TXgM-unsplash.jpg',
    category: 'Clothing',
    detail:
        'Come showcase traditional Swahili attires, modern, and mixed dressing.',
  ),
];

final List<String> categories = [
  'All',
  'Music',
  'Clothing',
  'Festival',
  'Food',
];

final Map<String, String> categoryImages = {
  'Music': 'images/music_icon.png',
  'Clothing': 'images/clothing_icon.png',
  'Festival': 'images/festival_icon.png',
  'Food': 'images/food_icon.png',
};

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const EventHomeScreen(),
    const ChatScreen(),
    const Booking(),
    const Profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(
          context,
        ).colorScheme.onSurface.withOpacity(0.5),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Events'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number_outlined),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class EventHomeScreen extends StatefulWidget {
  const EventHomeScreen({super.key});
  @override
  State<EventHomeScreen> createState() => _EventHomeScreenState();
}

class _EventHomeScreenState extends State<EventHomeScreen> {
  String _searchText = '';
  String _selectedCategory = 'All';
  String userName = 'Guest';
  String userLocation = 'Loading location...'; // Updated initial text
  List<Event> _filteredEvents = allEvents;

  @override
  void initState() {
    super.initState();
    _loadInitialData(); // Load both name and location
  }

  Future<void> _loadInitialData() async {
    // This runs both functions at the same time for faster loading
    await Future.wait([_loadUserName(), _determinePosition()]);
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        userName = prefs.getString('userName') ?? 'Ogutu';
      });
    }
  }

  /// --- THIS IS THE EXACT LOCATION LOGIC ---
  /// Determines the current position of the device.
  ///
  /// When the location services are not enabled or permissions
  /// are denied the `Future` will return an error.
  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) setState(() => userLocation = 'Location is disabled');
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) setState(() => userLocation = 'Permission denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      if (mounted)
        setState(() => userLocation = 'Permission permanently denied');
      return;
    }

    // When we reach here, permissions are granted and we can get the position.
    try {
      Position position = await Geolocator.getCurrentPosition();
      await _getAddressFromLatLng(position);
    } catch (e) {
      if (mounted) setState(() => userLocation = 'Could not get location');
    }
  }

  // In lib/pages/home.dart -> inside the _EventHomeScreenState class

  // Replace your old _getAddressFromLatLng function with this one
  Future<void> _getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        // --- THE FIX: Intelligent address building ---
        // This logic gracefully handles missing location parts.
        String city = place.locality ?? ''; // city
        String area =
            place.subAdministrativeArea ?? ''; // county or larger region
        String country = place.country ?? ''; // country

        String finalLocation;

        // Prioritize the most specific information available
        if (city.isNotEmpty) {
          finalLocation = '$city, $country';
        } else if (area.isNotEmpty) {
          // Fallback to the sub-administrative area if city is missing
          finalLocation = '$area, $country';
        } else {
          // Fallback to just the country if all else fails
          finalLocation = country;
        }
        // --- END OF FIX ---

        if (mounted) {
          setState(() {
            userLocation = finalLocation;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => userLocation = 'Address not found');
    }
  }

  /// --- END OF LOCATION LOGIC ---

  void _filterEvents() {
    setState(() {
      _filteredEvents =
          allEvents.where((event) {
            final matchesSearch = event.name.toLowerCase().contains(
              _searchText.toLowerCase(),
            );
            final matchesCategory =
                _selectedCategory == 'All' ||
                event.category == _selectedCategory;
            return matchesSearch && matchesCategory;
          }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HomeHeader(location: userLocation, name: userName),
              const SizedBox(height: 24),
              _SearchBar(
                onChanged: (value) {
                  _searchText = value;
                  _filterEvents();
                },
              ),
              const SizedBox(height: 20),
              _CategoryFilters(
                selectedCategory: _selectedCategory,
                onCategorySelected: (category) {
                  _selectedCategory = category;
                  _filterEvents();
                },
              ),
              const SizedBox(height: 30),
              Text(
                "Upcoming Events",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _EventList(events: _filteredEvents),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final String location;
  final String name;
  const _HomeHeader({required this.location, required this.name});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyMedium?.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on, color: AppColors.lightText),
            const SizedBox(width: 6),
            Text(location, style: TextStyle(color: textColor)),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          "Hello, $name 👋",
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          "Find the best events around you.",
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: "Search events...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        contentPadding: const EdgeInsets.all(12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const _CategoryFilters({
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children:
            categories.map((cat) {
              final selected = selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: GestureDetector(
                  onTap: () => onCategorySelected(cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color:
                          selected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 4),
                      ],
                    ),
                    child: Row(
                      children: [
                        if (categoryImages.containsKey(cat))
                          Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Image.asset(
                              categoryImages[cat]!,
                              height: 20,
                              width: 20,
                            ),
                          ),
                        Text(
                          cat,
                          style: TextStyle(
                            color:
                                selected
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }
}

class _EventList extends StatelessWidget {
  final List<Event> events;
  const _EventList({required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: Text("No events found.")),
      );
    }

    return ListView.builder(
      itemCount: events.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (_, i) => EventCard(event: events[i]),
    );
  }
}

class EventCard extends StatelessWidget {
  final Event event;
  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => DetailPage(
                    name: event.name,
                    location: event.location,
                    date: event.date,
                    time: event.time,
                    price: event.price,
                    image: event.image,
                    detail: event.detail,
                  ),
            ),
          ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Image.asset(
                event.image,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: AppColors.lightText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              event.location,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    event.price == 'Free' ? 'Free' : '\$${event.price}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}





/*
pages/booking.dart'; // <-- 1. IMPORT YOUR BOOKING PAGE
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eventx/pages/detail_page.dart';
import 'package:eventx/pages/profile.dart';
import 'package:eventx/ai/chat_screen.dart';

// --- 1. Data Model for Type Safety ---
class Event {
  final String name;
  final String location;
  final String date;
  final String time;
  final String price;
  final String image;
  final String category;
  final String detail;

  const Event({
    required this.name,
    required this.location,
    required this.date,
    required this.time,
    required this.price,
    required this.image,
    required this.category,
    required this.detail,
  });
}

// --- Constants for better management ---
class AppColors {
  static const Color primary = Color(0xFF6351EC);
  static const Color secondary = Color(0xFFF5F5FA);
  static const Color darkText = Color(0xFF2B2B2B);
  static const Color lightText = Color(0xFF8A8A8E);
}

// --- Data source moved outside the widget class ---
final List<Event> allEvents = [
  const Event(
    name: 'Mombasa Music Festival',
    location: 'Mombasa Beach Hotel',
    date: '2025-06-15',
    time: '6:00 PM',
    price: '25',
    image: 'images/jesse-vigil-hx837l3ND7Q-unsplash.jpg',
    category: 'Music',
    detail: 'Enjoy live performances by top Kenyan artists at Mombasa Beach!',
  ),
  const Event(
    name: 'Tech Innovators Meetup',
    location: 'Swahilipot Hub, Mombasa',
    date: '2025-06-20',
    time: '2:00 PM',
    price: '10',
    image: 'images/chuttersnap-aEnH4hJ_Mrs-unsplash.jpg',
    category: 'Festival',
    detail:
        'A networking event for developers, designers, and tech enthusiasts.',
  ),
  const Event(
    name: 'Swahili Food Fair',
    location: 'Mama Ngina Waterfront',
    date: '2025-06-25',
    time: '12:00 PM',
    price: 'Free',
    image: 'images/andrea-mininni-VLlkOJdzLG0-unsplash.jpg',
    category: 'Food',
    detail: 'Come enjoy traditional Swahili dishes, drinks, and desserts.',
  ),
  const Event(
    name: 'Swahili Attire ',
    location: 'Mama Ngina Waterfront',
    date: '2025-06-25',
    time: '12:00 PM',
    price: '40',
    image: 'images/md-duran-rE9vgD_TXgM-unsplash.jpg',
    category: 'Clothing',
    detail:
        'Come showcase traditional Swahili attires, modern , and mixed dressing.',
  ),
];

final List<String> categories = [
  'All',
  'Music',
  'Clothing',
  'Festival',
  'Food',
];

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;

  // --- 2. ADD THE BOOKING PAGE TO THE LIST OF PAGES ---
  final List<Widget> _pages = [
    const EventHomeScreen(),
    const ChatScreen(),
    const Booking(), // Added the Booking page here
    const Profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.lightText,
        backgroundColor: Colors.white,
        // Best practice: Use 'fixed' type when you have more than 3 items
        // to ensure all labels are visible.
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          // --- 3. ADD THE CORRESPONDING ITEM TO THE NAVIGATION BAR ---
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Events'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number_outlined),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// --- The rest of your code remains exactly the same ---
// (EventHomeScreen, _HomeHeader, _SearchBar, etc.)

class EventHomeScreen extends StatefulWidget {
  const EventHomeScreen({super.key});

  @override
  State<EventHomeScreen> createState() => _EventHomeScreenState();
}

class _EventHomeScreenState extends State<EventHomeScreen> {
  String _searchText = '';
  String _selectedCategory = 'All';
  String userName = 'Guest';
  String userLocation = 'Kenya';
  List<Event> _filteredEvents = allEvents;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        userName = prefs.getString('userName') ?? 'Ogutu';
        userLocation = prefs.getString('userLocation') ?? 'Mombasa';
      });
    }
  }

  void _filterEvents() {
    setState(() {
      _filteredEvents =
          allEvents.where((event) {
            final matchesSearch = event.name.toLowerCase().contains(
              _searchText.toLowerCase(),
            );
            final matchesCategory =
                _selectedCategory == 'All' ||
                event.category == _selectedCategory;
            return matchesSearch && matchesCategory;
          }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HomeHeader(location: userLocation, name: userName),
              const SizedBox(height: 24),
              _SearchBar(
                onChanged: (value) {
                  _searchText = value;
                  _filterEvents();
                },
              ),
              const SizedBox(height: 20),
              _CategoryFilters(
                selectedCategory: _selectedCategory,
                onCategorySelected: (category) {
                  _selectedCategory = category;
                  _filterEvents();
                },
              ),
              const SizedBox(height: 30),
              const Text(
                "Upcoming Events",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _EventList(events: _filteredEvents),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final String location;
  final String name;
  const _HomeHeader({required this.location, required this.name});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on, color: AppColors.lightText),
            const SizedBox(width: 6),
            Text(location, style: const TextStyle(color: AppColors.lightText)),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          "Hello, $name 👋",
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const Text(
          "Find the best events around you.",
          style: TextStyle(color: AppColors.lightText),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: "Search events...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const _CategoryFilters({
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children:
          categories.map((cat) {
            final selected = selectedCategory == cat;
            return GestureDetector(
              onTap: () => onCategorySelected(cat),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 4),
                  ],
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.darkText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }
}

class _EventList extends StatelessWidget {
  final List<Event> events;
  const _EventList({required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text("No events found."),
        ),
      );
    }
    return ListView.builder(
      itemCount: events.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (_, i) => EventCard(event: events[i]),
    );
  }
}

class EventCard extends StatelessWidget {
  final Event event;
  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => DetailPage(
                  name: event.name,
                  location: event.location,
                  date: event.date,
                  time: event.time,
                  price: event.price,
                  image: event.image,
                  detail: event.detail,
                ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Image.asset(
                event.image,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: AppColors.lightText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              event.location,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    event.price == 'Free' ? 'Free' : '\$${event.price}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
*/