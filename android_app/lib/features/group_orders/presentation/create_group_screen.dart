import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/group_order_repository.dart';
import '../domain/group_order_models.dart';
import 'group_orders_controller.dart';

class _RetailerBrandStyle {
  const _RetailerBrandStyle({
    required this.primary,
    required this.accent,
    required this.lightBg,
    required this.darkBg,
    this.logoAsset,
    this.shortLabel,
    this.wordmarkPrefix,
    this.wordmarkSuffix,
  });

  final Color primary;
  final Color accent;
  final Color lightBg;
  final Color darkBg;
  final String? logoAsset;
  final String? shortLabel;
  final String? wordmarkPrefix;
  final String? wordmarkSuffix;
}

const Map<RetailerPlatform, _RetailerBrandStyle> _retailerBrands = {
  RetailerPlatform.zepto: _RetailerBrandStyle(
    primary: Color(0xFF47008F),
    accent: Color(0xFFFF3269),
    lightBg: Color(0xFFF3E8FF),
    darkBg: Color(0xFF281047),
    logoAsset: 'assets/images/zepto.jpg',
    shortLabel: 'Zepto',
  ),
  RetailerPlatform.blinkit: _RetailerBrandStyle(
    primary: Color(0xFF0C831F),
    accent: Color(0xFFF8CB46),
    lightBg: Color(0xFFFFF8DC),
    darkBg: Color(0xFF312A0E),
    logoAsset: 'assets/images/blinkit.png',
    shortLabel: 'Blinkit',
  ),
  RetailerPlatform.instamart: _RetailerBrandStyle(
    primary: Color(0xFFFC8019),
    accent: Color(0xFF1A53FF),
    lightBg: Color(0xFFFFF1E6),
    darkBg: Color(0xFF331B0A),
    logoAsset: 'assets/images/instamart.png',
    shortLabel: 'Instamart',
  ),
  RetailerPlatform.bigbasket: _RetailerBrandStyle(
    primary: Color(0xFF689F38),
    accent: Color(0xFF84C225),
    lightBg: Color(0xFFF1F8E9),
    darkBg: Color(0xFF1E2E14),
    shortLabel: 'BigBasket',
    wordmarkPrefix: 'big',
    wordmarkSuffix: 'basket',
  ),
  RetailerPlatform.flipkartMinutes: _RetailerBrandStyle(
    primary: Color(0xFF8B1538),
    accent: Color(0xFFE6B800),
    lightBg: Color(0xFFFDF0F2),
    darkBg: Color(0xFF3A0F1D),
    shortLabel: 'Minutes',
    wordmarkPrefix: 'Flipkart ',
    wordmarkSuffix: 'Min',
  ),
  RetailerPlatform.amazonNow: _RetailerBrandStyle(
    primary: Color(0xFF146EB4),
    accent: Color(0xFFFF9900),
    lightBg: Color(0xFFEBF4FC),
    darkBg: Color(0xFF0E2A42),
    shortLabel: 'Amazon Now',
    wordmarkPrefix: 'amazon',
    wordmarkSuffix: ' now',
  ),
  RetailerPlatform.other: _RetailerBrandStyle(
    primary: Color(0xFF246BFD),
    accent: Color(0xFF19B887),
    lightBg: Color(0xFFEFF3F9),
    darkBg: Color(0xFF1C283B),
    shortLabel: 'Other',
    wordmarkPrefix: 'Other',
    wordmarkSuffix: '',
  ),
};

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({this.initialPlatform, super.key});

  final RetailerPlatform? initialPlatform;

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetController = TextEditingController(text: '199');
  final _areaController = TextEditingController();
  final _upiController = TextEditingController();

  late RetailerPlatform _platform;
  SplitMethod _splitMethod = SplitMethod.proportional;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _platform = widget.initialPlatform ?? RetailerPlatform.blinkit;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _areaController.dispose();
    _upiController.dispose();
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
            organizerUpiId: _upiController.text,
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
    final isDark = theme.brightness == Brightness.dark;
    final selectedBrand = _retailerBrands[_platform]!;

    return Scaffold(
      appBar: AppBar(title: const Text('Create a Group')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Choose Retailer', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    // Compact 3-column grid so all 6 retailers fit cleanly without extra scrolling
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: RetailerPlatform.values.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 1.25,
                          ),
                      itemBuilder: (context, index) {
                        final platform = RetailerPlatform.values[index];
                        final brand = _retailerBrands[platform]!;
                        final selected = _platform == platform;
                        final bgColor = selected
                            ? (isDark ? brand.darkBg : brand.lightBg)
                            : colors.surfaceContainerLowest;
                        final borderColor = selected
                            ? (platform == RetailerPlatform.blinkit
                                  ? brand.accent
                                  : brand.primary)
                            : colors.outlineVariant;

                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => setState(() => _platform = platform),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: borderColor,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Stack(
                              children: [
                                if (selected)
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Icon(
                                      Icons.check_circle,
                                      size: 14,
                                      color: isDark
                                          ? brand.accent
                                          : brand.primary,
                                    ),
                                  ),
                                Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (brand.logoAsset != null)
                                        Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: Image.asset(
                                              brand.logoAsset!,
                                              height: 26,
                                              width: 44,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        )
                                      else
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: RichText(
                                            text: TextSpan(
                                              style: theme.textTheme.labelMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                              children: [
                                                TextSpan(
                                                  text: brand.wordmarkPrefix,
                                                  style: TextStyle(
                                                    color: isDark
                                                        ? colors.onSurface
                                                        : brand.primary,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: brand.wordmarkSuffix,
                                                  style: TextStyle(
                                                    color: brand.accent,
                                                    fontStyle:
                                                        platform ==
                                                            RetailerPlatform
                                                                .flipkartMinutes
                                                        ? FontStyle.italic
                                                        : FontStyle.normal,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      Text(
                                        brand.shortLabel ??
                                            platform.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              fontSize: 11,
                                              fontWeight: selected
                                                  ? FontWeight.w700
                                                  : FontWeight.w600,
                                              color: selected
                                                  ? (isDark
                                                        ? colors.onSurface
                                                        : brand.primary)
                                                  : colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _titleController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Group Title',
                                hintText: 'e.g. Block A Essentials',
                                prefixIcon: Icon(Icons.label_outline),
                              ),
                              validator: GroupValidators.validateTitle,
                            ),
                            const SizedBox(height: 12),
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 15,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Verify current minimum order value, fees, item availability and final amount in the retailer app.',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontSize: 11,
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _areaController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Hostel / Delivery Area (Optional)',
                                hintText: 'e.g. Block A Gate',
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _upiController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'Organizer UPI ID (Optional)',
                                hintText: 'e.g. name@upi or mobile@ybl',
                                prefixIcon: Icon(
                                  Icons.account_balance_wallet_outlined,
                                ),
                                helperText: 'Participants can pay their share directly via UPI. Never enter UPI PIN or OTP.',
                                helperMaxLines: 2,
                              ),
                              validator: GroupValidators.validateUpiId,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Default Charge Split',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            // Single-row clean aligned segmented control — "Proportional" never wraps!
                            SegmentedButton<SplitMethod>(
                              showSelectedIcon: false,
                              style: SegmentedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 10,
                                ),
                                textStyle: theme.textTheme.labelMedium
                                    ?.copyWith(fontSize: 12),
                              ),
                              segments: SplitMethod.values
                                  .map(
                                    (method) => ButtonSegment(
                                      value: method,
                                      label: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          method.label,
                                          maxLines: 1,
                                          softWrap: false,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              selected: {_splitMethod},
                              onSelectionChanged: (selection) {
                                setState(() => _splitMethod = selection.first);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: isDark
                            ? colors.primary
                            : selectedBrand.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text('Create ${_platform.displayName} Group'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
