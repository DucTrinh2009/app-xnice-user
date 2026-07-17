import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../branch/models/branch_detail_models.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../models/onice_book_models.dart';
import '../providers/booking_session_provider.dart';
import '../utils/booking_slot_utils.dart';
import '../widgets/booking_step_scaffold.dart';

const _xniceCyan = Color(0xFF00B8D9);
const _xniceCyanSoft = Color(0xFFE6F9FC);

class BookingCalendarStepScreen extends ConsumerStatefulWidget {
  const BookingCalendarStepScreen({super.key});

  @override
  ConsumerState<BookingCalendarStepScreen> createState() =>
      _BookingCalendarStepScreenState();
}

class _BookingCalendarStepScreenState
    extends ConsumerState<BookingCalendarStepScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  String _selectedPeriod = 'morning';
  List<BranchWorkSchedule> _schedules = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final branch = ref.read(bookingSessionProvider).branch;
    if (branch == null) return;
    try {
      final api = await ref.read(branchApiServiceProvider.future);
      final info = await api.getBranchInfo(
        BranchInfoLookup.byId(id: branch.id),
      );
      if (mounted) {
        setState(() {
          _schedules = info.workSchedules;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<String> get _slots {
    final session = ref.read(bookingSessionProvider);
    final schedule = scheduleForDate(_schedules, _selectedDate);
    final allSlots = generateTimeSlots(
      schedule: schedule,
      totalDurationMinutes: session.totalDurationMinutes,
      selectedDate: _selectedDate,
      now: DateTime.now(),
    );
    return allSlots
        .where((slot) => _periodForSlot(slot) == _selectedPeriod)
        .toList();
  }

  String _periodForSlot(String slot) {
    final hour = int.tryParse(slot.split(':').first) ?? 0;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }

  void _continue() {
    final time = _selectedTime;
    if (time == null) return;
    ref
        .read(bookingSessionProvider.notifier)
        .setTime(
          OniceBookTimeBook(date: formatDateYmd(_selectedDate), hour: time),
        );
    context.go('/booking/info');
  }

  List<DateTime> get _dateOptions {
    final today = DateTime.now();
    final base = DateTime(today.year, today.month, today.day);
    return List.generate(14, (index) => base.add(Duration(days: index)));
  }

  String _weekdayLabel(DateTime date) {
    const labels = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    return labels[date.weekday % 7];
  }

  String _t(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('booking', key) ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final slots = _slots;
    return BookingStepScaffold(
      title: _t('steps.calendar'),
      step: 3,
      totalSteps: 4,
      nextEnabled: _selectedTime != null,
      onNext: _continue,
      child:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      scrollDirection: Axis.horizontal,
                      itemCount: _dateOptions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final date = _dateOptions[index];
                        final selected =
                            formatDateYmd(date) == formatDateYmd(_selectedDate);
                        return InkWell(
                          onTap:
                              () => setState(() {
                                _selectedDate = date;
                                _selectedTime = null;
                              }),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 58,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color:
                                  selected ? _xniceCyanSoft : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    selected
                                        ? _xniceCyan
                                        : AppColors.navy.withValues(alpha: 0.08),
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _weekdayLabel(date),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        selected
                                            ? AppColors.navy
                                            : AppColors.navy.withValues(
                                              alpha: 0.6,
                                            ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color:
                                        selected
                                            ? AppColors.navy
                                            : AppColors.navy.withValues(
                                              alpha: 0.85,
                                            ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ToggleButtons(
                      isSelected: [
                        _selectedPeriod == 'morning',
                        _selectedPeriod == 'afternoon',
                        _selectedPeriod == 'evening',
                      ],
                      borderRadius: BorderRadius.circular(16),
                      selectedColor: AppColors.navy,
                      fillColor: _xniceCyanSoft,
                      color: AppColors.navy.withValues(alpha: 0.72),
                      onPressed: (index) {
                        final next = switch (index) {
                          0 => 'morning',
                          1 => 'afternoon',
                          _ => 'evening',
                        };
                        setState(() {
                          _selectedPeriod = next;
                          _selectedTime = null;
                        });
                      },
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(_t('stepCalendar.period.morning')),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(_t('stepCalendar.period.afternoon')),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(_t('stepCalendar.period.evening')),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: _buildSlots(slots)),
                ],
              ),
    );
  }

  Widget _buildSlots(List<String> slots) {
    if (slots.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _t('stepCalendar.emptySlots'),
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.2,
      ),
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final slot = slots[index];
        final selected = _selectedTime == slot;
        return ChoiceChip(
          label: Text(slot),
          selected: selected,
          selectedColor: _xniceCyanSoft,
          checkmarkColor: _xniceCyan,
          side: BorderSide(
            color:
                selected ? _xniceCyan : AppColors.navy.withValues(alpha: 0.08),
          ),
          labelStyle: TextStyle(
            color: selected ? AppColors.navy : null,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
          onSelected: (_) => setState(() => _selectedTime = slot),
        );
      },
    );
  }
}
