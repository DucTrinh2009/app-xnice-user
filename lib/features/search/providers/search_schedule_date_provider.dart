import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../discovery/providers/discovery_providers.dart';

class SearchScheduleDateNotifier extends AsyncNotifier<DateTime?> {
  @override
  Future<DateTime?> build() async {
    final storage = await ref.watch(oniceSearchStorageProvider.future);
    return storage.readScheduleDate() ?? DateTime.now();
  }

  Future<void> setDate(DateTime date) async {
    final storage = await ref.read(oniceSearchStorageProvider.future);
    await storage.setScheduleDate(date);
    state = AsyncData(date);
  }

  Future<void> clearDate() async {
    final storage = await ref.read(oniceSearchStorageProvider.future);
    await storage.clearScheduleDate();
    state = const AsyncData(null);
  }
}

final searchScheduleDateProvider =
    AsyncNotifierProvider<SearchScheduleDateNotifier, DateTime?>(
      SearchScheduleDateNotifier.new,
    );

String formatSearchScheduleDateLabel(DateTime? date) {
  if (date == null) return 'Khi nào?';
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d/$m/${date.year}';
}
