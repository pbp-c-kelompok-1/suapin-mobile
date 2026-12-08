import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/avatar_meta.dart';
import 'ch_ui.dart';

/// Judul halaman + chip di sampingnya (.topbar). Chip otomatis pindah baris kalau sempit.
class ChTopBar extends StatelessWidget {
  final String title;
  final List<Widget> chips;
  const ChTopBar({super.key, required this.title, this.chips = const []});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Wrap(
        spacing: 14,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(title, style: fredoka(27, t.text, height: 1.15)),
          ...chips,
        ],
      ),
    );
  }
}

Widget streakChip(ChT t, int n) => ChChip(
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        ChIcon('flame', size: 20, color: ChC.warn, fill: ChC.warn),
        const SizedBox(width: 8),
        Text('$n hari', style: fredoka(15, t.streakText)),
      ]),
    );

Widget levelChip(ChT t, int lv) => ChChip(
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        ChIcon('leaf', size: 20, color: t.greenText),
        const SizedBox(width: 8),
        Text('Lv $lv', style: fredoka(15, t.greenText)),
      ]),
    );

/// Avatar maskot (140 SVG hasil ekspor dari avatar-data.js di web).
class ChAvatar extends StatelessWidget {
  final int id;
  final double size;
  const ChAvatar(this.id, {super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final safe = (id < 0 || id >= kAvatarTotal) ? 0 : id;
    return SvgPicture.asset('assets/avatars/av_$safe.svg', width: size, height: size);
  }
}

bool avIsSp(int id) => id >= 100;
int avLevelReq(int id) => avIsSp(id) ? kSpecials[id - 100].lv : kSpecies[id ~/ 10].lv;
String avName(int id) =>
    avIsSp(id) ? kSpecials[id - 100].n : '${kSpecies[id ~/ 10].n} ${kPaletteNames[id % 10]}';
bool avLocked(int id, int level) => level < avLevelReq(id);
String avTab(int id) => avIsSp(id) ? 'sp' : '${id ~/ 10}';
