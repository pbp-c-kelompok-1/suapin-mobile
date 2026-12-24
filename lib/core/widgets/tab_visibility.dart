import 'package:flutter/widgets.dart';

/// Menandai apakah subtree ini adalah tab yang sedang dilihat user.
///
/// Keenam halaman utama hidup di dalam satu IndexedStack, jadi semuanya tetap
/// ter-mount walau cuma satu yang kelihatan. Tanpa penanda ini, satu kali
/// notifyDataSync() membuat semua halaman yang ter-mount menarik datanya
/// masing-masing: satu ketukan tab berarti tujuh permintaan ke server, enam di
/// antaranya untuk layar yang tidak sedang dilihat siapa pun.
class TabVisibility extends InheritedWidget {
  final bool isActive;

  const TabVisibility({
    super.key,
    required this.isActive,
    required super.child,
  });

  /// Default true supaya halaman yang dipakai di luar IndexedStack (dibuka
  /// lewat push biasa) tetap menyegarkan datanya seperti sebelumnya.
  static bool of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<TabVisibility>();
    return scope?.isActive ?? true;
  }

  @override
  bool updateShouldNotify(TabVisibility oldWidget) =>
      oldWidget.isActive != isActive;
}
