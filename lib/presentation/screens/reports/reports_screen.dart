import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/models/payment_model.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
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
        title: const Text('Raporlar'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Ödemeler'),
            Tab(text: 'Kar-Zarar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _PaymentReportsTab(),
          _ProfitLossTab(),
        ],
      ),
    );
  }
}

class _PaymentReportsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final paymentRepo = Provider.of<PaymentRepository>(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Pending Payments
        Text(
          'Bekleyen Ödemeler',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<PaymentModel>>(
          stream: paymentRepo.getPendingPayments(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: Text('Bekleyen ödeme yok')),
                ),
              );
            }

            final payments = snapshot.data!;
            final totalPending = payments.fold<double>(
              0,
              (sum, payment) => sum + payment.amount,
            );

            return Column(
              children: [
                Card(
                  color: Colors.orange.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Toplam Bekleyen',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${totalPending.toStringAsFixed(0)} ₺',
                              style: Theme.of(context)
                                  .textTheme
                                  .displayMedium
                                  ?.copyWith(
                                    color: Colors.orange,
                                  ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${payments.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...payments.take(10).map((payment) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.orange.shade100,
                        child: const Icon(Icons.pending, color: Colors.orange),
                      ),
                      title: Text(
                        '${payment.amount.toStringAsFixed(0)} ₺',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Vade: ${payment.dueDate.day}/${payment.dueDate.month}/${payment.dueDate.year}',
                      ),
                      trailing: payment.isOverdue
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.errorColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Gecikmiş',
                                style: TextStyle(
                                  color: AppTheme.errorColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ],
            );
          },
        ),
        const SizedBox(height: 24),

        // This Month Payments
        Text(
          'Bu Ay Alınan Ödemeler',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 12),
        FutureBuilder<double>(
          future: _getMonthlyRevenue(paymentRepo),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            return Card(
              color: AppTheme.secondaryColor.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Toplam Gelir',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${snapshot.data!.toStringAsFixed(0)} ₺',
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                color: AppTheme.secondaryColor,
                              ),
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.trending_up,
                      size: 48,
                      color: AppTheme.secondaryColor,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Future<double> _getMonthlyRevenue(PaymentRepository paymentRepo) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    return await paymentRepo.getTotalRevenue(startOfMonth, endOfMonth);
  }
}

class _ProfitLossTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final paymentRepo = Provider.of<PaymentRepository>(context);
    final customerRepo = Provider.of<CustomerRepository>(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Monthly Revenue Chart
        Text(
          'Aylık Gelir Grafiği',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 200,
              child: FutureBuilder<List<double>>(
                future: _getLast6MonthsRevenue(paymentRepo),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              const months = [
                                'Oca',
                                'Şub',
                                'Mar',
                                'Nis',
                                'May',
                                'Haz'
                              ];
                              if (value.toInt() >= 0 &&
                                  value.toInt() < months.length) {
                                return Text(months[value.toInt()]);
                              }
                              return const Text('');
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: snapshot.data!
                              .asMap()
                              .entries
                              .map((e) =>
                                  FlSpot(e.key.toDouble(), e.value / 1000))
                              .toList(),
                          isCurved: true,
                          color: AppTheme.primaryColor,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppTheme.primaryColor.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Summary Stats
        Text(
          'Genel Özet',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 12),
        FutureBuilder<Map<String, dynamic>>(
          future: _getSummaryStats(paymentRepo, customerRepo),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final stats = snapshot.data!;

            return Column(
              children: [
                _StatCard(
                  title: 'Toplam Müşteri',
                  value: '${stats['totalCustomers']}',
                  icon: Icons.people,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(height: 12),
                _StatCard(
                  title: 'Aktif Müşteri',
                  value: '${stats['activeCustomers']}',
                  icon: Icons.person,
                  color: AppTheme.secondaryColor,
                ),
                const SizedBox(height: 12),
                _StatCard(
                  title: 'Bu Ay Gelir',
                  value: '${stats['monthlyRevenue'].toStringAsFixed(0)} ₺',
                  icon: Icons.attach_money,
                  color: AppTheme.accentColor,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<List<double>> _getLast6MonthsRevenue(
      PaymentRepository paymentRepo) async {
    final now = DateTime.now();
    final List<double> revenues = [];

    for (int i = 5; i >= 0; i--) {
      final month = now.month - i;
      final year = now.year + (month <= 0 ? -1 : 0);
      final adjustedMonth = month <= 0 ? month + 12 : month;

      final startOfMonth = DateTime(year, adjustedMonth, 1);
      final endOfMonth = DateTime(year, adjustedMonth + 1, 0, 23, 59, 59);

      final revenue = await paymentRepo.getTotalRevenue(startOfMonth, endOfMonth);
      revenues.add(revenue);
    }

    return revenues;
  }

  Future<Map<String, dynamic>> _getSummaryStats(
    PaymentRepository paymentRepo,
    CustomerRepository customerRepo,
  ) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    final totalCustomers = await customerRepo.getCustomerCount();
    final activeCustomers = await customerRepo.getActiveCustomerCount();
    final monthlyRevenue =
        await paymentRepo.getTotalRevenue(startOfMonth, endOfMonth);

    return {
      'totalCustomers': totalCustomers,
      'activeCustomers': activeCustomers,
      'monthlyRevenue': monthlyRevenue,
    };
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
