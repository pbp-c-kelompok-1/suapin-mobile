import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/challenge_models.dart';
import '../services/challenge_controller.dart';
import '../ui/ch_common.dart';
import '../ui/ch_ui.dart';

/// Halaman Misi: padanan misi.html + misi.js di web.
class MisiView extends StatelessWidget {
  final ChallengeController c;
  final ValueChanged<int>? onOpenTab;
  const MisiView({super.key, required this.c, this.onOpenTab});

  void _go(BuildContext context, int tab) {
    if (onOpenTab != null) {
      onOpenTab!(tab);
    } else {
      chToast(context, 'Buka tab ${tab == 1 ? "Scan" : "Peringkat"} di bawah ya.', icon: 'alert');
    }
  }

  Future<void> _claim(BuildContext context, ChQuest q) async {
    final r = await c.claimQuest(q);
    if (!context.mounted) return;
    if (r.ok) {
      final xp = (r.data['xp'] as num?)?.toInt() ?? q.xp;
      chToast(context, '+$xp XP didapat dari "${q.title}"', icon: 'star');
      chConfetti(context, n: 60);
      if (r.data['leveledUp'] == true) {
        final lv = r.data['level'];
        Future.delayed(const Duration(milliseconds: 1800), () {
          if (context.mounted) {
            chToast(context, 'Naik ke level $lv!', icon: 'trophy');
          }
        });
      }
    } else {
      chToast(context, r.message.isEmpty ? 'Gagal mengklaim hadiah.' : r.message, icon: 'alert');
    }
  }

  Future<void> _openChest(BuildContext context) async {
    final r = await c.openChest();
    if (!context.mounted) return;
    if (r.ok) chConfetti(context, n: 80);
    chToast(context, r.ok ? 'Streak freeze +1' : (r.message.isEmpty ? 'Gagal membuka peti.' : r.message),
        icon: r.ok ? 'flame' : 'alert');
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final d = c.data!;
    final left = d.quests.length - d.questsDone;
    final over = d.budgetUsedKg > d.budgetMaxKg;

    String bubbleTitle, bubbleSub;
    if (d.totalScans == 0) {
      bubbleTitle = 'Belum ada scan!';
      bubbleSub = 'Foto makanan pertamamu untuk mulai.';
    } else if (d.scansToday == 0) {
      bubbleTitle = 'Belum scan hari ini.';
      bubbleSub = 'Foto makananmu supaya streak tetap aman.';
    } else if (left == 0) {
      bubbleTitle = 'Semua misi beres!';
      bubbleSub = d.chestClaimed
          ? 'Peti bonusmu sudah dibuka. Lanjut besok ya.'
          : d.chestCanClaim
              ? 'Buka petimu, lalu lanjut besok ya.'
              : (d.chestMessage.isEmpty
                  ? 'Kamu bisa klaim peti hadiah lagi minggu depan.'
                  : d.chestMessage);
    } else {
      bubbleTitle = 'Tinggal $left misi lagi, ayo!';
      bubbleSub = over ? 'Budget karbonmu sudah terlewat hari ini.' : 'Budget karbonmu masih aman hari ini.';
    }

    final maxed = d.game.cap == 0;
    final xpPct = maxed ? 1.0 : (d.game.xp / d.game.cap).clamp(0.0, 1.0).toDouble();
    final ratio = d.budgetMaxKg <= 0 ? 0.0 : (d.budgetUsedKg / d.budgetMaxKg).clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChTopBar(title: 'Misi hari ini', chips: [
          streakChip(t, d.game.streak),
          levelChip(t, d.game.level),
          ChChip(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.ac_unit_rounded, size: 20, color: ChC.blue500),
              const SizedBox(width: 8),
              Text('${d.game.freezes} Freeze', style: fredoka(15, t.text)),
            ]),
          ),
        ]),

        // ---- hero: maskot + gelembung + cincin budget ----
        Raise(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Stack(children: [
              Positioned(
                right: -70,
                top: -70,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      (t.isDark ? ChC.teal500.withValues(alpha: 0.28) : ChC.teal100.withValues(alpha: 0.7)),
                      (t.isDark ? ChC.teal500.withValues(alpha: 0) : ChC.teal100.withValues(alpha: 0)),
                    ], stops: const [0, 0.7]),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Mascot(pose: 'menyapa', size: 132, cheerTick: c.cheerTick),
                  const SizedBox(height: 18),
                  _Bubble(title: bubbleTitle, sub: bubbleSub),
                  const SizedBox(height: 20),
                  _Ring(ratio: ratio, used: d.budgetUsedKg, max: d.budgetMaxKg),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 26),

        // ---- bar XP ----
        Row(children: [
          Text(d.game.tier, style: fredoka(16, t.text)),
          const SizedBox(width: 12),
          Expanded(
            child: InsetBox(
              height: 22,
              padding: const EdgeInsets.all(4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: xpPct),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => FractionallySizedBox(
                    widthFactor: v.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        gradient: LinearGradient(colors: [t.xpA, t.xpB]),
                        boxShadow: [BoxShadow(color: const Color(0x80096B5D), blurRadius: 12)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(maxed ? 'Level maksimal' : '${d.game.xp} / ${d.game.cap} XP',
              style: nunito(14, t.text2, w: FontWeight.w800)),
        ]),
        const SizedBox(height: 26),

        if (d.totalScans == 0) ...[
          EmptyCard(
            title: 'Kamu belum pernah scan makanan',
            text: 'Scan makanan pertamamu untuk mulai mengumpulkan XP, streak, dan menyelesaikan misi.',
            actions: [
              ChunkyButton(label: 'Scan makanan', icon: 'camera', kind: ChBtnKind.ok, onPressed: () => _go(context, 1)),
              ChunkyButton(label: 'Cari teman', icon: 'userplus', kind: ChBtnKind.ghost, onPressed: () => _go(context, 2)),
            ],
          ),
          const SizedBox(height: 26),
        ],

        SecHead('3 misi untukmu', trailing: '${d.questsDone}/${d.quests.length} selesai'),
        for (final q in d.quests) ...[
          _QuestCard(
            q: q,
            onClaim: () => _claim(context, q),
            onScan: () => _go(context, 1),
          ),
          const SizedBox(height: 20),
        ],
        const SizedBox(height: 6),
        _Chest(
          ready: d.chestReady,
          opened: d.chestClaimed,
          canClaim: d.chestCanClaim,
          message: d.chestMessage,
          freezes: d.game.freezes,
          onOpen: () => _openChest(context),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final String title, sub;
  const _Bubble({required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
      Positioned(
        top: -7,
        child: Transform.rotate(
          angle: math.pi / 4,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(4)),
          ),
        ),
      ),
      SizedBox(
        width: double.infinity,
        child: InsetBox(
          radius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(children: [
            Text(title, textAlign: TextAlign.center, style: nunito(16, t.text, w: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(sub, textAlign: TextAlign.center, style: nunito(13.6, t.text2, w: FontWeight.w700)),
          ]),
        ),
      ),
    ]);
  }
}

class _Ring extends StatelessWidget {
  final double ratio, used, max;
  const _Ring({required this.ratio, required this.used, required this.max});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return SizedBox(
      width: 132,
      height: 132,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: ratio),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => CustomPaint(
          painter: _RingPainter(v, t),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(fmt1(used), style: fredoka(25.6, t.text, height: 1)),
              const SizedBox(height: 3),
              Text('dari ${fmt1(max)} kg CO\u2082', style: nunito(11.5, t.text2, w: FontWeight.w800)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final ChT t;
  _RingPainter(this.progress, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 14 * size.width / 120;
    final r = 50 * size.width / 120;
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: r);

    // jalur (track) dengan bayangan timbul tipis
    void track(Color c, Offset off, {double blur = 0}) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = c;
      if (blur > 0) p.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      canvas.drawCircle(center + off, r, p);
    }

    track(t.shD, const Offset(2, 2), blur: 2);
    track(t.shL, const Offset(-2, -2), blur: 2);
    track(t.bg, Offset.zero);

    if (progress > 0) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00E676), Color(0xFF0DA69B)],
        ).createShader(rect);
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, p);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress || old.t != t;
}

class _QuestCard extends StatelessWidget {
  final ChQuest q;
  final VoidCallback onClaim, onScan;
  const _QuestCard({required this.q, required this.onClaim, required this.onScan});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final tone = toneOf(q.tone);
    final ok = q.done;
    final ready = ok && !q.claimed;

    final icon = Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: ok ? null : tone.col,
        boxShadow: ok
            ? null
            : [
                BoxShadow(color: tone.edge, offset: const Offset(0, 5)),
                BoxShadow(color: tone.col.withValues(alpha: 0.3), offset: const Offset(0, 12), blurRadius: 18),
              ],
      ),
      child: ok
          ? InsetBox(
              radius: 18,
              child: Center(child: ChIcon('check', size: 28, color: t.ok)),
            )
          : Center(child: ChIcon(q.icon, size: 28, color: Colors.white)),
    );

    final action = q.claimed
        ? const ChunkyButton(label: 'Diklaim', icon: 'check', kind: ChBtnKind.ok)
        : ok
            ? ChunkyButton(label: 'Klaim +${q.xp} XP', icon: 'gift', kind: ChBtnKind.ok, onPressed: onClaim)
            : q.failed
                ? const ChunkyButton(label: 'Lewat budget', kind: ChBtnKind.ghost, small: true)
                : ChunkyButton(label: 'Scan sekarang', icon: 'camera', kind: ChBtnKind.ghost, small: true, onPressed: onScan);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: ready ? [BoxShadow(color: ChC.green500.withValues(alpha: 0.22), spreadRadius: 5)] : null,
      ),
      child: Raise(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            icon,
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(q.title, style: fredoka(18.4, t.text, height: 1.15)),
                const SizedBox(height: 2),
                Text(q.desc, style: nunito(15.2, t.text2)),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: InsetBox(
                      height: 16,
                      padding: const EdgeInsets.all(3),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: q.pct),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutBack,
                          builder: (_, v, _) => FractionallySizedBox(
                            widthFactor: v.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: tone.col,
                                borderRadius: BorderRadius.circular(99),
                                boxShadow: [BoxShadow(color: tone.col.withValues(alpha: 0.3), blurRadius: 10)],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${q.val}/${q.goal}', style: fredoka(14.4, t.text)),
                ]),
                if (q.why.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                    decoration: BoxDecoration(
                      color: t.isDark ? ChC.teal500.withValues(alpha: 0.16) : ChC.teal50,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      ChIcon('leaf', size: 14, color: t.tealText),
                      const SizedBox(width: 6),
                      Flexible(child: Text(q.why, style: nunito(12.8, t.tealText, w: FontWeight.w800))),
                    ]),
                  ),
                ],
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            if (q.xp > 0)
              Row(children: [
                ChIcon('star', size: 18, color: t.greenText),
                const SizedBox(width: 6),
                Text('+${q.xp} XP', style: fredoka(15.2, t.greenText, w: FontWeight.w700)),
              ])
            else
              const SizedBox.shrink(),
            action,
          ]),
        ]),
      ),
    );
  }
}

class _Chest extends StatelessWidget {
  final bool ready, opened, canClaim;
  final int freezes;
  final String message;
  final VoidCallback onOpen;
  const _Chest({required this.ready, required this.opened, required this.canClaim, required this.message, required this.freezes, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final blocked = ready && !opened && !canClaim;
    final weeklyLimit = message.contains('minggu depan');
    final title = opened
        ? 'Streak freeze didapat!'
        : blocked
            ? weeklyLimit ? 'Batas klaim freeze minggu ini habis' : 'Streak freeze penuh'
            : ready ? 'Peti bonus siap dibuka' : 'Peti bonus terkunci';
    final desc = opened
        ? 'Kamu punya $freezes streak freeze. Streak aman kalau kamu skip 1 hari.'
        : blocked
            ? (message.isEmpty ? 'Kamu bisa klaim peti hadiah lagi minggu depan.' : message)
        : ready
            ? 'Ketiga misi selesai. Ambil hadiahmu.'
            : 'Selesaikan ketiga misi untuk buka peti dan dapat 1 streak freeze.';

    final ico = opened
        ? Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFC24D), ChC.warn],
              ),
              boxShadow: [
                const BoxShadow(color: Color(0xFFB87400), offset: Offset(0, 5)),
                BoxShadow(color: ChC.warn.withValues(alpha: 0.4), offset: const Offset(0, 12), blurRadius: 20),
              ],
            ),
            child: Center(child: ChIcon('gift', size: 34, color: Colors.white)),
          )
        : SizedBox(
            width: 72,
            height: 72,
            child: InsetBox(
              radius: 24,
              depth: 5,
              blur: 10,
              child: Center(child: ChIcon('gift', size: 34, color: ChC.warn)),
            ),
          );

    return Raise(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          ico,
          const SizedBox(width: 18),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: fredoka(18.4, t.text, height: 1.15)),
              const SizedBox(height: 2),
              Text(desc, style: nunito(15, t.text2)),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        ChunkyButton(
          label: opened
              ? 'Sudah dibuka'
              : blocked ? weeklyLimit ? 'Klaim minggu depan' : 'Gunakan freeze dulu' : 'Buka peti',
          kind: ChBtnKind.ok,
          expand: true,
          onPressed: (!ready || opened || !canClaim) ? null : onOpen,
        ),
      ]),
    );
  }
}
