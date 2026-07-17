import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_dependencies.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../booking/services/booking_api_service.dart';
import '../../booking/models/onice_book_models.dart';
import '../../profile/services/customer_api_service.dart';

final bookingApiServiceProvider = FutureProvider<BookingApiService>((
  ref,
) async {
  final client = await ref.watch(apiClientProvider.future);
  return BookingApiService(client.dio);
});

final customerApiServiceProvider = FutureProvider<CustomerApiService>((
  ref,
) async {
  final client = await ref.watch(apiClientProvider.future);
  final storage = ref.watch(customerSessionStorageProvider);
  return CustomerApiService(dio: client.dio, sessionStorage: storage);
});

final customerProfileProvider = FutureProvider.autoDispose<CustomerProfile?>((
  ref,
) async {
  final auth = ref.watch(authProvider);
  final session = auth.session;
  if (session == null || session.isExpired) return null;
  try {
    final api = await ref.watch(customerApiServiceProvider.future);
    return await api.getProfile();
  } catch (_) {
    return null;
  }
});

final customerUpcomingBookingsProvider =
    FutureProvider.autoDispose<List<CustomerBookingListItem>>((ref) async {
      final auth = ref.watch(authProvider);
      final session = auth.session;
      final customerId = session?.user.profileId;
      if (session == null ||
          session.isExpired ||
          customerId == null ||
          customerId.isEmpty) {
        return const [];
      }
      try {
        final api = await ref.watch(customerApiServiceProvider.future);
        return await api.listBookings(
          customerId: customerId,
          scope: 'upcoming',
        );
      } catch (_) {
        return const [];
      }
    });

final customerHistoryBookingsProvider =
    FutureProvider.autoDispose<List<CustomerBookingListItem>>((ref) async {
      final auth = ref.watch(authProvider);
      final session = auth.session;
      final customerId = session?.user.profileId;
      if (session == null ||
          session.isExpired ||
          customerId == null ||
          customerId.isEmpty) {
        return const [];
      }
      try {
        final api = await ref.watch(customerApiServiceProvider.future);
        return await api.listBookings(customerId: customerId, scope: 'history');
      } catch (_) {
        return const [];
      }
    });
