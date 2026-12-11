import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/invoice_text.dart';
import '../../core/utils/ui_helpers.dart';
import '../../models/sale.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/info_row.dart';
import '../../widgets/responsive_body.dart';

/// Shows one invoice with its items.
class SaleDetailsScreen extends StatefulWidget {
  const SaleDetailsScreen({super.key, required this.saleId, this.isNew = false});

  final int saleId;

  /// True when the screen is shown right after a sale was completed.
  final bool isNew;

  @override
  State<SaleDetailsScreen> createState() => _SaleDetailsScreenState();
}

class _SaleDetailsScreenState extends State<SaleDetailsScreen> {
  late Future<Sale?> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<SalesProvider>().getSale(widget.saleId);
  }

  Future<void> _markPaid() async {
    final String? error =
        await context.read<SalesProvider>().markPaid(widget.saleId);
    if (!mounted) return;
    if (error != null) {
      showAppMessage(context, error);
      return;
    }
    setState(() {
      _future = context.read<SalesProvider>().getSale(widget.saleId);
    });
    showAppMessage(context, 'Invoice marked as paid.');
  }

  Future<void> _copyInvoice(Sale sale) async {
    final String shopName = context.read<SettingsProvider>().shopName;
    await Clipboard.setData(
      ClipboardData(text: InvoiceText.build(sale, shopName)),
    );
    if (!mounted) return;
    showAppMessage(context, 'Invoice copied. You can paste it in a message.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isNew ? 'Sale completed' : 'Invoice',
          style: AppTextStyles.title,
        ),
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: FutureBuilder<Sale?>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final Sale? sale = snapshot.data;
            if (sale == null) {
              return const Center(child: Text('Invoice not found.'));
            }
            final Color statusColor =
                sale.isPaid ? AppColors.success : AppColors.warning;

            return ResponsiveBody(
              maxWidth: 640,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.pagePadding,
                  4,
                  AppConstants.pagePadding,
                  24,
                ),
                children: [
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        InfoRow(label: 'Invoice', value: sale.invoiceNo),
                        const Divider(height: 1, color: AppColors.border),
                        InfoRow(label: 'Customer', value: sale.customerName),
                        const Divider(height: 1, color: AppColors.border),
                        InfoRow(
                          label: 'Date',
                          value: Formatters.dateTime(sale.createdAt),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              const Text('Payment', style: AppTextStyles.body),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  sale.isPaid ? 'Paid' : 'Pending',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Items', style: AppTextStyles.title),
                        const SizedBox(height: 8),
                        for (final SaleItem item in sale.items)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.productName}\n'
                                    '${item.quantity} x ${Formatters.currency(item.unitPrice)}',
                                    style: AppTextStyles.body,
                                  ),
                                ),
                                Text(
                                  Formatters.currency(item.lineTotal),
                                  style: AppTextStyles.bodyStrong,
                                ),
                              ],
                            ),
                          ),
                        const Divider(color: AppColors.border),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Total', style: AppTextStyles.title),
                            ),
                            Text(
                              Formatters.currency(sale.total),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    label: 'Copy invoice',
                    icon: Icons.copy_outlined,
                    isOutlined: true,
                    onPressed: () => _copyInvoice(sale),
                  ),
                  if (!sale.isPaid) ...[
                    const SizedBox(height: 12),
                    CustomButton(
                      label: 'Mark as paid',
                      icon: Icons.check_circle_outline,
                      onPressed: _markPaid,
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
