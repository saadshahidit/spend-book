import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/extensions/date_extensions.dart';
import '../../core/utils/validators.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../providers/category_provider.dart';
import '../../providers/stats_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/error_snackbar.dart';
import '../../shared/widgets/primary_button.dart';

class AddEditTransactionScreen extends ConsumerStatefulWidget {
  final Transaction? transaction;

  const AddEditTransactionScreen({super.key, this.transaction});

  @override
  ConsumerState<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState
    extends ConsumerState<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late final TextEditingController _dateCtrl;
  late final TextEditingController _timeCtrl;

  String _type = 'debit';
  Category? _selectedCategory;
  DateTime _date = DateTime.now();
  TimeOfDay? _time;
  bool _loading = false;

  bool get _isEdit => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final t = widget.transaction!;
      _amountCtrl.text = t.amount.toStringAsFixed(2);
      _noteCtrl.text = t.note ?? '';
      _type = t.type;
      _date = t.date;
      _time = t.time;
    }
    _dateCtrl = TextEditingController()..text = _date.toDisplayString();
    _timeCtrl = TextEditingController()
      ..text = _time != null ? _formatTime(_time!) : '';
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      String? timeStr;
      if (_time != null) {
        final h = _time!.hour.toString().padLeft(2, '0');
        final m = _time!.minute.toString().padLeft(2, '0');
        timeStr = '$h:$m:00';
      }

      final data = {
        'type': _type,
        'amount': double.parse(_amountCtrl.text.trim()),
        'category_id': _selectedCategory?.id,
        'note': _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        'date': _date.toApiDate(),
        'time': timeStr,
      };

      final repo = ref.read(transactionRepositoryProvider);
      if (_isEdit) {
        await repo.update(widget.transaction!.id, data);
      } else {
        await repo.create(data);
      }

      ref.invalidate(transactionsProvider);
      ref.invalidate(currentMonthSummaryProvider);
      ref.invalidate(recentTransactionsProvider);
      ref.invalidate(monthlyTransactionsProvider);

      if (mounted) {
        showSuccessSnackbar(
            context, _isEdit ? 'Transaction updated' : 'Transaction added');
        context.pop();
      }
    } catch (e) {
      if (mounted) showErrorSnackbar(context, 'Failed to save. Try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateCtrl.text = picked.toDisplayString();
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _time = picked;
        _timeCtrl.text = _formatTime(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);

    // Pre-select category from existing transaction
    if (_isEdit && _selectedCategory == null) {
      categoriesAsync.whenData((cats) {
        final match = cats.where((c) =>
            c.id == widget.transaction!.categoryId).firstOrNull;
        if (match != null) setState(() => _selectedCategory = match);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _isEdit ? 'Edit Transaction' : 'New Transaction',
          style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type toggle
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    _TypeTab(
                        label: 'Debit',
                        selected: _type == 'debit',
                        color: AppColors.debit,
                        onTap: () => setState(() => _type = 'debit')),
                    _TypeTab(
                        label: 'Credit',
                        selected: _type == 'credit',
                        color: AppColors.credit,
                        onTap: () => setState(() => _type = 'credit')),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),

              // Amount
              AppTextField(
                label: 'Amount',
                hint: '0.00',
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                validator: Validators.amount,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(currencySymbol,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                ),
              ),
              const SizedBox(height: AppSizes.md),

              // Category dropdown
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Category',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: AppSizes.xs),
                  categoriesAsync.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_ , _) => const Text('Failed to load categories'),
                    data: (cats) => DropdownButtonFormField<Category>(
                      initialValue: _selectedCategory,
                      hint: const Text('Select category',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14)),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.md, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radius),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radius),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radius),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                      ),
                      items: cats
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c.name,
                                    style: const TextStyle(fontSize: 14)),
                              ))
                          .toList(),
                      onChanged: (c) =>
                          setState(() => _selectedCategory = c),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),

              // Date & Time row
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Date',
                      controller: _dateCtrl,
                      readOnly: true,
                      onTap: _pickDate,
                      suffixIcon: const Icon(Icons.calendar_today_outlined,
                          size: 18, color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: AppTextField(
                      label: 'Time (optional)',
                      controller: _timeCtrl,
                      readOnly: true,
                      onTap: _pickTime,
                      suffixIcon: const Icon(Icons.access_time_rounded,
                          size: 18, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),

              // Note
              AppTextField(
                label: 'Note (optional)',
                hint: 'Add a note...',
                controller: _noteCtrl,
                maxLines: 2,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSizes.xl),

              PrimaryButton(
                label: _isEdit ? 'Save Changes' : 'Add Transaction',
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSizes.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeTab({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.all(3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
