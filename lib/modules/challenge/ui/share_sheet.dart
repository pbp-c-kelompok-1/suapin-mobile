import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../social/social_config.dart';
import 'ch_ui.dart';
import 'share_card.dart';

/// Lembar "Bagikan laporanmu" (padanan openShare() di share.js).
Future<void> openShareSheet(BuildContext context, ShareCardData d) async {
  final ctrl = ChScope.ctrl(context);
  Uint8List png;
  try {
    png = await renderShareCardPng(d);
  } catch (_) {
    if (context.mounted) chToast(context, 'Gagal membuat gambar laporan.', icon: 'alert');
    return;
  }
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ChScope(controller: ctrl, child: _ShareSheet(png: png, data: d)),
  );
}

class _Target {
  final String label, mark;
  final Color? color;
  final bool gradient;
  const _Target(this.label, this.mark, this.color, {this.gradient = false});
}

const _targets = [
  _Target('WhatsApp', 'WA', Color(0xFF25D366)),
  _Target('X', 'X', Color(0xFF111111)),
  _Target('Threads', '@', Color(0xFF222222)),
  _Target('Telegram', 'TG', Color(0xFF2AA3E0)),
  _Target('Facebook', 'f', Color(0xFF1877F2)),
  _Target('Instagram', 'IG', null, gradient: true),
];

class _ShareSheet extends StatelessWidget {
  final Uint8List png;
  final ShareCardData data;
  const _ShareSheet({required this.png, required this.data});

  /// Gambar terlampir lewat menu bagikan bawaan Android (sama seperti di HP pada versi web).
  Future<void> _shareImage(BuildContext context) async {
    final msg = shareText(data);
    try {
      if (kIsWeb) {
        await SharePlus.instance.share(ShareParams(text: msg));
        return;
      }
      final dir = await Directory.systemTemp.createTemp('suapin_share');
      final f = File('${dir.path}/laporan-suapin.png');
      await f.writeAsBytes(png);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(f.path, mimeType: 'image/png')], text: msg),
      );
    } catch (_) {
      if (context.mounted) chToast(context, 'Menu bagikan tidak bisa dibuka.', icon: 'alert');
    }
  }

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: '${shareText(data)} ${SocialConfig.baseUrl}/'));
    if (context.mounted) chToast(context, 'Tautan disalin', icon: 'check');
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final itemW = (MediaQuery.of(context).size.width - 48 - 36) / 4;

    Widget opt(String label, Widget dot, VoidCallback onTap) => SizedBox(
          width: itemW,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Column(children: [
              dot,
              const SizedBox(height: 6),
              Text(label, textAlign: TextAlign.center, style: nunito(12, t.text, w: FontWeight.w800)),
            ]),
          ),
        );

    Widget dot(Widget child, {Color? color, Gradient? gradient}) => Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, gradient: gradient, borderRadius: BorderRadius.circular(18)),
          child: child,
        );

    Widget plainDot(String glyph) => SizedBox(
          width: 52,
          height: 52,
          child: InsetBox(radius: 18, depth: 2, blur: 5, child: Center(child: Text(glyph, style: fredoka(20, t.text)))),
        );

    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text('Bagikan laporanmu', style: fredoka(20, t.text))),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(12)),
                  child: Center(child: ChIcon('x', size: 18, color: t.text2)),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 210,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 8))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.memory(png, fit: BoxFit.fitWidth),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ChunkyButton(
              label: 'Bagikan lewat aplikasi lain',
              kind: ChBtnKind.ok,
              expand: true,
              onPressed: () => _shareImage(context),
            ),
            const SizedBox(height: 16),
            Text('Atau pilih tujuan:', style: nunito(14.4, t.text2, w: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(spacing: 12, runSpacing: 14, children: [
              for (final g in _targets)
                opt(
                  g.label,
                  dot(
                    Text(g.mark, style: fredoka(16.8, Colors.white, w: FontWeight.w700)),
                    color: g.color,
                    gradient: g.gradient
                        ? const LinearGradient(
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                            colors: [Color(0xFFF9A825), Color(0xFFE1306C), Color(0xFF7B3FE4)],
                          )
                        : null,
                  ),
                  () => _shareImage(context),
                ),
              opt('Salin tautan', plainDot('\u29c9'), () => _copyLink(context)),
              opt('Simpan gambar', plainDot('\u2193'), () => _shareImage(context)),
            ]),
            const SizedBox(height: 14),
            Text(
              'Pilih aplikasi di menu yang muncul, gambar laporan langsung terlampir. Untuk menyimpan, pilih opsi simpan ke berkas atau galeri.',
              style: nunito(12.5, t.text2, w: FontWeight.w700, height: 1.45),
            ),
          ]),
        ),
      ),
    );
  }
}
