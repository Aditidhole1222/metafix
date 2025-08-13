import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/auth_service.dart';
import '../../../features/doctor/models/doctor.dart';
import '../../../features/user/models/appointment.dart';
import '../../../main.dart';
import '../../../core/services/realtime_db_service.dart';

class BookAppointmentScreen extends StatefulWidget {
  final Doctor doctor;

  const BookAppointmentScreen({super.key, required this.doctor});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final RealtimeDbService _rtdbService = RealtimeDbService();
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  bool _loading = false;
  List<String> _availableTimeSlots = [];
  List<Map<String, dynamic>> _myAppointments = [];
  bool _appointmentsLoading = true;
  String? _userId;

  @override
  void initState() {
    super.initState();
    final user = AuthService().auth.currentUser;
    _userId = user?.uid;
    _loadAvailableTimeSlots();
    _listenToMyAppointments();
  }

  void _loadAvailableTimeSlots() async {
    final today = DateTime.now();
    final dayName = _getDayName(today.weekday);
    final slots = await _rtdbService.getDoctorScheduleDay(
      doctorId: widget.doctor.id,
      dayOfWeek: dayName,
    );
    setState(() {
      _availableTimeSlots =
          slots
              .where((s) => s['status'] == 'available')
              .map((s) => s['time'] as String)
              .toList();
    });
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return 'Monday';
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _selectedTimeSlot = null;
      });
      _loadAvailableTimeSlotsForDate(picked);
    }
  }

  void _loadAvailableTimeSlotsForDate(DateTime date) async {
    final dayName = _getDayName(date.weekday);
    final slots = await _rtdbService.getDoctorScheduleDay(
      doctorId: widget.doctor.id,
      dayOfWeek: dayName,
    );
    setState(() {
      _availableTimeSlots =
          slots
              .where((s) => s['status'] == 'available')
              .map((s) => s['time'] as String)
              .toList();
    });
  }

  Future<void> _bookAppointment() async {
    if (_selectedDate == null || _selectedTimeSlot == null || _userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date and time')),
      );
      return;
    }
    setState(() {
      _loading = true;
    });
    try {
      // 1. Create appointment in RTDB
      await _rtdbService.createAppointment(
        doctorId: widget.doctor.id,
        userId: _userId!,
        date: _selectedDate!.toIso8601String(),
        time: _selectedTimeSlot!,
        status: 'pending',
        notes: '',
      );
      // 2. Update the doctor's schedule slot as booked
      final dayName = _getDayName(_selectedDate!.weekday);
      final rawSlots = await _rtdbService.getDoctorScheduleDay(
        doctorId: widget.doctor.id,
        dayOfWeek: dayName,
      );
      final slots =
          (rawSlots as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
      final idx = slots.indexWhere((s) => s['time'] == _selectedTimeSlot);
      if (idx == -1) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Selected slot not available. Please try another.'),
            ),
          );
        }
        setState(() {
          _loading = false;
        });
        return;
      }
      slots[idx]['status'] = 'booked';
      slots[idx]['bookedBy'] = _userId!;
      await _rtdbService.setDoctorScheduleDay(
        doctorId: widget.doctor.id,
        dayOfWeek: dayName,
        slots: slots,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Appointment booked successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error:  ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _listenToMyAppointments() {
    if (_userId == null) return;
    _rtdbService.streamUserAppointments(_userId!).listen((data) {
      if (mounted) {
        final List<Map<String, dynamic>> appointments =
            data.values.map((e) => Map<String, dynamic>.from(e)).toList();
        // Sort by date if possible
        appointments.sort((a, b) {
          final aDate = DateTime.tryParse(a['date'] ?? '') ?? DateTime(1970);
          final bDate = DateTime.tryParse(b['date'] ?? '') ?? DateTime(1970);
          return aDate.compareTo(bDate);
        });
        setState(() {
          _myAppointments = appointments;
          _appointmentsLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        title: const Text('Book Appointment'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Doctor Info Card
            _buildDoctorInfoCard(),
            const SizedBox(height: 24),

            // Date Selection
            _buildDateSelection(),
            const SizedBox(height: 24),

            // Time Slot Selection
            _buildTimeSlotSelection(),
            const SizedBox(height: 32),

            // Book Button
            _buildBookButton(),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            Text(
              'My Appointments',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24522c),
              ),
            ),
            const SizedBox(height: 12),
            _appointmentsLoading
                ? const MetaFixLoading()
                : _myAppointments.isEmpty
                ? const Text('No appointments yet.')
                : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _myAppointments.length,
                  itemBuilder: (context, index) {
                    final apt = _myAppointments[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF24522c),
                        ),
                        title: Text(
                          apt['date'] != null && apt['time'] != null
                              ? '${DateTime.tryParse(apt['date'])?.day ?? ''}/${DateTime.tryParse(apt['date'])?.month ?? ''}/${DateTime.tryParse(apt['date'])?.year ?? ''} - ${apt['time']}'
                              : apt['time'] ?? '',
                        ),
                        subtitle: Text('Status: ${apt['status']}'),
                        trailing:
                            apt['status'] == 'pending'
                                ? const Icon(
                                  Icons.hourglass_empty,
                                  color: Colors.orange,
                                )
                                : apt['status'] == 'confirmed'
                                ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                )
                                : apt['status'] == 'cancelled'
                                ? const Icon(Icons.cancel, color: Colors.red)
                                : null,
                      ),
                    );
                  },
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage:
                  widget.doctor.photoUrl != null
                      ? NetworkImage(widget.doctor.photoUrl!)
                      : null,
              backgroundColor: const Color(0xFF24522c),
              child:
                  widget.doctor.photoUrl == null
                      ? const Icon(
                        Icons.medical_services,
                        color: Colors.white,
                        size: 30,
                      )
                      : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dr. ${widget.doctor.name}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF24522c),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.doctor.specialization ?? 'Orthopedic Specialist',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.doctor.clinicName ?? 'Clinic',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Date',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24522c),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Color(0xFF24522c)),
                    const SizedBox(width: 12),
                    Text(
                      _selectedDate != null
                          ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                          : 'Select a date',
                      style: TextStyle(
                        fontSize: 16,
                        color:
                            _selectedDate != null
                                ? Colors.black
                                : Colors.grey[600],
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlotSelection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Time',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24522c),
              ),
            ),
            const SizedBox(height: 12),
            if (_selectedDate == null)
              const Text(
                'Please select a date first',
                style: TextStyle(color: Colors.grey),
              )
            else if (_availableTimeSlots.isEmpty)
              const Text(
                'No available time slots for this date',
                style: TextStyle(color: Colors.grey),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    _availableTimeSlots.map((timeSlot) {
                      final isSelected = _selectedTimeSlot == timeSlot;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedTimeSlot = timeSlot;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? const Color(0xFF24522c)
                                    : Colors.grey[200],
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color:
                                  isSelected
                                      ? const Color(0xFF24522c)
                                      : Colors.grey[300]!,
                            ),
                          ),
                          child: Text(
                            timeSlot,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight:
                                  isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _loading ? null : _bookAppointment,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF24522c),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 4,
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        child:
            _loading
                ? SizedBox(height: 20, width: 20, child: MetaFixLoading())
                : const Text('Book Appointment'),
      ),
    );
  }
}
