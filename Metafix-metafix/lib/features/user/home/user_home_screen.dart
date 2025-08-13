import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../features/user/models/user.dart';
import '../../../features/doctor/models/doctor.dart';
import '../../../main.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  User? _currentUser;
  List<Doctor> _topDoctors = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadTopDoctors();
  }

  Future<void> _loadUserData() async {
    try {
      final user = AuthService().auth.currentUser;
      if (user != null) {
        final userData = await FirestoreService().getUser(user.uid);
        setState(() {
          _currentUser = userData;
        });
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _loadTopDoctors() async {
    try {
      final doctors = await FirestoreService().getTopDoctors();
      setState(() {
        _topDoctors = doctors;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        leading: IconButton(
          icon: SvgPicture.asset('idea/Icons/menu.svg', width: 28, height: 28),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: const Text('Home'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              _buildWelcomeSection(),
              const SizedBox(height: 24),

              // Search Bar
              _buildSearchBar(),
              const SizedBox(height: 24),

              // Top Doctors Section
              _buildTopDoctorsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundImage:
              _currentUser?.photoUrl != null
                  ? NetworkImage(_currentUser!.photoUrl!)
                  : null,
          backgroundColor: const Color(0xFF24522c),
          child:
              _currentUser?.photoUrl == null
                  ? const Icon(Icons.person, color: Colors.white, size: 30)
                  : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, ${_currentUser?.name ?? 'User'}!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24522c),
                ),
              ),
              Text(
                'Find the best orthopedic care near you',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search for doctors...',
          prefixIcon: const Icon(Icons.search, color: Color(0xFF24522c)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
        onSubmitted: (value) {
          // Navigate to search results
          Navigator.pushNamed(context, '/doctors-search', arguments: value);
        },
      ),
    );
  }

  Widget _buildTopDoctorsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Top Physiotherapists in your area',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF24522c),
          ),
        ),
        const SizedBox(height: 16),
        _loading
            ? const MetaFixLoading()
            : _topDoctors.isEmpty
            ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medical_services, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text(
                    'No doctors available in your area',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
            : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _topDoctors.length,
              itemBuilder: (context, index) {
                final doctor = _topDoctors[index];
                return _buildDoctorCard(doctor);
              },
            ),
      ],
    );
  }

  Widget _buildDoctorCard(Doctor doctor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          // Navigate to doctor details
          Navigator.pushNamed(context, '/doctor-details', arguments: doctor);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.medical_services, color: Color(0xFF24522c), size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF24522c),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doctor.specialization ?? 'Orthopedic Specialist',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doctor.clinicName ?? 'Clinic',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
