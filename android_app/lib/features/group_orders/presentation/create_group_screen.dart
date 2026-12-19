import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/group_order_repository.dart';
import '../domain/group_order_models.dart';
import 'group_orders_controller.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetController = TextEditingController(text: '199');
  final _areaController = TextEditingController();

  RetailerPlatform _platform = RetailerPlatform.blinkit;
  SplitMethod _splitMethod = SplitMethod.proportional;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    try {
      final user = ref.read(authControllerProvider).user;
      final targetRupees = int.parse(_targetController.text.trim());
      final created = await ref
          .read(groupOrdersProvider.notifier)
          .createGroup(
            creatorUid: user?.uid ?? 'local_dev_user',
            creatorName: user?.displayName ?? 'You',
            title: _titleController.text,
            platform: _platform,
            targetAmountPaise: targetRupees * 100,
            splitMethod: _splitMethod,
            areaLabel: _areaController.text,
          );
      if (mounted) {
        context.pushReplacement('/groups/${created.id}');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Create a Group')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Retailer', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: RetailerPlatform.values.map((platform) {
                    return ChoiceChip(
                      label: Text(platform.displayName),
                      selected: _platform == platform,
                      onSelected: (_) => setState(() => _platform = platform),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Group Title',
                    hintText: 'e.g. Block A Late Night Essentials',
                  ),
                  validator: GroupValidators.validateTitle,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _targetController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Planning Target (INR)',
                    prefixText: '₹ ',
                  ),
                  validator: GroupValidators.validateTargetRupees,
                ),
                const SizedBox(height: 8),
                Card(
                  color: colors.surfaceContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Verify current minimum order value, fees, item availability and final amount in the retailer app.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _areaController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Hostel / Delivery Area Label (Optional)',
                    hintText: 'e.g. Hostel Block A Gate',
                  ),
                ),
                const SizedBox(height: 20),
                Text('Default Charge Split', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                SegmentedButton<SplitMethod>(
                  segments: SplitMethod.values
                      .map(
                        (method) => ButtonSegment(
                          value: method,
                          label: Text(method.label),
                        ),
                      )
                      .toList(),
                  selected: {_splitMethod},
                  onSelectionChanged: (selection) {
                    setState(() => _splitMethod = selection.first);
                  },
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create a Group'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
