import 'package:flutter/material.dart';
import '../../../features/doctor/models/doctor.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firestore_service.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math' show cos, sqrt, asin;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../user/appointments/book_appointment_screen.dart';
import '../../../main.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DoctorsNearbyScreen extends StatefulWidget {
  const DoctorsNearbyScreen({super.key});

  @override
  State<DoctorsNearbyScreen> createState() => _DoctorsNearbyScreenState();
}

class _DoctorsNearbyScreenState extends State<DoctorsNearbyScreen> {
  List<Doctor> _doctors = [];
  bool _loading = true;
  String _searchQuery = '';
  Position? _userPosition;
  bool _showMap = false;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    setState(() => _loading = true);
    await _getUserLocation();
    final query =
        await FirebaseFirestore.instance
            .collection('doctors')
            .where('isApproved', isEqualTo: true)
            .get();
    var doctors =
        query.docs
            .map((doc) => Doctor.fromMap({...doc.data(), 'id': doc.id}))
            .toList();
    // Sort by proximity if user location and doctor location available
    if (_userPosition != null) {
      doctors.sort((a, b) {
        final d1 = _distance(
          _userPosition!.latitude,
          _userPosition!.longitude,
          a.latitude ?? 0,
          a.longitude ?? 0,
        );
        final d2 = _distance(
          _userPosition!.latitude,
          _userPosition!.longitude,
          b.latitude ?? 0,
          b.longitude ?? 0,
        );
        return d1.compareTo(d2);
      });
    }
    setState(() {
      _doctors = doctors;
      _loading = false;
    });
  }

  Future<void> _getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _userPosition = position;
      });
    } catch (e) {
      // Ignore location errors for now
    }
  }

  double _distance(double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295;
    final a =
        0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  List<Doctor> get _filteredDoctors {
    if (_searchQuery.isEmpty) {
      return _doctors;
    }
    return _doctors.where((doctor) {
      return doctor.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          doctor.specialization?.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ==
              true ||
          doctor.clinicName?.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ==
              true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/icons/metaflix.png'),
        ),
        title: const Text('Doctors Nearby'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showMap ? Icons.list : Icons.map),
            tooltip: _showMap ? 'Show List' : 'Show Map',
            onPressed: () {
              setState(() {
                _showMap = !_showMap;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search doctors...',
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
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          // Main Content
          Expanded(
            child:
                _loading
                    ? const MetaFixLoading()
                    : _showMap
                    ? _buildMapView()
                    : _filteredDoctors.isEmpty
                    ? const Center(
                      child: Text(
                        'No doctors found nearby',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                    : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredDoctors.length,
                      itemBuilder: (context, index) {
                        final doctor = _filteredDoctors[index];
                        return _buildDoctorCard(doctor);
                      },
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapView() {
    if (_userPosition == null) {
      return const Center(child: Text('Location not available'));
    }
    final markers = <Marker>{};
    for (final doctor in _filteredDoctors) {
      if (doctor.latitude != null && doctor.longitude != null) {
        markers.add(
          Marker(
            markerId: MarkerId(doctor.id),
            position: LatLng(doctor.latitude!, doctor.longitude!),
            infoWindow: InfoWindow(
              title: doctor.name,
              snippet: doctor.specialization ?? '',
              onTap: () {
                _showDoctorBottomSheet(doctor);
              },
            ),
          ),
        );
      }
    }
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(_userPosition!.latitude, _userPosition!.longitude),
        zoom: 12,
      ),
      markers: markers,
      myLocationEnabled: true,
      onMapCreated: (controller) => _mapController = controller,
    );
  }

  Widget _buildDoctorCard(Doctor doctor) {
    double? distanceKm;
    if (_userPosition != null &&
        doctor.latitude != null &&
        doctor.longitude != null) {
      distanceKm = _distance(
        _userPosition!.latitude,
        _userPosition!.longitude,
        doctor.latitude!,
        doctor.longitude!,
      );
    }
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundImage:
                  doctor.photoUrl != null && doctor.photoUrl!.isNotEmpty
                      ? NetworkImage(doctor.photoUrl!)
                      : const NetworkImage(
                        'https://cdn-icons-png.flaticon.com/512/387/387561.png',
                      ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.specialization ?? 'Specialist',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.clinicName ?? '',
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.clinicAddress ?? '',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  if (distanceKm != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        '${distanceKm.toStringAsFixed(1)} km away',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                _navigateToBooking(doctor);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF24522c),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Book'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDoctorBottomSheet(Doctor doctor) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundImage:
                        doctor.photoUrl != null && doctor.photoUrl!.isNotEmpty
                            ? NetworkImage(doctor.photoUrl!)
                            : const NetworkImage(
                              'https://cdn-icons-png.flaticon.com/512/387/387561.png',
                            ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.specialization ?? 'Specialist',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.clinicName ?? '',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.clinicAddress ?? '',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _navigateToBooking(doctor);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF24522c),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Book'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToBooking(Doctor doctor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookAppointmentScreen(doctor: doctor),
      ),
    );
  }
}

// Add a placeholder DoctorProfileScreen for navigation
class DoctorProfileScreen extends StatelessWidget {
  final Doctor doctor;
  const DoctorProfileScreen({Key? key, required this.doctor}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(doctor.name),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage:
                      doctor.photoUrl != null && doctor.photoUrl!.isNotEmpty
                          ? NetworkImage(doctor.photoUrl!)
                          : const NetworkImage(
                            'https://cdn-icons-png.flaticon.com/512/387/387561.png',
                          ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor.specialization ?? 'Specialist',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor.clinicName ?? '',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              doctor.clinicAddress ?? '',
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Booking coming soon!')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF24522c),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Book Appointment'),
            ),
          ],
        ),
      ),
    );
  }
}
