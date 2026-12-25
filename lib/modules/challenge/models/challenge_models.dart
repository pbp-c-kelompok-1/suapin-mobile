// Model data modul challenge. Bentuk JSON-nya sama dengan build_challenge_data()
// di web (challenge/services.py) + kunci "report" dari mobile_api.py.

int _i(dynamic v, [int d = 0]) => v is num ? v.toInt() : (int.tryParse('$v') ?? d);
int? _in(dynamic v) => v == null ? null : _i(v);
double _d(dynamic v, [double d = 0]) => v is num ? v.toDouble() : (double.tryParse('$v') ?? d);
String _s(dynamic v, [String d = '']) => v == null ? d : '$v';
bool _b(dynamic v) => v == true;
Map<String, dynamic> _m(dynamic v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
List<dynamic> _l(dynamic v) => v is List ? v : const [];

// ---------- format angka & tanggal (id-ID) ----------

String fmt1(num n) => n.toStringAsFixed(1).replaceAll('.', ',');
String fmt2(num n) => n.toStringAsFixed(2).replaceAll('.', ',');

String numId(num n) {
  final s = n.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0 && s[i - 1] != '-') buf.write('.');
    buf.write(s[i]);
  }
  return buf.toString();
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

DateTime? parseIso(String s) {
  try {
    return DateTime.parse(s.length >= 10 ? s.substring(0, 10) : s);
  } catch (_) {
    return null;
  }
}

/// "26–31 Okt 2026", "26 Okt – 1 Nov 2026", atau lintas tahun (formatRange di laporan.js).
String formatRange(String startIso, String endIso) {
  final a = parseIso(startIso), b = parseIso(endIso);
  if (a == null || b == null) return '';
  if (a.year == b.year && a.month == b.month) {
    return '${a.day}\u2013${b.day} ${_months[b.month - 1]} ${b.year}';
  }
  if (a.year == b.year) {
    return '${a.day} ${_months[a.month - 1]} \u2013 ${b.day} ${_months[b.month - 1]} ${b.year}';
  }
  return '${a.day} ${_months[a.month - 1]} ${a.year} \u2013 ${b.day} ${_months[b.month - 1]} ${b.year}';
}

/// "Sen, 26 Okt" untuk rincian harian.
String formatDayShort(String iso) {
  final d = parseIso(iso);
  if (d == null) return iso;
  return '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
}

String formatDateLong(String iso) {
  final d = parseIso(iso);
  if (d == null) return iso;
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

// ---------- misi ----------

class ChQuest {
  final String id, title, desc, why, tone, icon;
  final int goal, val, xp;
  final bool failed;
  bool claimed;

  ChQuest({
    required this.id,
    required this.title,
    required this.desc,
    required this.why,
    required this.tone,
    required this.icon,
    required this.goal,
    required this.val,
    required this.xp,
    required this.failed,
    required this.claimed,
  });

  factory ChQuest.fromJson(Map<String, dynamic> j) => ChQuest(
        id: _s(j['id']),
        title: _s(j['title']),
        desc: _s(j['desc']),
        why: _s(j['why']),
        tone: _s(j['tone'], 'green'),
        icon: _s(j['icon'], 'target'),
        goal: _i(j['goal'], 1),
        val: _i(j['val']),
        xp: _i(j['xp']),
        failed: _b(j['failed']),
        claimed: _b(j['claimed']),
      );

  bool get done => val >= goal;
  double get pct => goal == 0 ? 0 : (val / goal).clamp(0.0, 1.0).toDouble();
}

class ChUser {
  String name, username, bio;
  int avatar;
  ChUser({required this.name, required this.username, required this.bio, required this.avatar});
  factory ChUser.fromJson(Map<String, dynamic> j) => ChUser(
        name: _s(j['name']),
        username: _s(j['username']),
        bio: _s(j['bio']),
        avatar: _i(j['avatar']),
      );
}

class ChGame {
  int level, xp, cap, streak, freezes;
  String tier;
  ChGame({
    required this.level,
    required this.xp,
    required this.cap,
    required this.streak,
    required this.freezes,
    required this.tier,
  });
  factory ChGame.fromJson(Map<String, dynamic> j) => ChGame(
        level: _i(j['level'], 1),
        xp: _i(j['xp']),
        cap: _i(j['cap']),
        streak: _i(j['streak']),
        freezes: _i(j['freezes']),
        tier: _s(j['tier'], 'Pemula Sadar'),
      );
}

class ChWeekBar {
  final String d;
  final double v;
  final bool hasData, future, today;
  const ChWeekBar({
    required this.d,
    required this.v,
    required this.hasData,
    required this.future,
    required this.today,
  });
  factory ChWeekBar.fromJson(Map<String, dynamic> j) => ChWeekBar(
        d: _s(j['d']),
        v: _d(j['v']),
        hasData: _b(j['hasData']),
        future: _b(j['future']),
        today: _b(j['today']),
      );
}

// ---------- notifikasi ----------

class ChNotifAction {
  final String id, label, tone, url;
  const ChNotifAction({required this.id, required this.label, required this.tone, required this.url});
  factory ChNotifAction.fromJson(Map<String, dynamic> j) => ChNotifAction(
        id: _s(j['id']),
        label: _s(j['label']),
        tone: _s(j['tone'], 'ghost'),
        url: _s(j['url']),
      );
}

class ChNotif {
  final String id, type, ico, tone, link;
  String t, p, time;
  bool read, busy;
  List<ChNotifAction> actions;

  ChNotif({
    required this.id,
    required this.type,
    required this.ico,
    required this.tone,
    required this.t,
    required this.p,
    required this.time,
    required this.read,
    required this.link,
    required this.actions,
    this.busy = false,
  });

  factory ChNotif.fromJson(Map<String, dynamic> j) => ChNotif(
        id: _s(j['id']),
        type: _s(j['type']),
        ico: _s(j['ico'], 'bell'),
        tone: _s(j['tone'], 'teal'),
        t: _s(j['t']),
        p: _s(j['p']),
        time: _s(j['time']),
        read: _b(j['read']),
        link: _s(j['link']),
        actions: _l(j['actions']).map((e) => ChNotifAction.fromJson(_m(e))).toList(),
      );
}

// ---------- peringkat ----------

class ChRankRow {
  final int pos, avatar, scans;
  final bool isMe;
  final String name;
  final double kg, avg;
  const ChRankRow({
    required this.pos,
    required this.avatar,
    required this.scans,
    required this.isMe,
    required this.name,
    required this.kg,
    required this.avg,
  });
  factory ChRankRow.fromJson(Map<String, dynamic> j) => ChRankRow(
        pos: _i(j['pos']),
        avatar: _i(j['avatar']),
        scans: _i(j['scans']),
        isMe: _b(j['is_me']),
        name: _s(j['name']),
        kg: _d(j['kg']),
        avg: _d(j['avg']),
      );
}

class ChRankTab {
  final List<ChRankRow> items;
  final String? empty;
  final int need;
  const ChRankTab({required this.items, this.empty, this.need = 0});
  factory ChRankTab.fromJson(dynamic raw) {
    final j = _m(raw);
    final e = j['empty'];
    return ChRankTab(
      items: _l(j['items']).map((x) => ChRankRow.fromJson(_m(x))).toList(),
      empty: (e == null || e == false || '$e'.isEmpty) ? null : '$e',
      need: _i(j['need']),
    );
  }
}

class ChRankHist {
  final String weekStart, weekEnd, status;
  final int? position, campusPosition;
  final int total, campusTotal, scans;
  final double avg;
  const ChRankHist({
    required this.weekStart,
    required this.weekEnd,
    required this.status,
    required this.position,
    required this.campusPosition,
    required this.total,
    required this.campusTotal,
    required this.scans,
    required this.avg,
  });
  factory ChRankHist.fromJson(Map<String, dynamic> j) => ChRankHist(
        weekStart: _s(j['weekStart']),
        weekEnd: _s(j['weekEnd']),
        status: _s(j['status']),
        position: _in(j['position']),
        campusPosition: _in(j['campusPosition']),
        total: _i(j['total']),
        campusTotal: _i(j['campusTotal']),
        scans: _i(j['scans']),
        avg: _d(j['avg']),
      );
}

class ChWeeklyRanking {
  final String weekStart, weekEnd, tone, message, liveNotice;
  final int? position, campusPosition;
  final int totalUsers, campusTotal, scans, minScans, historyWeeks;
  final bool hasCampus;
  final double avg;
  final List<ChRankRow> top;
  final List<ChRankHist> history;

  const ChWeeklyRanking({
    required this.weekStart,
    required this.weekEnd,
    required this.tone,
    required this.message,
    required this.liveNotice,
    required this.position,
    required this.campusPosition,
    required this.totalUsers,
    required this.campusTotal,
    required this.scans,
    required this.minScans,
    required this.historyWeeks,
    required this.hasCampus,
    required this.avg,
    required this.top,
    required this.history,
  });

  factory ChWeeklyRanking.fromJson(Map<String, dynamic> j) => ChWeeklyRanking(
        weekStart: _s(j['weekStart']),
        weekEnd: _s(j['weekEnd']),
        tone: _s(j['tone']),
        message: _s(j['message']),
        liveNotice: _s(j['liveNotice']),
        position: _in(j['position']),
        campusPosition: _in(j['campusPosition']),
        totalUsers: _i(j['totalUsers']),
        campusTotal: _i(j['campusTotal']),
        scans: _i(j['scans']),
        minScans: _i(j['minScans'], 3),
        historyWeeks: _i(j['historyWeeks']),
        hasCampus: _b(j['hasCampus']),
        avg: _d(j['avg']),
        top: _l(j['top']).map((x) => ChRankRow.fromJson(_m(x))).toList(),
        history: _l(j['history']).map((x) => ChRankHist.fromJson(_m(x))).toList(),
      );
}

// ---------- laporan ----------

class ChProjection {
  final int kg, daysLogged, budgetYearKg, barMine, barBudget, gapKg, gapPercent;
  final double dailyAvgKg, budgetDayKg;
  final bool isOver, lowConfidence;
  const ChProjection({
    required this.kg,
    required this.daysLogged,
    required this.budgetYearKg,
    required this.barMine,
    required this.barBudget,
    required this.gapKg,
    required this.gapPercent,
    required this.dailyAvgKg,
    required this.budgetDayKg,
    required this.isOver,
    required this.lowConfidence,
  });
  factory ChProjection.fromJson(Map<String, dynamic> j) => ChProjection(
        kg: _i(j['kg']),
        daysLogged: _i(j['days_logged']),
        budgetYearKg: _i(j['budget_year_kg']),
        barMine: _i(j['bar_mine']),
        barBudget: _i(j['bar_budget']),
        gapKg: _i(j['gap_kg']),
        gapPercent: _i(j['gap_percent']),
        dailyAvgKg: _d(j['daily_avg_kg']),
        budgetDayKg: _d(j['budget_day_kg']),
        isOver: _b(j['is_over_budget']),
        lowConfidence: _b(j['low_confidence']),
      );
}

class ChHistDay {
  final String date;
  final bool hasData, overBudget;
  final double totalKg, budgetKg;
  final int scans;
  const ChHistDay({
    required this.date,
    required this.hasData,
    required this.overBudget,
    required this.totalKg,
    required this.budgetKg,
    required this.scans,
  });
  factory ChHistDay.fromJson(Map<String, dynamic> j) => ChHistDay(
        date: _s(j['date']),
        hasData: _b(j['has_data']),
        overBudget: _b(j['over_budget']),
        totalKg: _d(j['total_kg']),
        budgetKg: _d(j['budget_kg']),
        scans: _i(j['scans']),
      );
}

class ChHistWeek {
  final String start, end;
  final bool hasData;
  final double totalKg, avgDayKg;
  final int bar, daysLogged, scans, overDays;
  final int? deltaPercent, deltaAbs;
  final List<ChHistDay> days;
  const ChHistWeek({
    required this.start,
    required this.end,
    required this.hasData,
    required this.totalKg,
    required this.avgDayKg,
    required this.bar,
    required this.daysLogged,
    required this.scans,
    required this.overDays,
    required this.deltaPercent,
    required this.deltaAbs,
    required this.days,
  });
  factory ChHistWeek.fromJson(Map<String, dynamic> j) {
    final avgKg = j['avg_day_kg'] != null ? _d(j['avg_day_kg']) : _d(j['avg_day_g']) / 1000;
    return ChHistWeek(
      start: _s(j['start']),
      end: _s(j['end']),
      hasData: _b(j['has_data']),
      totalKg: _d(j['total_kg']),
      avgDayKg: avgKg,
      bar: _i(j['bar']),
      daysLogged: _i(j['days_logged']),
      scans: _i(j['scans']),
      overDays: _i(j['over_days']),
      deltaPercent: _in(j['delta_percent']),
      deltaAbs: _in(j['delta_abs']),
      days: _l(j['days']).map((x) => ChHistDay.fromJson(_m(x))).toList(),
    );
  }
}

class ChHistory {
  final List<ChHistWeek> weeks;
  final String joined;
  final int weeksWithData;
  final double? avgDayKg;
  final int? projectionKg;
  final ChHistWeek? best;
  const ChHistory({
    required this.weeks,
    required this.joined,
    required this.weeksWithData,
    required this.avgDayKg,
    required this.projectionKg,
    required this.best,
  });
  factory ChHistory.fromJson(Map<String, dynamic> j) => ChHistory(
        weeks: _l(j['weeks']).map((x) => ChHistWeek.fromJson(_m(x))).toList(),
        joined: _s(j['joined']),
        weeksWithData: _i(j['weeks_with_data']),
        avgDayKg: j['avg_day_kg'] == null ? null : _d(j['avg_day_kg']),
        projectionKg: _in(j['projection_kg']),
        best: j['best'] == null ? null : ChHistWeek.fromJson(_m(j['best'])),
      );
}

class ChReport {
  final String weekStart, weekEnd;
  final double thisWeekKg, prevWeekKg;
  final bool hasPrev;
  final int? deltaPercent, savingsKg, savingsTrees;
  final bool? isSaving;
  final ChProjection? projection;
  final ChHistory history;
  const ChReport({
    required this.weekStart,
    required this.weekEnd,
    required this.thisWeekKg,
    required this.prevWeekKg,
    required this.hasPrev,
    required this.deltaPercent,
    required this.savingsKg,
    required this.savingsTrees,
    required this.isSaving,
    required this.projection,
    required this.history,
  });
  factory ChReport.fromJson(Map<String, dynamic> j) => ChReport(
        weekStart: _s(j['week_start']),
        weekEnd: _s(j['week_end']),
        thisWeekKg: _d(j['this_week_kg']),
        prevWeekKg: _d(j['prev_week_kg']),
        hasPrev: _b(j['has_prev_week_data']),
        deltaPercent: _in(j['delta_percent']),
        savingsKg: _in(j['savings_kg']),
        savingsTrees: _in(j['savings_trees']),
        isSaving: j['is_saving'] == null ? null : _b(j['is_saving']),
        projection: j['projection'] == null ? null : ChProjection.fromJson(_m(j['projection'])),
        history: ChHistory.fromJson(_m(j['history'])),
      );
}

// ---------- profil ----------

class ChBadge {
  final String id, name, type, desc;
  final bool earned;
  const ChBadge({
    required this.id,
    required this.name,
    required this.type,
    required this.desc,
    required this.earned,
  });
  factory ChBadge.fromJson(Map<String, dynamic> j) => ChBadge(
        id: _s(j['id']),
        name: _s(j['name']),
        type: _s(j['type']),
        desc: _s(j['desc']),
        earned: _b(j['earned']),
      );
}

class ChStats {
  final int scans, recordStreak, badges, badgesTotal;
  final int? campusRank;
  double avoidedKg;
  ChStats({
    required this.scans,
    required this.recordStreak,
    required this.avoidedKg,
    required this.campusRank,
    required this.badges,
    required this.badgesTotal,
  });
  factory ChStats.fromJson(Map<String, dynamic> j) => ChStats(
        scans: _i(j['scans']),
        recordStreak: _i(j['recordStreak']),
        avoidedKg: _d(j['avoidedKg']),
        campusRank: _in(j['campusRank']),
        badges: _i(j['badges']),
        badgesTotal: _i(j['badgesTotal']),
      );
}

// ---------- gabungan ----------

class ChallengeData {
  ChUser user;
  ChGame game;
  double budgetUsedKg, budgetMaxKg;
  int scansToday, totalScans;
  List<ChQuest> quests;
  bool chestReady, chestClaimed, chestCanClaim;
  String chestMessage;
  List<ChWeekBar> weekly;
  bool hasWeekData;
  ChWeeklyRanking? weeklyRanking;
  Map<String, ChRankTab> rank;
  List<ChNotif> notifs;
  ChStats stats;
  List<ChBadge> badges;
  ChReport? report;

  ChallengeData({
    required this.user,
    required this.game,
    required this.budgetUsedKg,
    required this.budgetMaxKg,
    required this.scansToday,
    required this.totalScans,
    required this.quests,
    required this.chestReady,
    required this.chestClaimed,
    required this.chestCanClaim,
    required this.chestMessage,
    required this.weekly,
    required this.hasWeekData,
    required this.weeklyRanking,
    required this.rank,
    required this.notifs,
    required this.stats,
    required this.badges,
    required this.report,
  });

  factory ChallengeData.fromJson(Map<String, dynamic> j) {
    final budget = _m(j['budget']);
    final chest = _m(j['chest']);
    final rankRaw = _m(j['rank']);
    final wr = j['weeklyRanking'];
    return ChallengeData(
      user: ChUser.fromJson(_m(j['user'])),
      game: ChGame.fromJson(_m(j['game'])),
      budgetUsedKg: _d(budget['usedKg']),
      budgetMaxKg: _d(budget['maxKg'], 2),
      scansToday: _i(j['scansToday']),
      totalScans: _i(j['totalScans']),
      quests: _l(j['quests']).map((x) => ChQuest.fromJson(_m(x))).toList(),
      chestReady: _b(chest['ready']),
      chestClaimed: _b(chest['claimed']),
      chestCanClaim: chest.containsKey('canClaim') ? _b(chest['canClaim']) : true,
      chestMessage: _s(chest['message']),
      weekly: _l(j['weekly']).map((x) => ChWeekBar.fromJson(_m(x))).toList(),
      hasWeekData: _b(j['hasWeekData']),
      weeklyRanking: wr is Map ? ChWeeklyRanking.fromJson(_m(wr)) : null,
      rank: {
        'teman': ChRankTab.fromJson(rankRaw['teman']),
        'kampus': ChRankTab.fromJson(rankRaw['kampus']),
        'nasional': ChRankTab.fromJson(rankRaw['nasional']),
      },
      notifs: _l(j['notifs']).map((x) => ChNotif.fromJson(_m(x))).toList(),
      stats: ChStats.fromJson(_m(j['stats'])),
      badges: _l(j['badges']).map((x) => ChBadge.fromJson(_m(x))).toList(),
      report: j['report'] is Map ? ChReport.fromJson(_m(j['report'])) : null,
    );
  }

  int get questsDone => quests.where((q) => q.done).length;
  int get unread => notifs.where((n) => !n.read).length;
}
