import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/models/attendance_model.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yoklama'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Bugün'),
            Tab(text: 'Planlananlar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _TodayAttendanceTab(),
          _ScheduledAttendanceTab(),
        ],
      ),
    );
  }
}

class _TodayAttendanceTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final attendanceRepo = Provider.of<AttendanceRepository>(context);

    return StreamBuilder<List<AttendanceModel>>(
      stream: attendanceRepo.getTodayAttendance(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.event_busy,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text('Bugün için seans bulunmuyor'),
              ],
            ),
          );
        }

        final sessions = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sessions.length,
          itemBuilder: (context, index) {
            final session = sessions[index];
            return _AttendanceCard(
              session: session,
              onMarkPresent: () async {
                await attendanceRepo.markAsPresent(session.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Yoklama alındı'),
                      backgroundColor: AppTheme.secondaryColor,
                    ),
                  );
                }
              },
              onMarkAbsent: () async {
                await attendanceRepo.markAsAbsent(session.id, null);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Devamsızlık işaretlendi'),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}

class _ScheduledAttendanceTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final attendanceRepo = Provider.of<AttendanceRepository>(context);

    return StreamBuilder<List<AttendanceModel>>(
      stream: attendanceRepo.getScheduledSessions(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.event_available,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text('Planlanmış seans bulunmuyor'),
              ],
            ),
          );
        }

        final sessions = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sessions.length,
          itemBuilder: (context, index) {
            final session = sessions[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                  child: const Icon(
                    Icons.schedule,
                    color: AppTheme.primaryColor,
                  ),
                ),
                title: Text(
                  'Müşteri ID: ${session.customerId.substring(0, 8)}...',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${session.scheduledDate.day}/${session.scheduledDate.month}/${session.scheduledDate.year} - ${session.scheduledDate.hour}:${session.scheduledDate.minute.toString().padLeft(2, '0')}',
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Planlandı',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  final AttendanceModel session;
  final VoidCallback onMarkPresent;
  final VoidCallback onMarkAbsent;

  const _AttendanceCard({
    required this.session,
    required this.onMarkPresent,
    required this.onMarkAbsent,
  });

  @override
  Widget build(BuildContext context) {
    final isMarked = session.status != AttendanceStatus.scheduled;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Müşteri ID: ${session.customerId.substring(0, 8)}...',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${session.scheduledDate.hour}:${session.scheduledDate.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isMarked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(session.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      session.status.displayName,
                      style: TextStyle(
                        color: _getStatusColor(session.status),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            if (!isMarked) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onMarkAbsent,
                      icon: const Icon(Icons.close),
                      label: const Text('Gelmedi'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.errorColor,
                        side: const BorderSide(color: AppTheme.errorColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onMarkPresent,
                      icon: const Icon(Icons.check),
                      label: const Text('Geldi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return AppTheme.secondaryColor;
      case AttendanceStatus.absent:
        return AppTheme.errorColor;
      case AttendanceStatus.scheduled:
        return Colors.blue;
      case AttendanceStatus.cancelled:
        return Colors.grey;
      case AttendanceStatus.rescheduled:
        return Colors.orange;
    }
  }
}
