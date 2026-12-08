import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/avatar_meta.dart';
import '../models/challenge_models.dart';
import '../services/challenge_controller.dart';
import '../utils/profile_validator.dart';
import '../ui/ch_common.dart';
import '../ui/ch_ui.dart';

/// Halaman Profil: padanan profil.html + profil.js di web (edit avatar, nama, bio).
class ProfilView extends StatefulWidget {
  final ChallengeController c;
  const ProfilView({super.key, required this.c});

  @override
  State<ProfilView> createState() => _ProfilViewState();
}

class _ProfilViewState extends State<ProfilView> {
  bool _editing = false;
  late int _pending;
  String _tab = 'all';
  final _name = TextEditingController();
  final _bio = TextEditingController();
  bool _saving = false;
  String? _nameErr;
  String? _bioErr;

  ChallengeData get d => widget.c.data!;

  @override
  void initState() {
    super.initState();
    _pending = d.user.avatar;
    _name.text = d.user.name;
    _bio.text = d.user.bio;
    widget.c.refreshStats();
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _startEdit() => setState(() {
        _pending = d.user.avatar;
        _tab = avTab(d.user.avatar);
        _name.text = d.user.name;
        _bio.text = d.user.bio;
        _nameErr = null;
        _bioErr = null;
        _editing = true;
      });

  void _cancel() => setState(() {
        _pending = d.user.avatar;
        _name.text = d.user.name;
        _bio.text = d.user.bio;
        _nameErr = null;
        _bioErr = null;
        _editing = false;
      });

  Future<void> _save() async {
    if (avLocked(_pending, d.game.level)) return;
    final nameErr = validateName(_name.text);
    final bioErr = validateBio(_bio.text);
    if (nameErr != null || bioErr != null) {
      setState(() {
        _nameErr = nameErr;
        _bioErr = bioErr;
      });
      chToast(context, nameErr ?? bioErr!, icon: 'alert');
      return;
    }
    final avatarChanged = _pending != d.user.avatar;
    setState(() => _saving = true);
    final r = await widget.c.saveProfile(
      avatar: _pending,
      name: normalizeText(_name.text),
      bio: normalizeText(_bio.text),
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (r.ok) _editing = false;
    });
    if (r.ok && avatarChanged) chConfetti(context, n: 50);
    chToast(context, r.ok ? 'Profil disimpan' : (r.message.isEmpty ? 'Gagal menyimpan profil.' : r.message),
        icon: r.ok ? 'check' : 'alert');
  }

  void _shuffle() {
    final pool = [
      for (var i = 0; i < kAvatarTotal; i++)
        if (!avLocked(i, d.game.level) && i != _pending) i
    ];
    if (pool.isEmpty) return;
    setState(() {
      _pending = pool[math.Random().nextInt(pool.length)];
      _tab = avTab(_pending);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final lv = d.game.level;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ChTopBar(title: 'Profil', chips: [streakChip(t, d.game.streak), levelChip(t, lv)]),
      _profileCard(t, lv),
      const SizedBox(height: 26),
      _pickCard(t, lv),
      const SizedBox(height: 26),
      _statsCard(t),
    ]);
  }

  // ---------- kartu profil ----------

  Widget _profileCard(ChT t, int lv) {
    final id = _pending;
    final locked = avLocked(id, lv);
    final sp = avIsSp(id);
    final xp = d.game.xp, cap = d.game.cap;
    final pct = cap > 0 ? (xp / cap).clamp(0.0, 1.0).toDouble() : 1.0;
    final remaining = math.max(0, cap - xp);
    final meta = locked
        ? 'Terbuka di level ${avLevelReq(id)}'
        : sp
            ? kSpecials[id - 100].d
            : id == d.user.avatar
                ? 'Dipakai sekarang'
                : _editing
                    ? 'Belum disimpan'
                    : 'Belum dipakai';

    return Raise(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(
          child: SizedBox(
            width: 190,
            height: 190,
            child: InsetBox(depth: 6, blur: 14, child: Center(child: ChAvatar(id, size: 150))),
          ),
        ),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Flexible(child: Text(avName(id), textAlign: TextAlign.center, style: fredoka(22, t.text))),
          if (sp) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: ChC.warn.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(99)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                ChIcon('star', size: 13, color: const Color(0xFFB87400)),
                const SizedBox(width: 4),
                Text('Spesial', style: nunito(12, const Color(0xFFB87400), w: FontWeight.w800)),
              ]),
            ),
          ],
        ]),
        const SizedBox(height: 4),
        Text(meta, textAlign: TextAlign.center, style: nunito(14, t.text2, w: FontWeight.w700)),
        const SizedBox(height: 18),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('$xp/$cap XP', style: nunito(13.6, t.text, w: FontWeight.w800)),
          Flexible(
            child: Text(
              cap > 0 ? '$remaining XP lagi untuk ke level ${lv + 1}' : 'Level maksimum tercapai',
              textAlign: TextAlign.right,
              style: nunito(12.5, t.text2, w: FontWeight.w700),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        InsetBox(
          height: 18,
          padding: const EdgeInsets.all(4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: xp > 0 ? math.max(pct, 0.04) : 0.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => FractionallySizedBox(
                widthFactor: v,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: LinearGradient(colors: [t.xpA, t.xpB]),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('Nama', style: nunito(13.6, t.text2, w: FontWeight.w800)),
        const SizedBox(height: 6),
        _field(t, _name, maxLength: nameMax, lines: 1, error: _nameErr,
            onChanged: (v) => setState(() => _nameErr = validateName(v))),
        const SizedBox(height: 12),
        Row(children: [
          Text('Bio', style: nunito(13.6, t.text2, w: FontWeight.w800)),
          const SizedBox(width: 6),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _bio,
            builder: (_, v, _) => Text('${v.text.length}/80', style: nunito(12, t.text2, w: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 6),
        _field(t, _bio, maxLength: bioMax, lines: 2, error: _bioErr,
            onChanged: (v) => setState(() => _bioErr = validateBio(v))),
        const SizedBox(height: 12),
        Text(
          _editing
              ? 'Pilih avatar di bawah, ubah nama & bio, lalu simpan sekaligus.'
              : 'Ketuk Edit profil untuk mengganti avatar, nama, dan bio.',
          style: nunito(13.6, t.text2, w: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        if (!_editing)
          ChunkyButton(label: 'Edit profil', kind: ChBtnKind.ghost, expand: true, onPressed: _startEdit)
        else
          Row(children: [
            Expanded(child: ChunkyButton(label: 'Batal', kind: ChBtnKind.ghost, expand: true, onPressed: _saving ? null : _cancel)),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ChunkyButton(
                label: _saving ? 'Menyimpan...' : 'Simpan perubahan',
                kind: ChBtnKind.ok,
                expand: true,
                onPressed: (_saving || locked) ? null : _save,
              ),
            ),
          ]),
      ]),
    );
  }

  Widget _field(ChT t, TextEditingController ctrl,
      {required int maxLength, required int lines, String? error, ValueChanged<String>? onChanged}) {
    final box = InsetBox(
      radius: 16,
      depth: 3,
      blur: 7,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: TextField(
        controller: ctrl,
        enabled: _editing,
        maxLength: maxLength,
        maxLines: lines,
        minLines: lines,
        onChanged: onChanged,
        style: nunito(15.2, t.text, w: FontWeight.w700),
        cursorColor: t.cta,
        decoration: const InputDecoration(border: InputBorder.none, counterText: '', isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 10)),
      ),
    );
    if (error == null) return box;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      box,
      Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
        child: Text(error, style: nunito(12.5, ChC.danger, w: FontWeight.w800, height: 1.35)),
      ),
    ]);
  }

  // ---------- pemilih avatar ----------

  Widget _pickCard(ChT t, int lv) {
    final unlocked = [for (var i = 0; i < kAvatarTotal; i++) if (!avLocked(i, lv)) i].length;
    final ids = _tab == 'all'
        ? [for (var i = 0; i < kAvatarTotal; i++) i]
        : _tab == 'sp'
            ? [for (var i = 100; i < kAvatarTotal; i++) i]
            : [for (var i = 0; i < 10; i++) int.parse(_tab) * 10 + i];

    Widget? lockBar;
    if (_tab == 'sp') {
      final got = [for (var i = 0; i < kSpecials.length; i++) if (!avLocked(100 + i, lv)) i].length;
      lockBar = _lockBar(t, 'star', 'Makanan & minuman khas Indonesia. Terbuka bertahap, kamu sudah punya $got dari ${kSpecials.length}.', sp: true);
    } else if (_tab != 'all' && lv < kSpecies[int.parse(_tab)].lv) {
      final sp = kSpecies[int.parse(_tab)];
      lockBar = _lockBar(t, 'lock', '${sp.n} terbuka di level ${sp.lv}. Kamu sekarang Lv $lv, tinggal ${sp.lv - lv} level lagi.');
    }

    return Opacity(
      opacity: _editing ? 1 : 0.85,
      child: Raise(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SecHead('Pilih avatarmu', trailing: '$unlocked/$kAvatarTotal terbuka'),
          SizedBox(
            height: 64,
            child: ChHScroll(
              builder: (context, ctrl) => ListView(
                controller: ctrl,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(bottom: 12),
                children: [
                  _spTab(t, 'all', 'Semua', null, lv),
                  for (var i = 0; i < kSpecies.length; i++)
                    _spTab(t, '$i', kSpecies[i].n, i * 10, lv, locked: lv < kSpecies[i].lv),
                  _spTab(t, 'sp', 'Spesial', 100, lv, special: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ChunkyButton(label: 'Acak', icon: 'shuffle', kind: ChBtnKind.ghost, small: true, onPressed: _editing ? _shuffle : null),
          ),
          if (lockBar != null) ...[const SizedBox(height: 12), lockBar],
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [for (final i in ids) _cell(t, i, lv)],
          ),
        ]),
      ),
    );
  }

  Widget _lockBar(ChT t, String icon, String text, {bool sp = false}) {
    final bg = sp ? (t.isDark ? ChC.warn.withValues(alpha: 0.18) : const Color(0xFFFFF3CF)) : t.bg;
    final fg = sp ? (t.isDark ? ChC.warn : const Color(0xFF8A5A00)) : t.text2;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ChIcon(icon, size: 18, color: sp ? fg : (icon == 'lock' ? t.text2 : ChC.warn)),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: nunito(13.2, fg, w: FontWeight.w700, height: 1.4))),
      ]),
    );
  }

  Widget _spTab(ChT t, String key, String label, int? avatarId, int lv,
      {bool locked = false, bool special = false}) {
    final on = _tab == key;
    final fg = special ? (t.isDark ? ChC.warn : const Color(0xFF8A5A00)) : (on ? t.tealText : t.text2);
    final mini = avatarId == null
        ? null
        : locked
            ? Opacity(opacity: 0.5, child: _gray(ChAvatar(avatarId, size: 24)))
            : ChAvatar(avatarId, size: 24);
    final inner = Row(mainAxisSize: MainAxisSize.min, children: [
      if (mini != null) ...[mini, const SizedBox(width: 6)],
      Text(label, style: fredoka(13.6, fg)),
      if (locked) ...[const SizedBox(width: 6), ChIcon('lock', size: 12, color: t.text2)],
    ]);
    final spBg = t.isDark ? ChC.warn.withValues(alpha: 0.2) : const Color(0xFFFFF3CF);
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 4, bottom: 8),
      child: GestureDetector(
        onTap: () => setState(() => _tab = key),
        child: on
            ? InsetBox(depth: 3, blur: 6, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), child: inner)
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: special ? spBg : t.surface,
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: [
                    BoxShadow(color: t.shD, offset: const Offset(3, 3), blurRadius: 7),
                    BoxShadow(color: t.shL, offset: const Offset(-3, -3), blurRadius: 7),
                  ],
                ),
                child: inner,
              ),
      ),
    );
  }

  /// Hitam-putih (filter: grayscale(1) di CSS).
  Widget _gray(Widget child) => ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0, 0, 0, 1, 0,
        ]),
        child: child,
      );

  Widget _cell(ChT t, int i, int lv) {
    final lk = avLocked(i, lv);
    final sel = i == _pending;
    final sp = avIsSp(i);
    final current = i == d.user.avatar;

    final lockCol = sp ? (t.isDark ? ChC.warn : const Color(0xFFB7791F)) : t.text2;
    final avatar = Positioned.fill(
      child: lk ? Opacity(opacity: 0.45, child: _gray(ChAvatar(i, size: 60))) : ChAvatar(i, size: 60),
    );
    final content = Stack(clipBehavior: Clip.none, children: [
      avatar,
      if (lk)
        Positioned.fill(
          child: Opacity(
            opacity: 0.6,
            child: Stack(alignment: Alignment.center, children: [
              Opacity(opacity: 0.8, child: ChIcon('lock', size: 28, color: lockCol)),
              Positioned(
                bottom: 0,
                child: Text('Lv ${avLevelReq(i)}', style: nunito(9.4, lockCol, w: FontWeight.w800)),
              ),
            ]),
          ),
        ),
      if (sp)
        Positioned(top: -1, left: 0, child: ChIcon('star', size: 15, color: ChC.warn, fill: ChC.warn)),
      if (current)
        Positioned(
          top: -13,
          right: -13,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: t.ok,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: t.okEdge, offset: const Offset(0, 2))],
            ),
            child: Center(child: ChIcon('check', size: 14, color: Colors.white)),
          ),
        ),
    ]);

    Widget cell;
    if (sel) {
      cell = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: t.cta, width: 3),
        ),
        child: InsetBox(radius: 19, depth: 4, blur: 9, padding: const EdgeInsets.all(4), child: content),
      );
    } else {
      cell = Raise(
        depth: 5,
        radius: 22,
        padding: const EdgeInsets.all(7),
        color: sp ? null : t.surface,
        gradient: sp
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: t.isDark
                    ? [ChC.warn.withValues(alpha: 0.22), t.surface]
                    : const [Color(0xFFFFF3CF), Color(0xFFFFFAEB)],
              )
            : null,
        child: content,
      );
    }

    return GestureDetector(
      onTap: () {
        if (!_editing) return;
        if (lk) {
          chToast(context, 'Avatar ini terbuka di level ${avLevelReq(i)}', icon: 'alert');
          return;
        }
        setState(() => _pending = i);
      },
      child: cell,
    );
  }

  // ---------- statistik & lencana ----------

  Widget _statsCard(ChT t) {
    final s = d.stats;
    final items = [
      ('${s.scans}', 'Total scan'),
      ('${s.recordStreak}', 'Streak terbaik (hari)'),
      (fmt1(s.avoidedKg), 'kg CO\u2082 hemat hari ini'),
      (s.campusRank != null ? '#${s.campusRank}' : '\u2013', 'Peringkat kampus'),
      ('${s.badges}/${s.badgesTotal}', 'Lencana didapat'),
    ];
    return Raise(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SecHead('Statistik & Lencana'),
        Wrap(spacing: 12, runSpacing: 12, children: [
          for (final it in items)
            SizedBox(
              width: (MediaQuery.of(context).size.width - 20 * 2 - 18 * 2 - 12) / 2,
              child: Raise(
                depth: 4,
                radius: 18,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(it.$1, style: fredoka(24, t.text)),
                  const SizedBox(height: 2),
                  Text(it.$2, style: nunito(12.8, t.text2, w: FontWeight.w800)),
                ]),
              ),
            ),
        ]),
        const SizedBox(height: 14),
        Text(
          '"Hemat hari ini" = budget harianmu dikurangi emisi makananmu hari ini. Angkanya berubah tiap kamu scan, jadi 0 kalau sudah lewat budget, dan mulai lagi dari awal besok.',
          style: nunito(13.2, t.text2, w: FontWeight.w700, height: 1.45),
        ),
        const SizedBox(height: 16),
        if (d.badges.isEmpty)
          Text('Belum ada lencana yang tersedia.', style: nunito(14, t.text2, w: FontWeight.w700))
        else
          Wrap(spacing: 14, runSpacing: 14, children: [for (final b in d.badges) _badge(t, b)]),
      ]),
    );
  }

  Widget _badge(ChT t, ChBadge b) {
    final streak = b.type == 'streak_duration';
    final col = streak ? ChC.warn : ChC.green500;
    final edge = streak ? const Color(0xFFB87400) : ChC.green700;
    return Tooltip(
      message: b.desc,
      triggerMode: TooltipTriggerMode.tap,
      child: SizedBox(
        width: 82,
        child: Column(children: [
          b.earned
              ? Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: col,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 4))],
                  ),
                  child: Center(child: ChIcon(streak ? 'flame' : 'camera', size: 26, color: Colors.white)),
                )
              : SizedBox(
                  width: 52,
                  height: 52,
                  child: InsetBox(radius: 18, depth: 3, blur: 7, child: Center(child: ChIcon('lock', size: 22, color: t.text2))),
                ),
          const SizedBox(height: 6),
          Text(b.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: nunito(12.2, b.earned ? t.text : t.text2, w: FontWeight.w800, height: 1.2)),
        ]),
      ),
    );
  }
}
