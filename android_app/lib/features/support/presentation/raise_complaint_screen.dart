import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_controller.dart';
import '../domain/support_models.dart';
import 'support_controller.dart';

class RaiseComplaintScreen extends ConsumerStatefulWidget {
  const RaiseComplaintScreen({super.key});

  @override
  ConsumerState<RaiseComplaintScreen> createState() =>
      _RaiseComplaintScreenState();
}

class _RaiseComplaintScreenState extends ConsumerState<RaiseComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _groupIdController = TextEditingController();
  TicketCategory _category = TicketCategory.technicalBug;

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    _groupIdController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final uid = ref.read(authControllerProvider).user?.uid ?? 'local_dev_user';
    final ticket = ref
        .read(supportControllerProvider.notifier)
        .createTicket(
          createdByUid: uid,
          category: _category,
          subject: _subjectController.text,
          description: _descriptionController.text,
          relatedGroupId: _groupIdController.text,
        );
    context.pushReplacement('/support/${ticket.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Raise Complaint')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<TicketCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: TicketCategory.values
                      .map(
                        (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _subjectController,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? 'Subject is required.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    helperText: 'Do not include passwords, OTPs, UPI PINs, or private item lists unless requested.',
                  ),
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? 'Description is required.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _groupIdController,
                  decoration: const InputDecoration(
                    labelText: 'Related Group ID (Optional)',
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submit,
                  child: const Text('Submit Ticket'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
