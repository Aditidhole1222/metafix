import 'package:flutter/material.dart';
import 'home/user_home_screen.dart';
import 'doctors_nearby/doctors_nearby_screen.dart';
import 'book/doctor_booking_screen.dart';
import 'shop/shop_screen.dart';
import 'profile/user_profile_screen.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MainUserNavigation extends StatefulWidget {
  const MainUserNavigation({super.key});

  @override
  State<MainUserNavigation> createState() => _MainUserNavigationState();
}

class _MainUserNavigationState extends State<MainUserNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const UserHomeScreen(),
    const DoctorsNearbyScreen(),
    const DoctorBookingScreen(),
    const ShopScreen(),
    const UserProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    final navItems = [
      {
        'icon': Container(
          decoration: BoxDecoration(
            color: const Color(0xFF24522c),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(8),
          child: SvgPicture.asset(
            'assets/icons/user.svg',
            width: 36,
            height: 36,
            color: Colors.white,
          ),
        ),
        'label': 'Home',
      },
      {
        'icon': Container(
          decoration: BoxDecoration(
            color: const Color(0xFF24522c),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(8),
          child: SvgPicture.asset(
            'assets/icons/doctor.svg',
            width: 36,
            height: 36,
            color: Colors.white,
          ),
        ),
        'label': 'Doctors',
      },
      {
        'icon': Container(
          decoration: BoxDecoration(
            color: const Color(0xFF24522c),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(8),
          child: SvgPicture.asset(
            'assets/icons/calendarschedule.svg',
            width: 36,
            height: 36,
            color: Colors.white,
          ),
        ),
        'label': 'Book',
      },
      {
        'icon': Container(
          decoration: BoxDecoration(
            color: const Color(0xFF24522c),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(8),
          child: SvgPicture.asset(
            'assets/icons/shopping_bag.svg',
            width: 36,
            height: 36,
            color: Colors.white,
          ),
        ),
        'label': 'Shop',
      },
      {
        'icon': Container(
          decoration: BoxDecoration(
            color: const Color(0xFF24522c),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(8),
          child: SvgPicture.asset(
            'assets/icons/user.svg',
            width: 36,
            height: 36,
            color: Colors.white,
          ),
        ),
        'label': 'Profile',
      },
    ];
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 24),
          Center(
            child: Image.asset(
              'assets/icons/metaflix.png',
              width: 64,
              height: 64,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child:
                isWide
                    ? Row(
                      children: [
                        // Sidebar
                        Container(
                          width: 220,
                          color: Colors.white,
                          child: Column(
                            children: [
                              const SizedBox(height: 40),
                              for (int i = 0; i < navItems.length; i++)
                                ListTile(
                                  leading: navItems[i]['icon'] as Widget,
                                  title: Text(
                                    navItems[i]['label'] as String,
                                    style: TextStyle(
                                      color:
                                          _currentIndex == i
                                              ? const Color(0xFF24522c)
                                              : Colors.grey,
                                      fontWeight:
                                          _currentIndex == i
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                    ),
                                  ),
                                  selected: _currentIndex == i,
                                  onTap: () {
                                    setState(() {
                                      _currentIndex = i;
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                        Expanded(child: _screens[_currentIndex]),
                      ],
                    )
                    : _screens[_currentIndex],
          ),
        ],
      ),
      floatingActionButton:
          !isWide && _currentIndex == 2
              ? SizedBox(
                width: 80,
                height: 80,
                child: FloatingActionButton.extended(
                  onPressed: () {
                    setState(() {
                      _currentIndex = 2;
                    });
                  },
                  backgroundColor: const Color(0xFF24522c),
                  icon: SvgPicture.asset(
                    'assets/icons/calendarschedule.svg',
                    width: 40,
                    height: 40,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'BOOK',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
              )
              : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar:
          isWide
              ? null
              : BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                selectedItemColor: const Color(0xFF24522c),
                unselectedItemColor: Colors.grey,
                items:
                    navItems
                        .map(
                          (item) => BottomNavigationBarItem(
                            icon: item['icon'] as Widget,
                            label: item['label'] as String,
                          ),
                        )
                        .toList(),
              ),
    );
  }
}
