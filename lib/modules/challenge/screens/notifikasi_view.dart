import 'package:material_ui/material_ui.dart';

import '../models/challenge_models.dart';
import '../services/challenge_controller.dart';
import '../ui/ch_common.dart';
import '../ui/ch_ui.dart';

/// Halaman Notifikasi: padanan notifikasi.html + notifikasi.js di web.
class NotifikasiView extends StatelessWidget {
  final ChallengeController c;
  final ValueChanged<String> onNavigate; // link notifikasi: "#/misi" atau "/story/..."
  final ValueChanged<int>? onOpenTab;
  const NotifikasiView({super.key, required this.c, required this.onNavigate, this.onOpenTab});

  static const _filters = [
    ('all', 'Semua'),
    ('streak', 'Streak'),
    ('misi', 'Misi'),
    ('peringkat', 'Peringkat'),
    ('lencana', 'Lencana'),
  ];

  @override
  Widget build(BuildContext context) {
    final d = c.data!;
    final list = c.filteredNotifs;
    final unread = d.unread;

    Widget body;
    if (list.isEmpty) {
      final none = d.notifs.isEmpty;
      body = EmptyCard(
        pose: 'senyum',
        title: none ? 'Belum ada notifikasi' : 'Tidak ada notifikasi di kategori ini',
        text: none ? 'Kabar baru muncul setelah kamu scan makanan atau punya teman.' : 'Coba pilih kategori lain.',
        actions: none
            ? [
                ChunkyButton(label: 'Scan makanan', icon: 'camera', kind: ChBtnKind.ok, onPressed: () => onOpenTab?.call(1)),
                ChunkyButton(label: 'Cari teman', icon: 'userplus', kind: ChBtnKind.ghost, onPressed: () => onOpenTab?.call(2)),
              ]
            : const [],
      );
    } else {
      body = Column(children: [
        for (final n in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _NotifRow(
              n: n,
              onOpen: () {
                c.markRead(n);
                if (n.link.isNotEmpty) onNavigate(n.link);
              },
              onDelete: () => c.dismiss(n),
              onAction: (a) async {
                final r = await c.respondToChallenge(n, a);
                if (!context.mounted) return;
                chToast(context, r.message.isEmpty ? (r.ok ? n.t : 'Belum berhasil, coba lagi.') : r.message,
                    icon: r.ok ? 'check' : 'alert');
              },
            ),
          ),
      ]);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const ChTopBar(title: 'Notifikasi'),
      Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
        for (final f in _filters) _FChip(label: f.$2, on: c.filter == f.$1, onTap: () => c.setFilter(f.$1)),
        ChunkyButton(
          label: 'Tandai semua dibaca',
          icon: 'check',
          kind: ChBtnKind.ghost,
          small: true,
          onPressed: unread == 0 ? null : c.readAll,
        ),
      ]),
      const SizedBox(height: 22),
      body,
    ]);
  }
}

class _FChip extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const _FChip({required this.label, required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final text = Text(label, style: fredoka(15, on ? t.tealText : t.text2));
    return GestureDetector(
      onTap: onTap,
      child: on
          ? InsetBox(depth: 3, blur: 7, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10), child: text)
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(99),
                boxShadow: [
                  BoxShadow(color: t.shD, offset: const Offset(4, 4), blurRadius: 9),
                  BoxShadow(color: t.shL, offset: const Offset(-4, -4), blurRadius: 9),
                ],
              ),
              child: text,
            ),
    );
  }
}

class _NotifRow extends StatelessWidget {
  final ChNotif n;
  final VoidCallback onOpen, onDelete;
  final ValueChanged<ChNotifAction> onAction;
  const _NotifRow({required this.n, required this.onOpen, required this.onDelete, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final tone = toneOf(n.tone);

    final content = Row(children: [
      Opacity(
        opacity: n.read ? 0.7 : 1,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: n.read ? tone.col.withValues(alpha: 0.6) : tone.col,
            borderRadius: BorderRadius.circular(17),
            boxShadow: [BoxShadow(color: tone.edge, offset: const Offset(0, 4))],
          ),
          child: Center(child: ChIcon(n.ico, size: 24, color: Colors.white)),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n.t, style: nunito(16.3, n.read ? t.text2 : t.text, w: FontWeight.w800, height: 1.3)),
            if (n.p.isNotEmpty) Text(n.p, style: nunito(14.4, t.text2, height: 1.35)),
          ]),
        ),
      ),
    ]);

    final card = GestureDetector(
      onTap: onOpen,
      behavior: HitTestBehavior.opaque,
      child: Stack(clipBehavior: Clip.none, children: [
        n.read
            ? InsetBox(radius: 22, depth: 4, blur: 9, padding: const EdgeInsets.fromLTRB(18, 16, 18, 16), child: content)
            : Raise(radius: 22, depth: 6, padding: const EdgeInsets.fromLTRB(18, 16, 18, 16), child: content),
        if (!n.read)
          Positioned(
            top: 14,
            right: 16,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: t.cta,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: t.ctaGlow, spreadRadius: 4)],
              ),
            ),
          ),
      ]),
    );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: card),
        GestureDetector(
          onTap: onDelete,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(child: ChIcon('x', size: 18, color: t.text2)),
          ),
        ),
      ]),
      if (n.actions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
          child: Wrap(spacing: 10, runSpacing: 10, children: [
            for (final a in n.actions)
              ChunkyButton(
                label: a.label,
                small: true,
                kind: a.tone == 'ok' ? ChBtnKind.ok : ChBtnKind.ghost,
                onPressed: n.busy ? null : () => onAction(a),
              ),
          ]),
        ),
    ]);
  }
}
