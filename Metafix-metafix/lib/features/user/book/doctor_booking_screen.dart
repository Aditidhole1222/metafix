import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../doctor/models/doctor.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../main.dart';

class DoctorBookingScreen extends StatefulWidget {
  const DoctorBookingScreen({super.key});

  @override
  State<DoctorBookingScreen> createState() => _DoctorBookingScreenState();
}

class _DoctorBookingScreenState extends State<DoctorBookingScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  List<Doctor> _doctors = [];
  bool _loading = true;
  Doctor? _selectedDoctor;
  DoctorSchedule? _doctorSchedule;
  String? _userId;
  String? _userName;
  String? _selectedDay;
  String? _selectedTime;
  bool _paying = false;
  String? _paymentStatus;

  final List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  final List<String> _timeSlots = [
    '08:00 AM',
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
    '05:00 PM',
    '06:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    final user = AuthService().auth.currentUser;
    _userId = user?.uid ?? 'demo_user_id';
    _userName = user?.displayName ?? 'Demo User';
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    setState(() => _loading = true);
    try {
      final query =
          await FirebaseFirestore.instance
              .collection('doctors')
              .where('isApproved', isEqualTo: true)
              .get();

      var doctors =
          query.docs
              .map((doc) => Doctor.fromMap({...doc.data(), 'id': doc.id}))
              .toList();

      // If no doctors found, add some mock data for testing
      if (doctors.isEmpty) {
        doctors = [
          Doctor(
            id: 'demo_doctor_1',
            name: 'Dr. Sarah Johnson',
            email: 'sarah.johnson@metafix.com',
            photoUrl:
                'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=150&h=150&fit=crop&crop=face',
            specialization: 'Orthopedic Surgeon',
            clinicName: 'MetaFix Orthopedic Clinic',
            clinicAddress: '123 Medical Center Dr, City',
            latitude: 40.7128,
            longitude: -74.0060,
            phoneNumber: '+1-555-0123',
            isApproved: true,
            isAvailable: true,
            availability: {
              'Monday': ['09:00 AM', '05:00 PM'],
              'Tuesday': ['09:00 AM', '05:00 PM'],
              'Wednesday': ['09:00 AM', '05:00 PM'],
              'Thursday': ['09:00 AM', '05:00 PM'],
              'Friday': ['09:00 AM', '05:00 PM'],
            },
            appointments: [],
            patients: [],
            reports: [],
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          Doctor(
            id: 'demo_doctor_2',
            name: 'Dr. Michael Chen',
            email: 'michael.chen@metafix.com',
            photoUrl:
                'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=150&h=150&fit=crop&crop=face',
            specialization: 'Podiatrist',
            clinicName: 'MetaFix Foot Care',
            clinicAddress: '456 Health Plaza, City',
            latitude: 40.7589,
            longitude: -73.9851,
            phoneNumber: '+1-555-0456',
            isApproved: true,
            isAvailable: true,
            availability: {
              'Monday': ['08:00 AM', '06:00 PM'],
              'Tuesday': ['08:00 AM', '06:00 PM'],
              'Wednesday': ['08:00 AM', '06:00 PM'],
              'Thursday': ['08:00 AM', '06:00 PM'],
              'Friday': ['08:00 AM', '06:00 PM'],
              'Saturday': ['09:00 AM', '02:00 PM'],
            },
            appointments: [],
            patients: [],
            reports: [],
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          Doctor(
            id: 'demo_doctor_3',
            name: 'Dr. Emily Rodriguez',
            email: 'emily.rodriguez@metafix.com',
            photoUrl:
                'https://images.unsplash.com/photo-1594824476967-48c8b964273f?w=150&h=150&fit=crop&crop=face',
            specialization: 'Sports Medicine',
            clinicName: 'MetaFix Sports Medicine',
            clinicAddress: '789 Fitness Ave, City',
            latitude: 40.7505,
            longitude: -73.9934,
            phoneNumber: '+1-555-0789',
            isApproved: true,
            isAvailable: true,
            availability: {
              'Monday': ['10:00 AM', '07:00 PM'],
              'Tuesday': ['10:00 AM', '07:00 PM'],
              'Wednesday': ['10:00 AM', '07:00 PM'],
              'Thursday': ['10:00 AM', '07:00 PM'],
              'Friday': ['10:00 AM', '07:00 PM'],
            },
            appointments: [],
            patients: [],
            reports: [],
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        ];
      }

      setState(() {
        _doctors = doctors;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading doctors: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _loadDoctorSchedule(String doctorId) async {
    setState(() => _loading = true);
    final data = await _firestoreService.getDoctorSchedule(doctorId);
    if (data != null) {
      setState(() {
        _doctorSchedule = DoctorSchedule.fromMap(doctorId, data);
        _loading = false;
      });
    } else {
      setState(() {
        _doctorSchedule = null;
        _loading = false;
      });
    }
  }

  Future<void> _bookSlot() async {
    if (_selectedDoctor == null ||
        _userId == null ||
        _userName == null ||
        _selectedDay == null ||
        _selectedTime == null)
      return;
    await _firestoreService.bookSlot(
      doctorId: _selectedDoctor!.id,
      day: _selectedDay!,
      time: _selectedTime!,
      userId: _userId!,
      userName: _userName!,
    );
    // Add notification for doctor
    await _firestoreService.addDoctorNotification(_selectedDoctor!.id, {
      'title': 'New Appointment Booked',
      'body': '$_userName booked a slot on $_selectedDay at $_selectedTime.',
      'userId': _userId!,
      'userName': _userName!,
      'day': _selectedDay!,
      'time': _selectedTime!,
      'type': 'booking',
    });
    await _loadDoctorSchedule(_selectedDoctor!.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Appointment booked!'),
        backgroundColor: Colors.green,
      ),
    );
    setState(() {
      _selectedDay = null;
      _selectedTime = null;
    });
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
        title: const Text('Book Appointment'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body:
          _loading
              ? const MetaFixLoading()
              : _selectedDoctor == null
              ? _buildDoctorList()
              : Column(
                children: [
                  if (_paymentStatus != null)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        _paymentStatus!,
                        style: TextStyle(
                          color:
                              _paymentStatus!.contains('success')
                                  ? Colors.green
                                  : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Expanded(child: _buildDoctorSchedule()),
                ],
              ),
      bottomNavigationBar:
          _selectedDoctor != null &&
                  _selectedDay != null &&
                  _selectedTime != null
              ? Padding(
                padding: const EdgeInsets.all(16.0),
                child:
                    _paying
                        ? const MetaFixLoading()
                        : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: _bookSlot,
                          child: const Text('Book Now'),
                        ),
              )
              : null,
    );
  }

  Widget _buildDoctorList() {
    if (_doctors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No doctors available',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Please check back later or contact support',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(
                Icons.medical_services,
                color: Color(0xFF24522c),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Available Doctors (${_doctors.length})',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24522c),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _doctors.length,
            itemBuilder: (context, index) {
              final doctor = _doctors[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  onTap: () async {
                    setState(() {
                      _selectedDoctor = doctor;
                      _selectedDay = null;
                      _selectedTime = null;
                    });
                    await _loadDoctorSchedule(doctor.id);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: const Color(0xFF24522c).withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child:
                                doctor.photoUrl != null &&
                                        doctor.photoUrl!.isNotEmpty
                                    ? Image.network(
                                      doctor.photoUrl!,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) {
                                        return Container(
                                          decoration: BoxDecoration(
                                            color: const Color(
                                              0xFF24522c,
                                            ).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              28,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.medical_services,
                                            color: Color(0xFF24522c),
                                            size: 30,
                                          ),
                                        );
                                      },
                                    )
                                    : Container(
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF24522c,
                                        ).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(28),
                                      ),
                                      child: const Icon(
                                        Icons.medical_services,
                                        color: Color(0xFF24522c),
                                        size: 30,
                                      ),
                                    ),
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
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF24522c),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                doctor.specialization ?? 'General Practitioner',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (doctor.clinicName != null)
                                Text(
                                  doctor.clinicName!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 16,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      doctor.clinicAddress ??
                                          'Address not available',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Available',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDoctorSchedule() {
    if (_doctorSchedule == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.schedule_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No schedule available',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'This doctor hasn\'t set their schedule yet',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Doctor Info
        ListTile(
          leading: CircleAvatar(
            backgroundImage:
                _selectedDoctor!.photoUrl != null &&
                        _selectedDoctor!.photoUrl!.isNotEmpty
                    ? NetworkImage(_selectedDoctor!.photoUrl!)
                    : null,
            child:
                (_selectedDoctor!.photoUrl == null ||
                        _selectedDoctor!.photoUrl!.isEmpty)
                    ? const Icon(Icons.person)
                    : null,
          ),
          title: Text(_selectedDoctor!.name),
          subtitle: Text(_selectedDoctor!.specialization ?? ''),
          trailing: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed:
                () => setState(() {
                  _selectedDoctor = null;
                  _selectedDay = null;
                  _selectedTime = null;
                }),
          ),
        ),
        const SizedBox(height: 16),
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildLegendItem('Available', Colors.green[200]!),
            _buildLegendItem('Booked', Colors.orange[200]!),
            _buildLegendItem('Unavailable', Colors.grey[300]!),
          ],
        ),
        const SizedBox(height: 16),
        // Schedule List
        ..._days.map((day) {
          final slots = _doctorSchedule!.weekSlots[day] ?? [];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children:
                        _timeSlots.map((time) {
                          final slot = slots.firstWhere(
                            (s) => s.time == time,
                            orElse: () => Slot(time: '__MISSING__'),
                          );
                          Color color;
                          IconData icon;
                          bool canBook = false;
                          String? bookedName;
                          if (slot.time == '__MISSING__') {
                            color = Colors.grey[100]!;
                            icon = Icons.block;
                          } else if (slot.status == SlotStatus.booked) {
                            color = Colors.orange[200]!;
                            icon = Icons.event_busy;
                            bookedName = slot.bookedUserName ?? 'Booked';
                          } else if (slot.status == SlotStatus.available) {
                            color =
                                (_selectedDay == day && _selectedTime == time)
                                    ? Colors.green[700]!
                                    : Colors.green[200]!;
                            icon = Icons.check_circle;
                            canBook = true;
                          } else {
                            color = Colors.grey[300]!;
                            icon = Icons.block;
                          }
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeInOut,
                            child: ChoiceChip(
                              label:
                                  bookedName != null
                                      ? Text(
                                        bookedName,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                      : Text(
                                        time,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                              avatar: Icon(icon, size: 20, color: Colors.white),
                              selected:
                                  _selectedDay == day && _selectedTime == time,
                              selectedColor: Colors.green[700],
                              backgroundColor: color,
                              labelStyle: TextStyle(
                                color:
                                    bookedName != null
                                        ? Colors.white
                                        : (_selectedDay == day &&
                                                _selectedTime == time
                                            ? Colors.white
                                            : Colors.black),
                                fontWeight: FontWeight.w600,
                              ),
                              shape: StadiumBorder(),
                              onSelected:
                                  canBook
                                      ? (_) => setState(() {
                                        _selectedDay = day;
                                        _selectedTime = time;
                                      })
                                      : null,
                            ),
                          );
                        }).toList(),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
        // Selected Appointment Info & Clear Selection
        if (_selectedDay != null && _selectedTime != null)
          Column(
            children: [
              Card(
                color: Colors.green[50],
                child: ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: const Text('Selected Appointment'),
                  subtitle: Text('$_selectedDay at $_selectedTime'),
                  trailing: IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: 'Clear Selection',
                    onPressed:
                        () => setState(() {
                          _selectedDay = null;
                          _selectedTime = null;
                        }),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey[400]!),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
