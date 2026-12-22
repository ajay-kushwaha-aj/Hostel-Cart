import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/platform_helper.dart';
import '../../../shared/theme/retailer_brand_theme.dart';
import '../../group_orders/domain/group_order_models.dart';
import '../domain/checkout_models.dart';

/// Shows a bottom-sheet chooser containing ONLY the quick-commerce apps
/// currently installed on the user's phone (just like a UPI app picker).
/// Falls back to opening the group's official website if none are installed.
Future<void> launchQuickCommerceCheckout(
  BuildContext context, {
  required GroupOrder group,
  required CheckoutManifest manifest,
}) async {
  if (manifest.items.isNotEmpty) {
    await Clipboard.setData(ClipboardData(text: manifest.toClipboardText()));
  }

  final candidates = <String, RetailerPlatform>{};
  for (final platform in RetailerPlatform.values) {
    final pkg = RetailerBrandTheme.of(platform).packageName;
    if (pkg != null) {
      candidates[pkg] = platform;
    }
  }

  final installed = await PlatformHelper.getInstalledApps(
    candidates.keys.toList(),
  );
  if (!context.mounted) return;

  if (installed.isEmpty) {
    if (manifest.items.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checked Out • Product list copied to clipboard.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
    return;
  }

  // Sort so the group's selected platform appears first.
  installed.sort((a, b) {
    final aMatch = candidates[a.packageName] == group.platform ? 0 : 1;
    final bMatch = candidates[b.packageName] == group.platform ? 0 : 1;
    return aMatch.compareTo(bMatch);
  });

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final colors = theme.colorScheme;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Open Quick-Commerce App',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Product list copied. Choose an installed app to continue checkout.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              ...installed.map((app) {
                final platform =
                    candidates[app.packageName] ?? RetailerPlatform.other;
                final brand = RetailerBrandTheme.of(platform);
                final isSelectedGroupPlatform = platform == group.platform;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: isSelectedGroupPlatform
                        ? (theme.brightness == Brightness.dark
                              ? brand.darkBg
                              : brand.lightBg)
                        : colors.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isSelectedGroupPlatform
                            ? brand.primary
                            : colors.outlineVariant,
                        width: isSelectedGroupPlatform ? 1.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: brand.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          app.appName.isNotEmpty
                              ? app.appName[0].toUpperCase()
                              : '?',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: brand.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      title: Text(
                        app.appName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: isSelectedGroupPlatform
                          ? Text(
                              'Selected for this group',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.brightness == Brightness.dark
                                    ? brand.darkText
                                    : brand.lightText,
                              ),
                            )
                          : null,
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
                        final launched = await PlatformHelper.openApp(
                          app.packageName,
                        );
                        if (!launched && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Could not open ${app.appName}.'),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}
