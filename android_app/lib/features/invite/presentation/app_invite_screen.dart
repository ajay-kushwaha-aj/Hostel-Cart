import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../auth/presentation/auth_controller.dart';

/// Generates a non-confidential, human-readable referral code without ever
/// exposing the user's raw Firebase UID.
String buildReferralCode({String? uid, String? displayName}) {
  final rawName = (displayName ?? 'FRIEND').trim().toUpperCase().replaceAll(
    RegExp(r'[^A-Z0-9]'),
    '',
  );
  final prefix = rawName.isEmpty
      ? 'USER'
      : (rawName.length > 4 ? rawName.substring(0, 4) : rawName);

  final seed = (uid?.isNotEmpty ?? false) ? uid! : 'hostelcart_guest_invite';
  final digest = sha256.convert(utf8.encode('hc_ref:$seed')).toString();
  final suffix = digest.substring(0, 4).toUpperCase();
  return 'HC-$prefix-$suffix';
}

class AppInviteScreen extends ConsumerWidget {
  const AppInviteScreen({super.key});

  static const _navy = Color(0xFF102B46);
  static const _cobalt = Color(0xFF2E6FF2);
  static const _mint = Color(0xFF22C58B);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final referralCode = buildReferralCode(
      uid: user?.uid,
      displayName: user?.displayName,
    );
    final referralLink = 'https://hostelcart.app/invite/$referralCode';
    final shareMessage =
        'Join me on HostelCart!\n'
        'Combine everyday quick-commerce orders with hostel mates and split charges fairly — Private Cart Mode keeps your items hidden.\n\n'
        'Referral Code: $referralCode\n'
        'Invite Link: $referralLink';

    return Scaffold(
      appBar: AppBar(title: const Text('Invite Friends')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Branded Gradient Hero Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_navy, Color(0xFF174378), _cobalt],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _cobalt.withValues(alpha: 0.22),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Image.asset(
                    'assets/images/logo_3d_mark.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Invite Hostel Mates',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Share HostelCart with friends so you can hit Targets together without buying unnecessary items.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFD6E6FA),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Referral Code Card
          Material(
            color: isDark ? colors.surfaceContainerLow : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: colors.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'YOUR REFERRAL CODE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colors.surfaceContainerHighest.withValues(
                              alpha: 0.45,
                            )
                          : const Color(0xFFF3F7FD),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _cobalt.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            referralCode,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.6,
                              color: isDark ? Colors.white : _navy,
                            ),
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Copy referral code',
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: referralCode),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Referral code copied.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_outlined, size: 20),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'YOUR REFERRAL LINK',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(
                        alpha: 0.35,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.link_rounded,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SelectableText(
                            referralLink,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copy referral link',
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: referralLink),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Referral link copied.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_outlined, size: 18),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Builder(
                    builder: (buttonContext) => FilledButton.icon(
                      onPressed: () => _shareInvite(
                        context,
                        buttonContext,
                        referralCode,
                        referralLink,
                        shareMessage,
                      ),
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Share Invite Banner'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // How It Works (honest, no fake reward claims)
          Text(
            'How It Works',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: isDark ? colors.surfaceContainerLow : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: colors.outlineVariant.withValues(alpha: 0.65),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: const Column(
              children: [
                _InviteStepRow(
                  step: '1',
                  title: 'Share your link or code',
                  subtitle: 'Send it to roommates or hostel friends.',
                ),
                Divider(height: 1),
                _InviteStepRow(
                  step: '2',
                  title: 'Create or join a group cart',
                  subtitle: 'Pick Zepto, Blinkit, Instamart, and more.',
                ),
                Divider(height: 1),
                _InviteStepRow(
                  step: '3',
                  title: 'Split charges fairly',
                  subtitle: 'Private Cart Mode keeps every item hidden.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareInvite(
    BuildContext context,
    BuildContext buttonContext,
    String referralCode,
    String link,
    String message,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      final pngBytes = await _renderReferralBannerPng(
        referralCode: referralCode,
        referralLink: link,
      );
      final safeCode = referralCode.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
      final file = File(
        '${Directory.systemTemp.path}/hostelcart_referral_${safeCode.isEmpty ? 'invite' : safeCode}.png',
      );
      await file.writeAsBytes(pngBytes, flush: true);

      final result = await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(
              file.path,
              mimeType: 'image/png',
              name: 'HostelCart-Invite.png',
            ),
          ],
          text: message,
          subject: 'Join me on HostelCart',
          sharePositionOrigin: origin,
        ),
      );
      if (result.status == ShareResultStatus.unavailable) {
        messenger.showSnackBar(
          SnackBar(
            content: const Text('Share sheet is unavailable on this device.'),
            action: SnackBarAction(
              label: 'Copy Link',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: link));
              },
            ),
          ),
        );
      }
    } on MissingPluginException {
      messenger.showSnackBar(
        SnackBar(
          content: const Text(
            'Native share plugin not loaded. Stop & rebuild with flutter run.',
          ),
          action: SnackBarAction(
            label: 'Copy Link',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: link));
            },
          ),
        ),
      );
    } catch (error) {
      // Fallback to text share so the user can still invite even if temp write fails.
      try {
        await SharePlus.instance.share(
          ShareParams(
            text: message,
            subject: 'Join me on HostelCart',
            sharePositionOrigin: origin,
          ),
        );
      } catch (_) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Could not open share sheet: $error'),
            action: SnackBarAction(
              label: 'Copy Link',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: link));
              },
            ),
          ),
        );
      }
    }
  }

  Future<Uint8List> _renderReferralBannerPng({
    required String referralCode,
    required String referralLink,
  }) async {
    const size = 1080.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));

    // Navy -> Cobalt gradient background
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, size, size),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 0),
          const Offset(size, size),
          const [_navy, Color(0xFF174378), _cobalt],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Subtle ambient orbs
    canvas.drawCircle(
      const Offset(950, 140),
      230,
      Paint()..color = _mint.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      const Offset(110, 950),
      250,
      Paint()..color = const Color(0xFF60A5FA).withValues(alpha: 0.14),
    );

    // Logo badge
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(76, 68, 108, 108),
        const Radius.circular(28),
      ),
      Paint()..color = Colors.white,
    );
    try {
      final data = await rootBundle.load('assets/images/logo_3d_mark.png');
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: 180,
        targetHeight: 180,
      );
      final frame = await codec.getNextFrame();
      final logo = frame.image;
      canvas.drawImageRect(
        logo,
        Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()),
        const Rect.fromLTWH(88, 80, 84, 84),
        Paint()..filterQuality = FilterQuality.high,
      );
    } catch (_) {}

    _drawBannerText(
      canvas,
      'HostelCart',
      const Offset(212, 74),
      const TextStyle(
        color: Colors.white,
        fontSize: 54,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
      ),
      maxWidth: 540,
    );
    _drawBannerText(
      canvas,
      'Shop Together. Save Together.',
      const Offset(214, 138),
      const TextStyle(
        color: Color(0xFFD6E6FA),
        fontSize: 26,
        fontWeight: FontWeight.w500,
      ),
      maxWidth: 540,
    );

    // Verified referral pill
    final pillRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(738, 92, 266, 58),
      const Radius.circular(29),
    );
    canvas.drawRRect(pillRect, Paint()..color = _mint.withValues(alpha: 0.22));
    canvas.drawRRect(
      pillRect,
      Paint()
        ..color = _mint.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _drawBannerText(
      canvas,
      'APP INVITE',
      const Offset(738, 106),
      const TextStyle(
        color: Color(0xFFBDF7DF),
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.6,
      ),
      maxWidth: 266,
      align: TextAlign.center,
    );

    // White elevated card
    final cardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(76, 232, 928, 650),
      const Radius.circular(42),
    );
    canvas.drawRRect(
      cardRect.shift(const Offset(0, 18)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    canvas.drawRRect(cardRect, Paint()..color = Colors.white);

    _drawBannerText(
      canvas,
      'Join your hostel mates on HostelCart',
      const Offset(136, 294),
      const TextStyle(
        color: _navy,
        fontSize: 46,
        fontWeight: FontWeight.w800,
        height: 1.15,
      ),
      maxWidth: 808,
      maxLines: 2,
      align: TextAlign.center,
    );
    _drawBannerText(
      canvas,
      'Combine quick-commerce orders on Zepto, Blinkit, Instamart & more without buying unnecessary items.',
      const Offset(136, 424),
      const TextStyle(
        color: Color(0xFF526477),
        fontSize: 26,
        fontWeight: FontWeight.w500,
        height: 1.35,
      ),
      maxWidth: 808,
      maxLines: 2,
      align: TextAlign.center,
    );

    // Referral code box
    final codeBox = RRect.fromRectAndRadius(
      const Rect.fromLTWH(136, 538, 808, 174),
      const Radius.circular(28),
    );
    canvas.drawRRect(codeBox, Paint()..color = const Color(0xFFF3F7FD));
    canvas.drawRRect(
      codeBox,
      Paint()
        ..color = _cobalt.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    _drawBannerText(
      canvas,
      'REFERRAL CODE',
      const Offset(136, 566),
      const TextStyle(
        color: Color(0xFF526477),
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 2.0,
      ),
      maxWidth: 808,
      align: TextAlign.center,
    );
    _drawBannerText(
      canvas,
      referralCode,
      const Offset(136, 610),
      const TextStyle(
        color: _navy,
        fontSize: 62,
        fontWeight: FontWeight.w900,
        letterSpacing: 4.0,
        fontFamily: 'monospace',
      ),
      maxWidth: 808,
      align: TextAlign.center,
    );

    // Referral link line
    _drawBannerText(
      canvas,
      referralLink,
      const Offset(136, 744),
      const TextStyle(
        color: _cobalt,
        fontSize: 26,
        fontWeight: FontWeight.w700,
      ),
      maxWidth: 808,
      align: TextAlign.center,
    );

    _drawBannerText(
      canvas,
      'Private Cart Mode keeps every item hidden until you consent.',
      const Offset(136, 808),
      const TextStyle(
        color: Color(0xFF0F766E),
        fontSize: 23,
        fontWeight: FontWeight.w700,
      ),
      maxWidth: 808,
      align: TextAlign.center,
    );

    // Footer
    _drawBannerText(
      canvas,
      'Exact Integer-Paise Cost Splitting  •  Privacy First',
      const Offset(76, 932),
      const TextStyle(
        color: Colors.white,
        fontSize: 27,
        fontWeight: FontWeight.w600,
      ),
      maxWidth: 928,
      align: TextAlign.center,
    );
    _drawBannerText(
      canvas,
      'Sent safely from the HostelCart Android app',
      const Offset(76, 982),
      const TextStyle(
        color: Color(0xFFC7DCF7),
        fontSize: 21,
        fontWeight: FontWeight.w500,
      ),
      maxWidth: 928,
      align: TextAlign.center,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static void _drawBannerText(
    Canvas canvas,
    String text,
    Offset offset,
    TextStyle style, {
    required double maxWidth,
    int maxLines = 1,
    TextAlign align = TextAlign.left,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: '...',
    )..layout(minWidth: maxWidth, maxWidth: maxWidth);
    painter.paint(canvas, offset);
  }
}

class _InviteStepRow extends StatelessWidget {
  const _InviteStepRow({
    required this.step,
    required this.title,
    required this.subtitle,
  });

  final String step;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      leading: CircleAvatar(
        radius: 15,
        backgroundColor: colors.primaryContainer,
        child: Text(
          step,
          style: TextStyle(
            color: colors.onPrimaryContainer,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
    );
  }
}
