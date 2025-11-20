import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tender_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/dashboard_widgets.dart';
import '../../utils/formatters.dart';

class TenderListScreen extends StatefulWidget {
  final String title;
  final bool showUserTendersOnly;

  const TenderListScreen({
    super.key,
    this.title = 'Tenders',
    this.showUserTendersOnly = false,
  });

  @override
  State<TenderListScreen> createState() => _TenderListScreenState();
}

class _TenderListScreenState extends State<TenderListScreen> {
  @override
  void initState() {
    super.initState();
    _loadTenders();
  }

  void _loadTenders() {
    final tenderProvider = Provider.of<TenderProvider>(context, listen: false);
    if (widget.showUserTendersOnly) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user != null) {
        tenderProvider.streamUserTenders(authProvider.user!.id);
      }
    } else {
      tenderProvider.streamTenders();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: widget.title),
      body: Consumer<TenderProvider>(
        builder: (context, tenderProvider, child) {
          if (tenderProvider.isLoading) {
            return const LoadingWidget(message: 'Loading tenders...');
          }

          final tenders = widget.showUserTendersOnly
              ? tenderProvider.userTenders
              : tenderProvider.tenders;

          if (tenders.isEmpty) {
            return EmptyState(
              title: 'No Tenders Available',
              message: widget.showUserTendersOnly
                  ? 'You haven\'t created any tenders yet'
                  : 'No tenders are currently available',
              icon: Icons.agriculture,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _loadTenders();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tenders.length,
              itemBuilder: (context, index) {
                final tender = tenders[index];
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
                              child: Text(
                                tender.cropType,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: tender.isActive
                                    ? Colors.green.withValues(alpha: 0.2)
                                    : Colors.grey.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                tender.isActive ? 'ACTIVE' : 'INACTIVE',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: tender.isActive ? Colors.green : Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'By: ${tender.farmerName}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.scale,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${tender.remainingQuantity}/${tender.quantity} kg available',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(width: 16),
                            Icon(
                              Icons.currency_exchange,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '৳${AppFormatters.formatCurrency(tender.pricePerKg)}/kg',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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
                            Text(
                              '${tender.district}, ${tender.division}',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const Spacer(),
                            Text(
                              'Harvest: ${AppFormatters.formatDate(tender.harvestDate)}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        if (tender.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            tender.description,
                            style: TextStyle(color: Colors.grey[700]),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Value: ৳${AppFormatters.formatCurrency(tender.totalValue)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.green,
                              ),
                            ),
                            if (!widget.showUserTendersOnly && tender.isAvailable)
                              ElevatedButton(
                                onPressed: () {
                                  // TODO: Navigate to place order
                                },
                                child: const Text('Place Order'),
                              )
                            else if (widget.showUserTendersOnly)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      // TODO: Edit tender
                                    },
                                    child: const Text('Edit'),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () {
                                      // TODO: View orders
                                    },
                                    child: const Text('Orders'),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        if (tender.isExpired) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.warning,
                                  size: 16,
                                  color: Colors.red.shade600,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'This tender has expired',
                                  style: TextStyle(
                                    color: Colors.red.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}