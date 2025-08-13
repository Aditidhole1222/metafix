import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/auth_service.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  bool _loading = false;
  String? _doctorId;

  // Mock data for appointments
  final List<Map<String, dynamic>> _todayAppointments = [
    {
      'patientName': 'Rahul Sharma',
      'time': '09:00 AM',
      'type': 'Consultation',
      'status': 'Confirmed',
      'age': 35,
      'gender': 'Male',
    },
    {
      'patientName': 'Priya Patel',
      'time': '11:30 AM',
      'type': 'Follow-up',
      'status': 'Confirmed',
      'age': 28,
      'gender': 'Female',
    },
    {
      'patientName': 'Amit Kumar',
      'time': '02:00 PM',
      'type': 'Emergency',
      'status': 'Pending',
      'age': 42,
      'gender': 'Male',
    },
  ];

  // Mock earnings data
  final List<Map<String, dynamic>> _weeklyEarnings = [
    {'day': 'Mon', 'amount': 2500},
    {'day': 'Tue', 'amount': 3200},
    {'day': 'Wed', 'amount': 2800},
    {'day': 'Thu', 'amount': 3500},
    {'day': 'Fri', 'amount': 3000},
    {'day': 'Sat', 'amount': 2000},
    {'day': 'Sun', 'amount': 0},
  ];

  @override
  void initState() {
    super.initState();
    final user = AuthService().auth.currentUser;
    _doctorId = user?.uid;
    // Simulate loading
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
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
        title: const Text('Doctor Dashboard'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
        ],
      ),
      body:
          _loading
              ? const MetaFixLoading()
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_doctorId != null)
                      _buildNotificationsSection(_doctorId!),
                    const SizedBox(height: 24),
                    // Welcome Section
                    _buildWelcomeSection(),
                    const SizedBox(height: 24),
                    // Stats Cards
                    _buildStatsSection(),
                    const SizedBox(height: 24),
                    // Earnings Chart
                    _buildEarningsChart(),
                    const SizedBox(height: 24),
                    // Today's Appointments
                    _buildTodayAppointments(),
                    const SizedBox(height: 24),
                    // Quick Actions
                    _buildQuickActions(),
                  ],
                ),
              ),
    );
  }

  Widget _buildNotificationsSection(String doctorId) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirestoreService().getDoctorNotifications(doctorId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final notifications = snapshot.data ?? [];
        if (notifications.isEmpty) {
          return const SizedBox();
        }
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF24522c),
                  ),
                ),
                const SizedBox(height: 12),
                ...notifications
                    .take(5)
                    .map(
                      (notif) => ListTile(
                        leading:
                            notif['read'] == false
                                ? const Icon(
                                  Icons.circle,
                                  color: Colors.red,
                                  size: 12,
                                )
                                : const Icon(
                                  Icons.circle_outlined,
                                  color: Colors.grey,
                                  size: 12,
                                ),
                        title: Text(
                          notif['title'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(notif['body'] ?? ''),
                        trailing:
                            notif['read'] == false
                                ? TextButton(
                                  onPressed: () async {
                                    await FirestoreService()
                                        .markDoctorNotificationRead(
                                          doctorId,
                                          notif['id'],
                                        );
                                  },
                                  child: const Text('Mark as read'),
                                )
                                : null,
                        dense: true,
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Color(0xFF24522c), Color(0xFF4a7c59)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: const AssetImage(
                  'assets/images/default_profile.png',
                ),
                backgroundColor: const Color(0xFF24522c),
                child: const Icon(Icons.person, color: Colors.white, size: 50),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome, Dr. Smith!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Orthopedic Specialist',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'MetaFix Orthopedic Clinic',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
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
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Today\'s Patients',
            '${_todayAppointments.length}',
            Icons.people,
            Colors.blue,
            '3 confirmed',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Weekly Earnings',
            '₹${_weeklyEarnings.fold<int>(0, (sum, day) => sum + (day['amount'] as int)).toString()}',
            Icons.attach_money,
            Colors.green,
            '+15% this week',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Rating',
            '4.8',
            Icons.star,
            Colors.orange,
            'Based on 127 reviews',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsChart() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weekly Earnings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24522c),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children:
                    _weeklyEarnings.map((day) {
                      final maxAmount = _weeklyEarnings
                          .map((d) => d['amount'] as int)
                          .reduce((a, b) => a > b ? a : b);
                      final height =
                          maxAmount > 0
                              ? (day['amount'] as int) / maxAmount.toDouble()
                              : 0.0;
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 30,
                            height: 80.0 * height,
                            decoration: BoxDecoration(
                              color: const Color(0xFF24522c),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            day['day'],
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '₹${day['amount']}',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayAppointments() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Today\'s Appointments',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24522c),
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('View all appointments')),
                );
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_todayAppointments.isEmpty)
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.calendar_today, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'No appointments scheduled for today',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ..._todayAppointments.map(
            (appointment) => _buildAppointmentCard(appointment),
          ),
      ],
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment) {
    final statusColor =
        appointment['status'] == 'Confirmed' ? Colors.green : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF24522c).withOpacity(0.1),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                Icons.person,
                color: const Color(0xFF24522c),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appointment['patientName'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${appointment['age']} years, ${appointment['gender']} • ${appointment['type']}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        appointment['time'],
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor),
              ),
              child: Text(
                appointment['status'],
                style: TextStyle(
                  fontSize: 12,
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF24522c),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildActionCard('Schedule', Icons.schedule, Colors.blue, () {
              Navigator.pushNamed(context, '/schedule');
            }),
            _buildActionCard('Patients', Icons.people, Colors.green, () {
              Navigator.pushNamed(context, '/patients');
            }),
            _buildActionCard('Reports', Icons.description, Colors.orange, () {
              Navigator.pushNamed(context, '/reports');
            }),
            _buildActionCard('Settings', Icons.settings, Colors.grey, () {
              Navigator.pushNamed(context, '/settings');
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
