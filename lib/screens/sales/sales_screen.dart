import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_input_decoration.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/sale.dart';
import '../../providers/sales_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';
import 'new_sale_screen.dart';
import 'sale_details_screen.dart';

enum _InvoiceFilter { all, paid, pending }

/// Sales overview: today's numbers and the list of invoices (from SQLite).
/// Invoices can be searched and filtered by payment status.
class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _InvoiceFilter _filter = _InvoiceFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Sale> _visibleSales(List<Sale> all) {
    final String q = _query.trim().toLowerCase();
    return all.where((sale) {
      final bool statusMatches = _filter == _InvoiceFilter.all ||
          (_filter == _InvoiceFilter.paid && sale.isPaid) ||
          (_filter == _InvoiceFilter.pending && !sale.isPaid);
      final bool textMatches = q.isEmpty ||
          sale.invoiceNo.toLowerCase().contains(q) ||
          sale.customerName.toLowerCase().contains(q);
      return statusMatches && textMatches;
    }).toList();
  }

  Widget _chip(String label, _InvoiceFilter value) {
    final bool selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _filter = value),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.textPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SalesProvider provider = context.watch<SalesProvider>();
    final List<Sale> visible = _visibleSales(provider.sales);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales', style: AppTextStyles.title),
        centerTitle: false,
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      body: ResponsiveBody(
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () => provider.load(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.pagePadding,
                    4,
                    AppConstants.pagePadding,
                    24,
                  ),
                  children: [
                    AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: _Figure(
                              label: "Today's sales",
                              value: Formatters.currency(provider.todaySales),
                            ),
                          ),
                          Container(width: 1, height: 40, color: AppColors.border),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _Figure(
                              label: 'Orders today',
                              value: '${provider.ordersToday}',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      label: 'Create new bill',
                      icon: Icons.add,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const NewSaleScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const SectionHeader(title: 'Invoices'),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: AppInputDecoration.build(
                        hint: 'Search invoice number or customer',
                        prefixIcon: Icons.search,
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 42,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _chip('All', _InvoiceFilter.all),
                          _chip('Paid', _InvoiceFilter.paid),
                          _chip('Pending', _InvoiceFilter.pending),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (visible.isEmpty)
                      SizedBox(
                        height: 240,
                        child: EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: provider.sales.isEmpty
                              ? 'No invoices yet'
                              : 'No invoices found',
                          message: provider.sales.isEmpty
                              ? 'Tap "Create new bill" to make your first sale.'
                              : 'Try another search or filter.',
                        ),
                      ),
                    for (final Sale sale in visible)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _InvoiceTile(sale: sale),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.headline),
      ],
    );
  }
}

class _InvoiceTile extends StatelessWidget {
  const _InvoiceTile({required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final Color statusColor =
        sale.isPaid ? AppColors.success : AppColors.warning;

    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => SaleDetailsScreen(saleId: sale.id),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sale.invoiceNo, style: AppTextStyles.bodyStrong),
                const SizedBox(height: 2),
                Text(
                  '${sale.customerName}, ${sale.itemCount} items',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 2),
                Text(
                  Formatters.dateTime(sale.createdAt),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.currency(sale.total),
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  sale.isPaid ? 'Paid' : 'Pending',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
