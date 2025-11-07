import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/models/customer_model.dart';
import '../../../data/models/payment_model.dart';

class CustomerDetailScreen extends StatelessWidget {
  final String customerId;

  const CustomerDetailScreen({
    super.key,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    final customerRepo = Provider.of<CustomerRepository>(context);
    final paymentRepo = Provider.of<PaymentRepository>(context);

    return FutureBuilder<CustomerModel?>(
      future: customerRepo.getCustomerById(customerId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: Text('Müşteri bulunamadı')),
          );
        }

        final customer = snapshot.data!;

        return Scaffold(
          appBar: AppBar(
            title: Text(customer.fullName),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  // TODO: Navigate to edit screen
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Customer Info Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: customer.gender == Gender.female
                                ? Colors.pink.shade100
                                : Colors.blue.shade100,
                            child: Icon(
                              customer.gender == Gender.female
                                  ? Icons.person
                                  : Icons.person_outline,
                              color: customer.gender == Gender.female
                                  ? Colors.pink
                                  : Colors.blue,
                              size: 48,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  customer.fullName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(customer.status)
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    customer.status.displayName,
                                    style: TextStyle(
                                      color: _getStatusColor(customer.status),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      _InfoRow(
                        icon: Icons.phone,
                        label: 'Telefon',
                        value: customer.phoneNumber,
                      ),
                      if (customer.email != null)
                        _InfoRow(
                          icon: Icons.email,
                          label: 'E-posta',
                          value: customer.email!,
                        ),
                      _InfoRow(
                        icon: Icons.badge,
                        label: 'TC Kimlik No',
                        value: customer.tcNumber,
                      ),
                      _InfoRow(
                        icon: Icons.wc,
                        label: 'Cinsiyet',
                        value: customer.gender.displayName,
                      ),
                      if (customer.birthDate != null)
                        _InfoRow(
                          icon: Icons.cake,
                          label: 'Doğum Tarihi',
                          value:
                              '${customer.birthDate!.day}/${customer.birthDate!.month}/${customer.birthDate!.year}',
                        ),
                      if (customer.address != null)
                        _InfoRow(
                          icon: Icons.location_on,
                          label: 'Adres',
                          value: customer.address!,
                        ),
                      _InfoRow(
                        icon: Icons.calendar_today,
                        label: 'Kayıt Tarihi',
                        value:
                            '${customer.registrationDate.day}/${customer.registrationDate.month}/${customer.registrationDate.year}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Payment Summary
              FutureBuilder<double>(
                future: paymentRepo.getPendingAmountByCustomer(customerId),
                builder: (context, snapshot) {
                  final pendingAmount = snapshot.data ?? 0;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ödeme Durumu',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Bekleyen Ödeme'),
                              Text(
                                '${pendingAmount.toStringAsFixed(0)} ₺',
                                style: TextStyle(
                                  color: pendingAmount > 0
                                      ? AppTheme.errorColor
                                      : AppTheme.secondaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Recent Payments
              Text(
                'Son Ödemeler',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 12),
              StreamBuilder<List<PaymentModel>>(
                stream: paymentRepo.getPaymentsByCustomer(customerId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: Text('Ödeme kaydı yok')),
                      ),
                    );
                  }

                  final payments = snapshot.data!.take(5).toList();

                  return Column(
                    children: payments.map((payment) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(
                            payment.isPaid
                                ? Icons.check_circle
                                : Icons.pending,
                            color: payment.isPaid
                                ? AppTheme.secondaryColor
                                : Colors.orange,
                          ),
                          title: Text(
                            '${payment.amount.toStringAsFixed(0)} ₺',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            payment.isPaid
                                ? 'Ödendi - ${payment.paidDate!.day}/${payment.paidDate!.month}/${payment.paidDate!.year}'
                                : 'Vade - ${payment.dueDate.day}/${payment.dueDate.month}/${payment.dueDate.year}',
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getPaymentStatusColor(payment.status)
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              payment.status.displayName,
                              style: TextStyle(
                                color: _getPaymentStatusColor(payment.status),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(CustomerStatus status) {
    switch (status) {
      case CustomerStatus.active:
        return AppTheme.secondaryColor;
      case CustomerStatus.inactive:
        return Colors.grey;
      case CustomerStatus.suspended:
        return AppTheme.errorColor;
    }
  }

  Color _getPaymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return AppTheme.secondaryColor;
      case PaymentStatus.pending:
        return Colors.orange;
      case PaymentStatus.cancelled:
        return Colors.grey;
      case PaymentStatus.refunded:
        return AppTheme.errorColor;
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
