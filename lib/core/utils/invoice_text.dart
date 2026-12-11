import '../../models/sale.dart';
import 'formatters.dart';

/// Builds the plain-text version of an invoice, so it can be copied
/// and pasted into a message.
class InvoiceText {
  InvoiceText._();

  static String build(Sale sale, String shopName) {
    final StringBuffer text = StringBuffer()
      ..writeln(shopName)
      ..writeln('Invoice: ${sale.invoiceNo}')
      ..writeln('Date: ${Formatters.dateTime(sale.createdAt)}')
      ..writeln('Customer: ${sale.customerName}')
      ..writeln('--------------------------');
    for (final SaleItem item in sale.items) {
      text.writeln(
        '${item.productName}  ${item.quantity} x '
        '${Formatters.currency(item.unitPrice)} = '
        '${Formatters.currency(item.lineTotal)}',
      );
    }
    text
      ..writeln('--------------------------')
      ..writeln('Total: ${Formatters.currency(sale.total)}')
      ..write('Payment: ${sale.isPaid ? 'Paid' : 'Pending'}');
    return text.toString();
  }
}
