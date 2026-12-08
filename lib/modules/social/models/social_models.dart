// Model Dart untuk JSON dari API Social (Django REST Framework).
//
// Setiap class punya factory `fromJson` yang mengubah Map hasil jsonDecode menjadi objek
// Dart yang type-safe. Nama field JSON mengikuti serializer di social/serializers.py (repo web).

/// Angka dari JSON bisa terbaca int (420) atau double (2.5), jadi diambil sebagai num dulu.
int? _int(dynamic value) => value == null ? null : (value as num).toInt();
double _double(dynamic value) => value == null ? 0.0 : (value as num).toDouble();

/// Ringkasan user: dipakai di daftar teman, permintaan, dan hasil pencarian.
class SocialUser {
  final int id;
  final String username;
  final String? campus; // singkatan kampus, contoh "UI"; null kalau belum memilih kampus

  const SocialUser({required this.id, required this.username, this.campus});

  factory SocialUser.fromJson(Map<String, dynamic> json) => SocialUser(
        id: json['id'] as int,
        username: json['username'] as String,
        campus: json['campus'] as String?,
      );
}

/// Satu baris leaderboard (LeaderboardRowSerializer).
class LeaderboardEntry {
  final int pos;
  final String username;
  final String? campus;
  final int scans;
  final int avgCo2; // rata-rata gram CO2 per scan (nilai yang dipakai untuk peringkat)
  final double totalKg;
  final bool isMe;
  final bool gap; // true -> tampilkan "⋯" di atas baris ini (barisku jauh di bawah 50 besar)

  const LeaderboardEntry({
    required this.pos,
    required this.username,
    required this.campus,
    required this.scans,
    required this.avgCo2,
    required this.totalKg,
    required this.isMe,
    required this.gap,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) => LeaderboardEntry(
        pos: json['pos'] as int,
        username: json['username'] as String,
        campus: json['campus'] as String?,
        scans: json['scans'] as int,
        avgCo2: _int(json['avg_co2']) ?? 0,
        totalKg: _double(json['total_kg']),
        isMe: json['is_me'] as bool? ?? false,
        gap: json['gap'] as bool? ?? false,
      );
}

/// Seluruh respons GET /social/api/leaderboard/.
class LeaderboardData {
  final String tab;
  final int minScans;
  final int myScans;
  final int scansNeeded;
  final String reason; // '' | 'login' | 'campus' | 'no_friends'
  final List<LeaderboardEntry> results;

  const LeaderboardData({
    required this.tab,
    required this.minScans,
    required this.myScans,
    required this.scansNeeded,
    required this.reason,
    required this.results,
  });

  factory LeaderboardData.fromJson(Map<String, dynamic> json) => LeaderboardData(
        tab: json['tab'] as String,
        minScans: json['min_scans'] as int,
        myScans: json['my_scans'] as int,
        scansNeeded: json['scans_needed'] as int,
        reason: json['reason'] as String? ?? '',
        results: (json['results'] as List)
            .map((row) => LeaderboardEntry.fromJson(row as Map<String, dynamic>))
            .toList(),
      );
}

/// Data kampus (UniversitySerializer), dipakai untuk pilihan kampus.
class University {
  final int id;
  final String name;
  final String shortName;
  final String city;

  const University({required this.id, required this.name, required this.shortName, required this.city});

  factory University.fromJson(Map<String, dynamic> json) => University(
        id: json['id'] as int,
        name: json['name'] as String,
        shortName: json['short_name'] as String,
        city: json['city'] as String? ?? '',
      );
}

/// Satu kampus di Campus War (CampusRankSerializer).
class CampusRank {
  final int id;
  final String name;
  final String shortName;
  final int? pos; // null -> belum masuk peringkat (scan kampus masih kurang)
  final int? avgCo2;
  final int scans;
  final int activeMembers;
  final int memberCount;
  final double totalKg;

  const CampusRank({
    required this.id,
    required this.name,
    required this.shortName,
    required this.pos,
    required this.avgCo2,
    required this.scans,
    required this.activeMembers,
    required this.memberCount,
    required this.totalKg,
  });

  factory CampusRank.fromJson(Map<String, dynamic> json) => CampusRank(
        id: json['id'] as int,
        name: json['name'] as String,
        shortName: json['short_name'] as String,
        pos: _int(json['pos']),
        avgCo2: _int(json['avg_co2']),
        scans: _int(json['scans']) ?? 0,
        activeMembers: _int(json['active_members']) ?? 0,
        memberCount: _int(json['member_count']) ?? 0,
        totalKg: _double(json['total_kg']),
      );
}

/// Seluruh respons GET /social/api/campus-war/.
class CampusWarData {
  final String periodStart;
  final int minScans;
  final University? myCampus;
  final List<CampusRank> results;

  const CampusWarData({
    required this.periodStart,
    required this.minScans,
    required this.myCampus,
    required this.results,
  });

  factory CampusWarData.fromJson(Map<String, dynamic> json) => CampusWarData(
        periodStart: json['period_start'] as String,
        minScans: json['min_scans'] as int,
        myCampus: json['my_campus'] == null
            ? null
            : University.fromJson(json['my_campus'] as Map<String, dynamic>),
        results: (json['results'] as List)
            .map((row) => CampusRank.fromJson(row as Map<String, dynamic>))
            .toList(),
      );
}

/// Satu teman (FriendRowSerializer).
class FriendItem {
  final SocialUser user;
  final int xp;
  final int friendshipId; // dipakai untuk tombol "Hapus teman"

  const FriendItem({required this.user, required this.xp, required this.friendshipId});

  factory FriendItem.fromJson(Map<String, dynamic> json) => FriendItem(
        user: SocialUser.fromJson(json['user'] as Map<String, dynamic>),
        xp: _int(json['xp']) ?? 0,
        friendshipId: json['friendship_id'] as int,
      );
}

/// Permintaan teman yang masih menunggu (PendingRequestSerializer).
class PendingRequest {
  final int id; // id Friendship -> dipakai untuk terima / tolak / batal
  final SocialUser user; // "orang satunya"
  final String createdAgo; // contoh "2 jam lalu"

  const PendingRequest({required this.id, required this.user, this.createdAgo = ''});

  factory PendingRequest.fromJson(Map<String, dynamic> json) => PendingRequest(
        id: json['id'] as int,
        user: SocialUser.fromJson(json['user'] as Map<String, dynamic>),
        createdAgo: json['created_ago'] as String? ?? '',
      );
}

/// Hasil pencarian user (SearchResultSerializer).
class SearchResult {
  final SocialUser user;
  final String status; // 'none' | 'friends' | 'sent' | 'received'
  final int? friendshipId;

  const SearchResult({required this.user, required this.status, required this.friendshipId});

  factory SearchResult.fromJson(Map<String, dynamic> json) => SearchResult(
        user: SocialUser.fromJson(json['user'] as Map<String, dynamic>),
        status: json['status'] as String,
        friendshipId: json['friendship_id'] as int?,
      );
}

/// Seluruh respons GET /social/api/friends/.
class FriendsData {
  final List<FriendItem> friends;
  final List<PendingRequest> incoming;
  final List<PendingRequest> outgoing;
  final List<SearchResult> results;

  const FriendsData({
    required this.friends,
    required this.incoming,
    required this.outgoing,
    required this.results,
  });

  factory FriendsData.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) =>
        (json[key] as List).map((row) => parse(row as Map<String, dynamic>)).toList();
    return FriendsData(
      friends: list('friends', FriendItem.fromJson),
      incoming: list('incoming', PendingRequest.fromJson),
      outgoing: list('outgoing', PendingRequest.fromJson),
      results: list('results', SearchResult.fromJson),
    );
  }
}

/// Balasan aksi POST: {"ok": true/false, "message": "..."}.
class ActionResult {
  final bool ok;
  final String message;

  const ActionResult(this.ok, this.message);
}

// ---------------------------------------------------------------------------
// Community (peta kantin)
// ---------------------------------------------------------------------------

/// Satu pin kantin di peta (CanteenPinSerializer).
class CanteenPin {
  final int id;
  final String name;
  final String faculty;
  final double lat;
  final double lng;
  final int postCount;
  final int? avgCo2; // null -> belum ada foto
  final String status; // green / yellow / red / none

  const CanteenPin({
    required this.id,
    required this.name,
    required this.faculty,
    required this.lat,
    required this.lng,
    required this.postCount,
    required this.avgCo2,
    required this.status,
  });

  factory CanteenPin.fromJson(Map<String, dynamic> json) => CanteenPin(
        id: json['id'] as int,
        name: json['name'] as String,
        faculty: json['faculty'] as String? ?? '',
        lat: _double(json['lat']),
        lng: _double(json['lng']),
        postCount: _int(json['post_count']) ?? 0,
        avgCo2: _int(json['avg_co2']),
        status: json['status'] as String? ?? 'none',
      );
}

/// Respons GET /social/api/community/canteens/.
class CommunityMapData {
  final String range;
  final List<String> faculties;
  final List<CanteenPin> canteens;

  const CommunityMapData({required this.range, required this.faculties, required this.canteens});

  factory CommunityMapData.fromJson(Map<String, dynamic> json) => CommunityMapData(
        range: json['range'] as String? ?? 'all',
        faculties: (json['faculties'] as List).map((f) => f.toString()).toList(),
        canteens: (json['canteens'] as List)
            .map((row) => CanteenPin.fromJson(row as Map<String, dynamic>))
            .toList(),
      );
}

/// Satu foto makanan di panel kantin (CommunityPostSerializer).
class CommunityPost {
  final int id;
  final String photoUrl;
  final String foodName;
  final int? price;
  final int co2;
  final String status;
  final String username;
  final String timeAgo;
  final bool isMine; // true -> tampilkan tombol hapus

  const CommunityPost({
    required this.id,
    required this.photoUrl,
    required this.foodName,
    required this.price,
    required this.co2,
    required this.status,
    required this.username,
    required this.timeAgo,
    required this.isMine,
  });

  factory CommunityPost.fromJson(Map<String, dynamic> json) => CommunityPost(
        id: json['id'] as int,
        photoUrl: json['photo_url'] as String? ?? '',
        foodName: json['food_name'] as String? ?? '',
        price: _int(json['price']),
        co2: _int(json['co2']) ?? 0,
        status: json['status'] as String? ?? 'none',
        username: json['username'] as String? ?? '',
        timeAgo: json['time_ago'] as String? ?? '',
        isMine: json['is_mine'] as bool? ?? false,
      );
}

/// Respons `GET /social/api/community/canteens/<id>/posts/` (satu halaman).
class CanteenPostsPage {
  final int canteenId;
  final String canteenName;
  final String faculty;
  final int postCount;
  final int? avgCo2;
  final int? avgPrice;
  final List<CommunityPost> posts;
  final int page;
  final bool hasMore;

  const CanteenPostsPage({
    required this.canteenId,
    required this.canteenName,
    required this.faculty,
    required this.postCount,
    required this.avgCo2,
    required this.avgPrice,
    required this.posts,
    required this.page,
    required this.hasMore,
  });

  factory CanteenPostsPage.fromJson(Map<String, dynamic> json) {
    final canteen = json['canteen'] as Map<String, dynamic>;
    final summary = json['summary'] as Map<String, dynamic>;
    return CanteenPostsPage(
      canteenId: canteen['id'] as int,
      canteenName: canteen['name'] as String,
      faculty: canteen['faculty'] as String? ?? '',
      postCount: _int(summary['post_count']) ?? 0,
      avgCo2: _int(summary['avg_co2']),
      avgPrice: _int(summary['avg_price']),
      posts: (json['posts'] as List)
          .map((row) => CommunityPost.fromJson(row as Map<String, dynamic>))
          .toList(),
      page: _int(json['page']) ?? 1,
      hasMore: json['has_more'] as bool? ?? false,
    );
  }
}

/// Satu kantin kandidat di hasil "kantin terdekat".
class NearbyCanteen {
  final int id;
  final String name;
  final String faculty;
  final int distanceM;

  const NearbyCanteen({required this.id, required this.name, required this.faculty, required this.distanceM});

  factory NearbyCanteen.fromJson(Map<String, dynamic> json) => NearbyCanteen(
        id: json['id'] as int,
        name: json['name'] as String,
        faculty: json['faculty'] as String? ?? '',
        distanceM: _int(json['distance_m']) ?? 0,
      );
}

/// Respons POST /social/api/community/nearest/.
class NearestResult {
  final int? recommended; // id kantin yang disarankan, atau null
  final String reason; // '' | no_canteen | inaccurate | far | ambiguous
  final List<NearbyCanteen> candidates;

  const NearestResult({required this.recommended, required this.reason, required this.candidates});

  factory NearestResult.fromJson(Map<String, dynamic> json) => NearestResult(
        recommended: _int(json['recommended']),
        reason: json['reason'] as String? ?? '',
        candidates: (json['candidates'] as List? ?? [])
            .map((row) => NearbyCanteen.fromJson(row as Map<String, dynamic>))
            .toList(),
      );

  /// Kalimat penjelasan, sama dengan teks di form "Bagikan ke Community" versi web.
  String describe() {
    final names = candidates.take(2).map((c) => '${c.name} (${c.distanceM} m)').join(' dan ');
    if (recommended != null && candidates.isNotEmpty) {
      return 'Kamu sepertinya di ${candidates.first.name} (${candidates.first.distanceM} m). Ganti kalau salah.';
    }
    switch (reason) {
      case 'ambiguous':
        return 'Kamu dekat $names. Pilih salah satu.';
      case 'far':
        return 'Kamu sepertinya tidak di kantin. Pilih kantin atau "Lokasi lain".';
      case 'inaccurate':
        return 'Lokasi kurang akurat. Pilih kantin secara manual.';
      case 'no_canteen':
        return 'Belum ada kantin aktif. Pilih "Lokasi lain".';
      default:
        return '';
    }
  }
}

/// Log scan milik user yang bisa dibagikan (ShareableLogSerializer).
class ShareableLog {
  final int id;
  final String name;
  final double co2Grams;
  final String timeAgo;
  final bool shared; // true -> sudah pernah dibagikan, tidak bisa dipilih lagi

  const ShareableLog({
    required this.id,
    required this.name,
    required this.co2Grams,
    required this.timeAgo,
    required this.shared,
  });

  factory ShareableLog.fromJson(Map<String, dynamic> json) => ShareableLog(
        id: json['id'] as int,
        name: json['name'] as String? ?? 'Makanan',
        co2Grams: _double(json['co2_grams']),
        timeAgo: json['time_ago'] as String? ?? '',
        shared: json['shared'] as bool? ?? false,
      );
}
