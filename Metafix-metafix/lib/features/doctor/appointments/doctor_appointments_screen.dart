import 'package:flutter/material.dart';
import '../reports/report_template_screen.dart';
import '../../../core/services/firestore_service.dart';
import '../../user/models/appointment.dart';
import '../../user/models/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/auth_service.dart';
import '../../../main.dart'; // For MetaFixLoading

class DoctorAppointmentsScreen extends StatefulWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  State<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState extends State<DoctorAppointmentsScreen> {
  String _selectedFilter = 'all'; // all, today, upcoming, completed

  List<Appointment> _allAppointments = [];
  bool _loading = false;
  Map<String, String> _userNames = {};

  List<Appointment> get _filteredAppointments {
    final now = DateTime.now();
    switch (_selectedFilter) {
      case 'today':
        return _allAppointments
            .where(
              (apt) =>
                  apt.appointmentDate.year == now.year &&
                  apt.appointmentDate.month == now.month &&
                  apt.appointmentDate.day == now.day,
            )
            .toList();
      case 'upcoming':
        return _allAppointments
            .where((apt) => apt.appointmentDate.isAfter(now))
            .toList();
      case 'completed':
        return _allAppointments
            .where(
              (apt) =>
                  apt.status.toString().toLowerCase().contains('completed'),
            )
            .toList();
      default:
        return _allAppointments;
    }
  }

  void _updateAppointmentStatus(String appointmentId, String newStatus) async {
    setState(() => _loading = true);
    final index = _allAppointments.indexWhere((apt) => apt.id == appointmentId);
    if (index != -1) {
      final updated = _allAppointments[index].copyWith(
        status: AppointmentStatus.values.firstWhere(
          (e) => e.toString().toLowerCase().contains(newStatus.toLowerCase()),
        ),
      );
      await FirestoreService().addAppointment(updated.id, updated.toMap());
      setState(() {
        _allAppointments[index] = updated;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Appointment status updated to $newStatus')),
      );
    }
    setState(() => _loading = false);
  }

  @override
  void initState() {
    super.initState();
    _listenToAppointments();
  }

  void _listenToAppointments() {
    final user = AuthService().auth.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/login');
      });
      return;
    }
    final doctorId = user.uid;
    FirebaseFirestore.instance
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .snapshots()
        .listen((query) async {
          final appointments =
              query.docs
                  .map(
                    (doc) => Appointment.fromMap({...doc.data(), 'id': doc.id}),
                  )
                  .toList();
          // Fetch user names for all unique userIds
          final userIds = appointments.map((a) => a.userId).toSet();
          final userNames = <String, String>{};
          for (final userId in userIds) {
            final user = await FirestoreService().getUser(userId);
            if (user != null) {
              userNames[userId] = user.name;
            } else {
              userNames[userId] = 'Unknown';
            }
          }
          if (mounted) {
            setState(() {
              _allAppointments = appointments;
              _userNames = userNames;
              _loading = false;
            });
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        title: const Text('Appointments'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Add appointment feature coming soon!'),
                ),
              );
            },
          ),
        ],
      ),
      body:
          _loading
              ? const MetaFixLoading()
              : Column(
                children: [
                  // Filter Chips
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('All', 'all'),
                          const SizedBox(width: 8),
                          _buildFilterChip('Today', 'today'),
                          const SizedBox(width: 8),
                          _buildFilterChip('Upcoming', 'upcoming'),
                          const SizedBox(width: 8),
                          _buildFilterChip('Completed', 'completed'),
                        ],
                      ),
                    ),
                  ),
                  // Appointments List
                  Expanded(
                    child:
                        _filteredAppointments.isEmpty
                            ? _buildEmptyState()
                            : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount: _filteredAppointments.length,
                              itemBuilder: (context, index) {
                                return _buildAppointmentCard(
                                  _filteredAppointments[index],
                                );
                              },
                            ),
                  ),
                ],
              ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No appointments found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Appointments will appear here when patients book',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = value;
        });
      },
      selectedColor: const Color(0xFF24522c),
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF24522c),
      ),
    );
  }

  Widget _buildAppointmentCard(Appointment appointment) {
    final statusColor = _getStatusColor(appointment.status.toString());
    final isCompleted = appointment.status == AppointmentStatus.completed;
    final patientName = _userNames[appointment.userId] ?? appointment.userId;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with patient info and status
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: const Color(0xFF24522c).withOpacity(0.1),
                  child: Icon(
                    Icons.person,
                    color: const Color(0xFF24522c),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Patient: $patientName',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Optionally add more info if available
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    appointment.status.toString().split('.').last,
                    style: TextStyle(
                      fontSize: 12,
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Appointment details
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  appointment.appointmentDate.toString().split(' ')[0],
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  appointment.timeSlot,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(width: 16),
                Icon(Icons.medical_services, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                // No 'type' field in Appointment model
              ],
            ),
            const SizedBox(height: 8),

            // Symptoms
            Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                // No 'symptoms' field in Appointment model
              ],
            ),
            const SizedBox(height: 8),

            // Phone number
            Row(
              children: [
                Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                // No 'phoneNumber' field in Appointment model
              ],
            ),

            // Action buttons
            if (!isCompleted) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _updateAppointmentStatus(appointment.id, 'confirmed');
                      },
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Confirm'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                        side: const BorderSide(color: Colors.green),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _updateAppointmentStatus(appointment.id, 'completed');
                      },
                      icon: const Icon(Icons.done_all, size: 16),
                      label: const Text('Complete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        side: const BorderSide(color: Colors.blue),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _updateAppointmentStatus(appointment.id, 'cancelled');
                      },
                      icon: const Icon(Icons.cancel, size: 16),
                      label: const Text('Cancel'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            // Add report button (always visible)
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => ReportTemplateScreen(
                                appointment: {
                                  'id': appointment.id,
                                  'userId': appointment.userId,
                                  'doctorId': appointment.doctorId,
                                  // Add more fields if needed
                                },
                              ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.description, size: 16),
                    label: const Text('Create/View Report'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'AppointmentStatus.confirmed':
        return Colors.green;
      case 'AppointmentStatus.pending':
        return Colors.orange;
      case 'AppointmentStatus.completed':
        return Colors.blue;
      case 'AppointmentStatus.cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
