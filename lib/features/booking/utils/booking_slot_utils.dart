import '../../branch/models/branch_detail_models.dart';

const kBookingSlotMinutes = 15;
const kBookingLeadMinutes = 15;

int apiDayOfWeekFromDate(DateTime date) => date.weekday % 7 + 1;

BranchWorkSchedule? scheduleForDate(
  List<BranchWorkSchedule> schedules,
  DateTime date,
) {
  final day = apiDayOfWeekFromDate(date);
  for (final s in schedules) {
    if (s.dayOfWeek == day) return s;
  }
  return null;
}

List<String> generateTimeSlots({
  required BranchWorkSchedule? schedule,
  required int totalDurationMinutes,
  required DateTime selectedDate,
  required DateTime now,
}) {
  if (schedule == null || schedule.isClosed) return [];
  final open = _parseHm(schedule.openTime);
  final close = _parseHm(schedule.closeTime);
  if (open == null || close == null) return [];

  final slots = <String>[];
  var cursor = open;
  final closeMinutes = close;
  while (cursor + totalDurationMinutes <= closeMinutes) {
    final slotStart = _formatHm(cursor);
    final slotDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      cursor ~/ 60,
      cursor % 60,
    );
    if (slotDateTime.isAfter(now.add(const Duration(minutes: kBookingLeadMinutes)))) {
      slots.add(slotStart);
    }
    cursor += kBookingSlotMinutes;
  }
  return slots;
}

int? _parseHm(String? value) {
  if (value == null || !value.contains(':')) return null;
  final parts = value.split(':');
  if (parts.length < 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  return h * 60 + m;
}

String _formatHm(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

String formatDateYmd(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
