import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Giữ action booking hiện tại của màn đang đứng.
/// - shop_detail set _openBooking (mở ShopAppointmentSheet)
/// - product_detail set _startBooking (điều hướng sang shop + preselect)
/// - Khi rời màn: clear nếu action identity khớp (tránh xoá nhầm màn khác)
/// - null → fallback /booking/service
final currentBookingActionProvider = StateProvider<VoidCallback?>((ref) => null);
