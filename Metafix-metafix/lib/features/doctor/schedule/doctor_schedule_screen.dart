import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firestore_service.dart';
import '../../doctor/models/doctor.dart';
import '../../../core/services/auth_service.dart';
import '../../../main.dart';
import '../../../core/services/realtime_db_service.dart';

class DoctorScheduleScreen extends StatefulWidget {
  const DoctorScheduleScreen({super.key});

  @override
  State<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends State<DoctorScheduleScreen> {
  final RealtimeDbService _rtdbService = RealtimeDbService();
  DoctorSchedule? _doctorSchedule;
  bool _loading = true;
  String? _doctorId;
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
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/login');
      });
      return;
    }
    _doctorId = user.uid;
    _listenToSchedule();
  }

  void _listenToSchedule() {
    setState(() => _loading = true);
    print('🔍 Listening to schedule for doctor: $_doctorId');
    _rtdbService
        .streamDoctorSchedule(_doctorId!)
        .listen(
          (data) {
            print('📊 Received schedule data: $data');
            if (data != null) {
              final weekSlots = <String, List<Slot>>{};
              for (final day in _days) {
                final slotsList = (data[day] as List?) ?? [];
                weekSlots[day] =
                    slotsList
                        .map(
                          (slotMap) =>
                              Slot.fromMap(Map<String, dynamic>.from(slotMap)),
                        )
                        .toList();
              }
              setState(() {
                _doctorSchedule = DoctorSchedule(
                  doctorId: _doctorId!,
                  weekSlots: weekSlots,
                );
                _loading = false;
              });
            } else {
              // Initialize empty schedule
              _initializeEmptySchedule();
            }
          },
          onError: (error) {
            print('Error listening to schedule: $error');
            setState(() {
              _loading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error loading schedule: $error'),
                backgroundColor: Colors.red,
              ),
            );
          },
        );
  }

  void _initializeEmptySchedule() {
    final weekSlots = <String, List<Slot>>{};
    for (final day in _days) {
      weekSlots[day] = _timeSlots.map((t) => Slot(time: t)).toList();
    }
    setState(() {
      _doctorSchedule = DoctorSchedule(
        doctorId: _doctorId!,
        weekSlots: weekSlots,
      );
      _loading = false;
    });
  }

  Future<void> _saveSchedule() async {
    if (_doctorSchedule == null) return;
    for (final day in _days) {
      final slots = _doctorSchedule!.weekSlots[day]!;
      await _rtdbService.setDoctorScheduleDay(
        doctorId: _doctorId!,
        dayOfWeek: day,
        slots: slots.map((s) => s.toMap()).toList(),
      );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Schedule updated successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _toggleSlot(String day, String time) async {
    print('🔄 Toggling slot: $day at $time');
    if (_doctorSchedule == null) return;
    final slots = _doctorSchedule!.weekSlots[day]!;
    final idx = slots.indexWhere((s) => s.time == time);
    if (idx == -1) return;

    final slot = slots[idx];
    if (slot.status == SlotStatus.booked) return;

    setState(() {
      slots[idx] = Slot(
        time: slot.time,
        status:
            slot.status == SlotStatus.available
                ? SlotStatus.unavailable
                : SlotStatus.available,
      );
    });

    // Save the updated day's slots to RTDB
    try {
      print('💾 Saving schedule to Firebase...');
      await _rtdbService.setDoctorScheduleDay(
        doctorId: _doctorId!,
        dayOfWeek: day,
        slots: slots.map((s) => s.toMap()).toList(),
      );
      print('✅ Schedule saved successfully');
    } catch (e) {
      print('❌ Error saving schedule: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving schedule: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
        title: const Text('Schedule'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveSchedule),
        ],
      ),
      body:
          _loading
              ? const MetaFixLoading()
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [_buildScheduleGrid()],
                ),
              ),
    );
  }

  Widget _buildScheduleGrid() {
    if (_doctorSchedule == null) {
      return const Center(child: Text('No schedule data available'));
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schedule, color: Color(0xFF24522c), size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Weekly Schedule',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF24522c),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Legend
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildLegendItem('Available', Colors.green[200]!),
                _buildLegendItem('Unavailable', Colors.grey[300]!),
                _buildLegendItem('Booked', Colors.orange[200]!),
              ],
            ),
            const SizedBox(height: 20),
            // Schedule Grid
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _buildScheduleTable(),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tap on time slots to toggle availability. Booked slots cannot be changed.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue,
                        fontStyle: FontStyle.italic,
                      ),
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

  Widget _buildScheduleTable() {
    return Container(
      constraints: const BoxConstraints(minWidth: 800),
      child: Column(
        children: [
          // Header row
          Row(
            children: [
              SizedBox(
                width: 100,
                child: const Text(
                  'Time',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF24522c),
                  ),
                ),
              ),
              ..._days.map(
                (day) => Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF24522c).withOpacity(0.1),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF24522c),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Time slots rows
          ..._timeSlots.map(
            (timeSlot) => Row(
              children: [
                SizedBox(
                  width: 100,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      timeSlot,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                ..._days.map((day) => _buildSlotCell(day, timeSlot)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCell(String day, String timeSlot) {
    if (_doctorSchedule == null) {
      return Expanded(
        child: Container(
          height: 40,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            border: Border.all(color: Colors.grey[300]!),
          ),
        ),
      );
    }

    final slots = _doctorSchedule!.weekSlots[day] ?? [];
    final slot = slots.firstWhere(
      (s) => s.time == timeSlot,
      orElse: () => Slot(time: timeSlot, status: SlotStatus.unavailable),
    );

    Color cellColor;
    Widget child;
    bool canToggle = false;

    if (slot.status == SlotStatus.booked) {
      cellColor = Colors.orange[200]!;
      child = Center(
        child: Text(
          slot.bookedUserName ?? 'Booked',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      );
    } else if (slot.status == SlotStatus.available) {
      cellColor = Colors.green[200]!;
      child = const Icon(Icons.check, color: Colors.white, size: 20);
      canToggle = true;
    } else {
      cellColor = Colors.grey[300]!;
      child = const Icon(Icons.close, color: Colors.white, size: 20);
      canToggle = true;
    }

    return Expanded(
      child: GestureDetector(
        onTap: canToggle ? () => _toggleSlot(day, timeSlot) : null,
        child: Container(
          height: 40,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: cellColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey[400]!, width: 1),
          ),
          child: child,
        ),
      ),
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
