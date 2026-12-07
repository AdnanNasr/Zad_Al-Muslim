import 'dart:convert';

class RamadanFeatures {
  const RamadanFeatures({this.enabled = false, bool lastTen = false})
    : lastTenEnabled = enabled && lastTen;
  final bool enabled;
  final bool lastTenEnabled;
}

DateTime localDay(DateTime d) => DateTime(d.year, d.month, d.day);

class ReadingPlan {
  ReadingPlan({
    required this.nextPage,
    required this.endDate,
    this.portionDay,
    this.portionEnd,
  });
  final DateTime? portionDay;
  final int? portionEnd;
  final int nextPage;
  final DateTime endDate;
  bool get complete => nextPage > 604;
  int daysLeft(DateTime now) =>
      (endDate.difference(DateTime.utc(now.year, now.month, now.day)).inDays +
              1)
          .clamp(1, 366);
  int dailyPages(DateTime now) =>
      complete ? 0 : (target(now) - nextPage + 1).clamp(0, 604);
  int target(DateTime now) {
    final day = DateTime.utc(now.year, now.month, now.day);
    if (portionDay == day && portionEnd != null) return portionEnd!;
    return (nextPage + ((605 - nextPage) / daysLeft(now)).ceil() - 1).clamp(
      1,
      604,
    );
  }

  List<(DateTime, int, int)> schedule(DateTime now) {
    final result = <(DateTime, int, int)>[];
    var page = nextPage;
    final count = daysLeft(now);
    for (var index = 0; index < count && page <= 604; index++) {
      final end = index == 0
          ? target(now)
          : (page + ((605 - page) / (count - index)).ceil() - 1).clamp(1, 604);
      if (end < page) continue;
      result.add((DateTime(now.year, now.month, now.day + index), page, end));
      page = end + 1;
    }
    return result;
  }

  ReadingPlan recordThrough(int page, DateTime now) {
    if (page < nextPage || page > 604) throw ArgumentError.value(page);
    return ReadingPlan(
      nextPage: page + 1,
      endDate: endDate,
      portionDay: DateTime.utc(now.year, now.month, now.day),
      portionEnd: target(now),
    );
  }

  ReadingPlan redistribute(DateTime now, int days) =>
      ReadingPlan.create(nextPage.clamp(1, 604), days, now);
  factory ReadingPlan.create(int start, int days, DateTime now) {
    if (start < 1 || start > 604 || days < 1 || days > 366) {
      throw ArgumentError('Invalid plan');
    }
    return ReadingPlan(
      nextPage: start,
      endDate: DateTime.utc(now.year, now.month, now.day + days - 1),
    );
  }
  String encode() => jsonEncode({
    'page': nextPage,
    'end': endDate.toIso8601String(),
    'portionDay': portionDay?.toIso8601String(),
    'portionEnd': portionEnd,
  });
  static ReadingPlan? decode(String? value) {
    try {
      final map = jsonDecode(value!) as Map<String, dynamic>;
      final page = map['page'] as int;
      if (page < 1 || page > 605) return null;
      return ReadingPlan(
        nextPage: page,
        endDate: DateTime.parse(map['end'] as String).toUtc(),
        portionDay: DateTime.tryParse(
          map['portionDay'] as String? ?? '',
        )?.toUtc(),
        portionEnd: map['portionEnd'] as int?,
      );
    } catch (_) {
      return null;
    }
  }
}

class RamadanDay {
  const RamadanDay(this.date, this.fajr, this.maghrib);
  final DateTime date;
  final DateTime? fajr;
  final DateTime? maghrib;
}

DateTime? ramadanTarget(DateTime now, RamadanDay today, RamadanDay? tomorrow) {
  final maghrib = today.maghrib;
  if (maghrib == null || localDay(today.date) != localDay(now)) return null;
  return now.isBefore(maghrib) ? maghrib : tomorrow?.fajr;
}
