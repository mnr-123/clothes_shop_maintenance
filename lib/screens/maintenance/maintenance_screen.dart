import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/utils/validators.dart';
import '../../models/maintenance_record.dart';
import '../../providers/maintenance_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_dropdown.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/responsive_body.dart';

enum _Filter { all, pending, done }

/// Maintenance records: repairs, cleaning and restocking tasks.
class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  _Filter _filter = _Filter.all;

  Future<void> _openForm() async {
    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => const _MaintenanceForm(),
    );
    if (saved == true && mounted) {
      showAppMessage(context, 'Maintenance record added.');
    }
  }

  Future<void> _delete(MaintenanceRecord record) async {
    final bool confirmed = await confirmAction(
      context,
      title: 'Delete record?',
      message: '"${record.title}" will be removed.',
      confirmLabel: 'Delete',
      isDanger: true,
    );
    if (!confirmed || !mounted) return;
    final String? error = await context.read<MaintenanceProvider>().delete(record);
    if (!mounted) return;
    showAppMessage(context, error ?? 'Record deleted.');
  }

  Widget _chip(String label, _Filter value) {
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
    final MaintenanceProvider provider = context.watch<MaintenanceProvider>();
    final List<MaintenanceRecord> records = provider.records.where((r) {
      switch (_filter) {
        case _Filter.all:
          return true;
        case _Filter.pending:
          return !r.isDone;
        case _Filter.done:
          return r.isDone;
      }
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance', style: AppTextStyles.title),
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add record'),
      ),
      body: ResponsiveBody(
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.pagePadding,
                      ),
                      children: [
                        _chip('All', _Filter.all),
                        _chip('Pending (${provider.pendingCount})', _Filter.pending),
                        _chip('Done', _Filter.done),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: records.isEmpty
                        ? const EmptyState(
                            icon: Icons.build_outlined,
                            title: 'No maintenance records',
                            message:
                                'Tap "Add record" to track a repair, cleaning job or restocking need.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppConstants.pagePadding,
                              0,
                              AppConstants.pagePadding,
                              96,
                            ),
                            itemCount: records.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) => _RecordTile(
                              record: records[index],
                              onDelete: () => _delete(records[index]),
                            ),
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record, required this.onDelete});

  final MaintenanceRecord record;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final Color color = record.isDone ? AppColors.success : AppColors.warning;
    final List<String> details = [
      record.type.label,
      Formatters.shortDate(record.date),
      if (record.cost > 0) Formatters.currency(record.cost),
    ];

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.accessories.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(record.type.icon, color: AppColors.accessories),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: 2),
                Text(details.join(', '), style: AppTextStyles.caption),
                if (record.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    record.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body,
                  ),
                ],
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    record.isDone ? 'Done' : 'Pending',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Options',
            onSelected: (value) async {
              if (value == 'toggle') {
                final String? error = await context
                    .read<MaintenanceProvider>()
                    .setDone(record, !record.isDone);
                if (error != null && context.mounted) {
                  showAppMessage(context, error);
                }
              } else {
                onDelete();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'toggle',
                child: Text(record.isDone ? 'Mark as pending' : 'Mark as done'),
              ),
              const PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

/// The bottom sheet form to add a maintenance record.
class _MaintenanceForm extends StatefulWidget {
  const _MaintenanceForm();

  @override
  State<_MaintenanceForm> createState() => _MaintenanceFormState();
}

class _MaintenanceFormState extends State<_MaintenanceForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _costController = TextEditingController();
  MaintenanceType _type = MaintenanceType.repair;
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });

    final MaintenanceRecord record = MaintenanceRecord(
      title: _titleController.text.trim(),
      type: _type,
      description: _descriptionController.text.trim(),
      cost: double.tryParse(_costController.text.trim()) ?? 0,
      isDone: false,
      date: _date,
    );
    final String? error = await context.read<MaintenanceProvider>().add(record);

    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('New maintenance record', style: AppTextStyles.title),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Title',
                hint: 'For example: Repair sewing machine',
                prefixIcon: Icons.title,
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    Validators.requiredField(value, 'a title'),
              ),
              const SizedBox(height: 16),
              CustomDropdown<MaintenanceType>(
                label: 'Type',
                hint: 'Choose a type',
                prefixIcon: Icons.build_outlined,
                value: _type,
                items: [
                  for (final MaintenanceType type in MaintenanceType.values)
                    DropdownMenuItem<MaintenanceType>(
                      value: type,
                      child: Text(type.label),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _type = value);
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Description (optional)',
                hint: 'What needs to be done?',
                prefixIcon: Icons.notes,
                controller: _descriptionController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Cost (optional, ${AppConstants.currencySymbol})',
                hint: 'For example: 500',
                prefixIcon: Icons.payments_outlined,
                controller: _costController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: Validators.optionalAmount,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDate,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                ),
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('Date: ${Formatters.shortDate(_date)}'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                ErrorBanner(message: _error!),
              ],
              const SizedBox(height: 20),
              CustomButton(
                label: _saving ? 'Saving...' : 'Save record',
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
