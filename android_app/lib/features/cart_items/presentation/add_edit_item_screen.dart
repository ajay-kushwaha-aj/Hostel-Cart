import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/cart_repository.dart';
import '../domain/cart_item_models.dart';
import 'cart_controller.dart';

class AddEditItemScreen extends ConsumerStatefulWidget {
  const AddEditItemScreen({
    required this.groupId,
    this.existingItem,
    super.key,
  });

  final String groupId;
  final CartItem? existingItem;

  @override
  ConsumerState<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends ConsumerState<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _qtyController;
  late final TextEditingController _priceController;
  late final TextEditingController _urlController;
  late final TextEditingController _noteController;

  String? _error;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameController = TextEditingController(text: item?.productName ?? '');
    _qtyController = TextEditingController(
      text: (item?.quantity ?? 1).toString(),
    );
    _priceController = TextEditingController(
      text: item == null
          ? ''
          : (item.unitPricePaise % 100 == 0
                ? (item.unitPricePaise ~/ 100).toString()
                : (item.unitPricePaise / 100).toStringAsFixed(2)),
    );
    _urlController = TextEditingController(text: item?.productUrl ?? '');
    _noteController = TextEditingController(text: item?.note ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    _urlController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _error = null);

    final user = ref.read(authControllerProvider).user;
    final uid = user?.uid ?? 'local_dev_user';
    final quantity = int.parse(_qtyController.text.trim());
    final pricePaise = CartValidators.parseRupeesToPaise(
      _priceController.text,
    )!;

    try {
      final controller = ref.read(cartControllerProvider.notifier);
      final existing = widget.existingItem;
      if (existing == null) {
        controller.addItem(
          groupId: widget.groupId,
          ownerUid: uid,
          productName: _nameController.text,
          quantity: quantity,
          unitPricePaise: pricePaise,
          productUrl: _urlController.text,
          note: _noteController.text,
        );
      } else {
        controller.updateItem(
          groupId: widget.groupId,
          itemId: existing.id,
          actorUid: uid,
          expectedVersion: existing.version,
          productName: _nameController.text,
          quantity: quantity,
          unitPricePaise: pricePaise,
          productUrl: _urlController.text,
          note: _noteController.text,
        );
      }
      if (mounted) context.pop();
    } catch (error) {
      setState(() => _error = error.toString().replaceFirst('Bad state: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingItem != null;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Item' : 'Add My Items')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  Card(
                    color: colors.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    hintText: 'e.g. Milk 500 ml',
                  ),
                  validator: CartValidators.validateProductName,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Qty'),
                        validator: CartValidators.validateQuantity,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Unit Price (INR)',
                          prefixText: '₹ ',
                        ),
                        validator: CartValidators.validatePriceRupees,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Product Link (Optional)',
                    helperText: 'Manual reference only — HostelCart does not scrape retailer pages.',
                    prefixIcon: Icon(Icons.link),
                  ),
                  validator: CartValidators.validateOptionalUrl,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Note (Optional)',
                    hintText: 'e.g. Full cream or toned',
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submit,
                  child: Text(isEditing ? 'Save Changes' : 'Add Item'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
