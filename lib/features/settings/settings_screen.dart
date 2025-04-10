import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/pdf_exporter.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/error_snackbar.dart';
import '../../shared/widgets/primary_button.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Settings',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile section
            _SectionHeader(title: 'Profile Settings'),
            profileAsync.when(
              loading: () => const Center(
                  child: Padding(
                padding: EdgeInsets.all(AppSizes.lg),
                child: CircularProgressIndicator(color: AppColors.primary),
              )),
              error: (_ , _) => const SizedBox.shrink(),
              data: (profile) => _ProfileForm(
                initialName: profile?.fullName ?? '',
                initialCurrency: profile?.currency ?? '\$',
              ),
            ),
            const SizedBox(height: AppSizes.lg),

            // Data section
            _SectionHeader(title: 'Data'),
            _SettingsCard(
              children: [
                _SettingsTile(
                  icon: Icons.folder_outlined,
                  label: 'Manage Categories',
                  onTap: () => context.push('/settings/categories'),
                ),
                const Divider(height: 1, indent: 52),
                _SettingsTile(
                  icon: Icons.picture_as_pdf_outlined,
                  label: 'Export All Transactions (PDF)',
                  onTap: () async {
                    final txns = await ref
                        .read(transactionRepositoryProvider)
                        .fetchAll();
                    if (txns.isEmpty) {
                      if (context.mounted) {
                        showErrorSnackbar(
                            context, 'No transactions to export');
                      }
                      return;
                    }
                    try {
                      await PdfExporter.export(txns,
                          title: 'All Transactions');
                    } catch (e) {
                      if (context.mounted) {
                        showErrorSnackbar(
                            context, 'Export failed. Try again.');
                      }
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSizes.lg),

            // Account section
            _SectionHeader(title: 'Account'),
            _SettingsCard(
              children: [
                _SettingsTile(
                  icon: Icons.logout_rounded,
                  label: 'Sign Out',
                  color: AppColors.debit,
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusLg)),
                        title: const Text('Sign Out'),
                        content: const Text(
                            'Are you sure you want to sign out?'),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, true),
                            child: const Text('Sign Out',
                                style:
                                    TextStyle(color: AppColors.debit)),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await ref
                          .read(authRepositoryProvider)
                          .signOut();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSizes.xxl),

            // Version
            Center(
              child: Text(
                'SpendBook v1.0.0',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: AppSizes.md),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.sm),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        boxShadow: const [
          BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 2))
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.onTap,
    this.color = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radius),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: color)),
            ),
            const Icon(Icons.chevron_right,
                size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

const _kCurrencies = [
  ('USD', '\$'),
  ('EUR', '€'),
  ('GBP', '£'),
  ('INR', '₹'),
  ('JPY', '¥'),
  ('KRW', '₩'),
  ('BRL', 'R\$'),
  ('PKR', '₨'),
  ('NGN', '₦'),
  ('TRY', '₺'),
];

class _ProfileForm extends ConsumerStatefulWidget {
  final String initialName;
  final String initialCurrency;

  const _ProfileForm({
    required this.initialName,
    required this.initialCurrency,
  });

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final TextEditingController _nameCtrl;
  final _formKey = GlobalKey<FormState>();
  late String _selectedCurrency;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _selectedCurrency = _kCurrencies.any((c) => c.$2 == widget.initialCurrency)
        ? widget.initialCurrency
        : '\$';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final notifier = ref.read(profileProvider.notifier);
      await notifier.updateName(_nameCtrl.text.trim());
      await notifier.updateCurrency(_selectedCurrency);
      if (mounted) showSuccessSnackbar(context, 'Profile updated');
    } catch (_) {
      if (mounted) showErrorSnackbar(context, 'Failed to update profile');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  label: 'Full Name',
                  controller: _nameCtrl,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      Validators.required(v, field: 'Name'),
                ),
                const SizedBox(height: AppSizes.md),
                DropdownButtonFormField<String>(
                  value: _selectedCurrency,
                  decoration: InputDecoration(
                    labelText: 'Currency',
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
                      borderSide:
                          const BorderSide(color: AppColors.primary),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.md, vertical: 14),
                  ),
                  items: _kCurrencies
                      .map((c) => DropdownMenuItem(
                            value: c.$2,
                            child: Text('${c.$1}  ${c.$2}'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedCurrency = v);
                  },
                ),
                const SizedBox(height: AppSizes.md),
                PrimaryButton(
                  label: 'Save',
                  loading: _loading,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
