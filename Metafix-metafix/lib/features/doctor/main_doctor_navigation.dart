import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dashboard/doctor_dashboard_screen.dart';
import 'appointments/doctor_appointments_screen.dart';
import 'schedule/doctor_schedule_screen.dart';
import 'profile/doctor_profile_screen.dart';

class MainDoctorNavigation extends StatefulWidget {
  const MainDoctorNavigation({super.key});

  @override
  State<MainDoctorNavigation> createState() => _MainDoctorNavigationState();
}

class _MainDoctorNavigationState extends State<MainDoctorNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DoctorDashboardScreen(),
    const DoctorAppointmentsScreen(),
    const DoctorScheduleScreen(),
    const DoctorProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    final navItems = [
      {
        'icon': SvgPicture.asset(
          'assets/icons/doctor.svg', // Dashboard icon
          width: 28,
          height: 28,
        ),
        'label': 'Dashboard',
      },
      {
        'icon': SvgPicture.asset(
          'assets/icons/calendarschedule.svg', // Appointments icon (fixed path)
          width: 28,
          height: 28,
        ),
        'label': 'Appointments',
      },
      {
        'icon': SvgPicture.asset(
          'assets/icons/calendarschedule.svg', // Schedule icon (fixed path)
          width: 28,
          height: 28,
        ),
        'label': 'Schedule',
      },
      {
        'icon': SvgPicture.asset(
          'assets/icons/user.svg', // Profile icon
          width: 28,
          height: 28,
        ),
        'label': 'Profile',
      },
    ];
    return Scaffold(
      body:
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
      drawer:
          isWide
              ? null
              : Drawer(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    const DrawerHeader(
                      decoration: BoxDecoration(color: Color(0xFF24522c)),
                      child: Text(
                        'Doctor Menu',
                        style: TextStyle(color: Colors.white, fontSize: 24),
                      ),
                    ),
                    for (int i = 0; i < navItems.length; i++)
                      ListTile(
                        leading: navItems[i]['icon'] as Widget,
                        title: Text(
                          navItems[i]['label'] as String,
                          style: TextStyle(
                            color:
                                _currentIndex == i
                                    ? const Color(0xFF24522c)
                                    : Colors.black,
                          ),
                        ),
                        selected: _currentIndex == i,
                        onTap: () {
                          setState(() {
                            _currentIndex = i;
                          });
                          Navigator.of(context).pop();
                        },
                      ),
                  ],
                ),
              ),
      appBar: AppBar(
        title: Text(navItems[_currentIndex]['label'] as String),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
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
