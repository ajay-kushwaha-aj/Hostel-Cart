import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/currency_formatter.dart';
import '../domain/group_order_models.dart';

/// Generates a trustworthy, branded HostelCart invite banner PNG on-device
/// (public-safe fields only — ZERO private cart items, counts, URLs, or notes)
/// and shares it via the native Android share sheet along with a clean caption.
abstract final class InviteShareCard {
  static const _navy = Color(0xFF102B46);
  static const _cobalt = Color(0xFF2E6FF2);
  static const _mint = Color(0xFF22C58B);

  static String buildCaption(GroupOrder group) {
    final targetText = CurrencyFormatter.formatPaise(group.targetAmountPaise);
    final token = group.activeInvite?.token ?? '';
    return 'HostelCart — Group Shopping Invite\n'
        '--------------------------------\n'
        'Group: ${group.title}\n'
        'Platform: ${group.platform.displayName}\n'
        'Planning Target: $targetText\n'
        'Invite Code: $token\n\n'
        'How to join:\n'
        'Open HostelCart -> Groups -> Join a Group -> Enter code above.\n\n'
        'Private Cart Mode keeps your items hidden until you explicitly consent.';
  }

  static Future<ShareResult> shareGroupInvite({
    required GroupOrder group,
    Rect? sharePositionOrigin,
  }) async {
    final caption = buildCaption(group);
    final token = group.activeInvite?.token ?? '';
    try {
      final bytes = await _renderBannerPng(group);
      final safeToken = token.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
      final file = File(
        '${Directory.systemTemp.path}/hostelcart_invite_${safeToken.isEmpty ? 'group' : safeToken}.png',
      );
      await file.writeAsBytes(bytes, flush: true);

      return await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(
              file.path,
              mimeType: 'image/png',
              name: 'HostelCart-Invite.png',
            ),
          ],
          text: caption,
          subject: 'Join "${group.title}" on HostelCart',
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
    } on MissingPluginException {
      rethrow;
    } catch (_) {
      // Fall back to clean branded text if image generation/cache write fails.
      return await SharePlus.instance.share(
        ShareParams(
          text: caption,
          subject: 'Join "${group.title}" on HostelCart',
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
    }
  }

  static Future<Uint8List> _renderBannerPng(GroupOrder group) async {
    const size = 1080.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));

    // 1. Premium Navy -> Cobalt gradient background
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        const Offset(size, size),
        const [_navy, Color(0xFF174378), _cobalt],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, size, size), bgPaint);

    // Subtle soft glowing ambient circles
    canvas.drawCircle(
      const Offset(960, 140),
      230,
      Paint()..color = _mint.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      const Offset(110, 960),
      260,
      Paint()..color = const Color(0xFF60A5FA).withValues(alpha: 0.14),
    );

    // 2. Brand header row: Logo badge + HostelCart + Tagline
    final logoBadgeRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(76, 68, 108, 108),
      const Radius.circular(28),
    );
    canvas.drawRRect(logoBadgeRect, Paint()..color = Colors.white);

    try {
      final data = await rootBundle.load('assets/images/logo_3d_mark.png');
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: 180,
        targetHeight: 180,
      );
      final frame = await codec.getNextFrame();
      final logoImg = frame.image;
      canvas.drawImageRect(
        logoImg,
        Rect.fromLTWH(
          0,
          0,
          logoImg.width.toDouble(),
          logoImg.height.toDouble(),
        ),
        const Rect.fromLTWH(88, 80, 84, 84),
        Paint()..filterQuality = FilterQuality.high,
      );
    } catch (_) {
      // Skip logo image gracefully if bundle load fails in isolated tests.
    }

    _drawText(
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
    _drawText(
      canvas,
      'Shop Together. Save Together.',
      const Offset(214, 138),
      const TextStyle(
        color: Color(0xFFD6E6FA),
        fontSize: 26,
        fontWeight: FontWeight.w500,
      ),
      maxWidth: 600,
    );

    // Verified privacy pill at top-right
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
    _drawText(
      canvas,
      'VERIFIED INVITE',
      const Offset(738, 106),
      const TextStyle(
        color: Color(0xFFBDF7DF),
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.4,
      ),
      maxWidth: 266,
      align: TextAlign.center,
    );

    // 3. Elevated Pure-White Main Invite Card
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

    // Platform badge inside card
    final platText = group.platform.displayName.toUpperCase();
    final platWidth = (platText.length * 16.0 + 70.0).clamp(180.0, 420.0);
    final platRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(136, 286, platWidth, 54),
      const Radius.circular(27),
    );
    canvas.drawRRect(platRect, Paint()..color = const Color(0xFFEAF2FE));
    _drawText(
      canvas,
      platText,
      const Offset(136, 299),
      const TextStyle(
        color: _cobalt,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
      maxWidth: platWidth,
      align: TextAlign.center,
    );

    // Group Title
    _drawText(
      canvas,
      group.title,
      const Offset(136, 368),
      const TextStyle(
        color: _navy,
        fontSize: 52,
        fontWeight: FontWeight.w800,
        height: 1.15,
      ),
      maxWidth: 808,
      maxLines: 2,
    );

    // Target row
    final targetText = CurrencyFormatter.formatPaise(group.targetAmountPaise);
    _drawText(
      canvas,
      'Planning Target  •  $targetText  •  ${group.participants.length}/${group.participantLimit} members',
      const Offset(136, 496),
      const TextStyle(
        color: Color(0xFF526477),
        fontSize: 26,
        fontWeight: FontWeight.w600,
      ),
      maxWidth: 808,
    );

    // Divider line
    canvas.drawLine(
      const Offset(136, 558),
      const Offset(944, 558),
      Paint()
        ..color = const Color(0xFFE2E8F0)
        ..strokeWidth = 2,
    );

    // Highlighted Invite Code box
    final codeBoxRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(136, 594, 808, 178),
      const Radius.circular(28),
    );
    canvas.drawRRect(codeBoxRect, Paint()..color = const Color(0xFFF3F7FD));
    canvas.drawRRect(
      codeBoxRect,
      Paint()
        ..color = _cobalt.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    _drawText(
      canvas,
      'GROUP INVITE CODE',
      const Offset(136, 622),
      const TextStyle(
        color: Color(0xFF526477),
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 2.0,
      ),
      maxWidth: 808,
      align: TextAlign.center,
    );

    _drawText(
      canvas,
      group.activeInvite?.token ?? '—',
      const Offset(136, 666),
      const TextStyle(
        color: _navy,
        fontSize: 66,
        fontWeight: FontWeight.w900,
        letterSpacing: 6.0,
        fontFamily: 'monospace',
      ),
      maxWidth: 808,
      align: TextAlign.center,
    );

    // Privacy assurance line inside white card
    _drawText(
      canvas,
      'Private Cart Mode: Your items stay hidden until you consent.',
      const Offset(136, 806),
      const TextStyle(
        color: Color(0xFF0F766E),
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      maxWidth: 808,
      align: TextAlign.center,
    );

    // 4. Footer instruction on gradient
    _drawText(
      canvas,
      'Open HostelCart  ->  Groups  ->  Join a Group  ->  Enter Code',
      const Offset(76, 932),
      const TextStyle(
        color: Colors.white,
        fontSize: 27,
        fontWeight: FontWeight.w600,
      ),
      maxWidth: 928,
      align: TextAlign.center,
    );
    _drawText(
      canvas,
      'Sent safely from the HostelCart Android app • Zero spam, no item details shared',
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

  static void _drawText(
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
