import '../../core/utils/json_util.dart';

/// A page of results.
///
/// `next`/`previous` URLs returned by RAWG embed the API key, so we never use
/// or store them; pagination is driven by `page`/`pageSize`/`count`.
class RawgPage<T> {
  const RawgPage({
    required this.results,
    required this.count,
    this.page = 1,
    this.pageSize = 20,
  });

  factory RawgPage.from(
    JsonMap json,
    T Function(JsonMap item) build, {
    int page = 1,
    int pageSize = 20,
  }) => RawgPage<T>(
    results: Json.listOf(json['results'], build),
    count: Json.intValue(json['count']),
    page: page,
    pageSize: pageSize,
  );

  /// Wrap an already materialised list (empty pages, local-only sections).
  RawgPage.plain(List<T> items, {int pageSize = 20})
    : this(results: items, count: items.length, pageSize: pageSize);

  final List<T> results;
  final int count;
  final int page;
  final int pageSize;

  bool get isEmpty => results.isEmpty;
  bool get isNotEmpty => results.isNotEmpty;

  /// Upstream pagination must survive local filtering: an empty visible page
  /// can still have matching games on the next page.
  bool get hasMore => page * pageSize < count && page < maxPages;

  static const int maxPages = 60;

  int get totalPages => (count / pageSize).ceil().clamp(1, maxPages);

  RawgPage<R> map<R>(List<R> items) =>
      RawgPage<R>(results: items, count: count, page: page, pageSize: pageSize);

  /// Combined view of pages fetched so far (used by infinite lists).
  static RawgPage<T> merge<T>(List<RawgPage<T>> pages) {
    if (pages.isEmpty) return RawgPage<T>.plain(const []);
    final last = pages.last;
    final all = <T>[];
    for (final page in pages) {
      all.addAll(page.results);
    }
    return RawgPage<T>(
      results: all,
      count: last.count,
      page: last.page,
      pageSize: last.pageSize,
    );
  }
}
