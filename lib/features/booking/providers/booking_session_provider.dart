import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/onice_book_models.dart';

class BookingSessionNotifier extends Notifier<OniceBookSession> {
  @override
  OniceBookSession build() => const OniceBookSession();

  void setBranch(OniceBookBranch branch) {
    final changed = state.branch?.id != branch.id;
    state = state.copyWith(
      branch: branch,
      services: changed ? [] : state.services,
      clearStaff: changed,
      clearTime: changed,
    );
  }

  void setServices(List<OniceBookServiceLine> services) {
    state = state.copyWith(services: services, clearTime: true);
  }

  void removeService(String serviceId) {
    final id = serviceId.trim();
    if (id.isEmpty) return;
    final next =
        state.services.where((service) => service.id != id).toList(growable: false);
    state = state.copyWith(services: next, clearTime: true);
  }

  void appendServices({
    required OniceBookBranch branch,
    required List<OniceBookServiceLine> newLines,
  }) {
    final branchChanged = state.branch?.id != branch.id;
    if (branchChanged) {
      final seen = <String>{};
      final merged = <OniceBookServiceLine>[];
      for (final line in newLines) {
        if (seen.add(line.id)) merged.add(line);
      }
      state = state.copyWith(
        branch: branch,
        services: merged,
        clearStaff: true,
        clearTime: true,
      );
      return;
    }

    final seen = state.services.map((s) => s.id).toSet();
    final merged = [...state.services];
    for (final line in newLines) {
      if (seen.add(line.id)) merged.add(line);
    }
    state = state.copyWith(services: merged, clearTime: true);
  }

  void setStaff(OniceBookStaff? staff) {
    state = state.copyWith(
      staff: staff,
      clearStaff: staff == null,
      clearTime: true,
    );
  }

  void setTime(OniceBookTimeBook time) {
    state = state.copyWith(timeBook: time);
  }

  void setCustomer(OniceBookCustomer customer) {
    state = state.copyWith(customer: customer);
  }

  void setAnonymousToken(String token) {
    state = state.copyWith(anonymousAccessToken: token);
  }

  void setLastBooking({required String id, required String code}) {
    state = state.copyWith(lastBookingId: id, lastBookingCode: code);
  }

  void clear() {
    state = const OniceBookSession();
  }
}

final bookingSessionProvider =
    NotifierProvider<BookingSessionNotifier, OniceBookSession>(
  BookingSessionNotifier.new,
);
