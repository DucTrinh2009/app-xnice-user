import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

void showXNiceToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  final bottomInset = MediaQuery.paddingOf(context).bottom;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, maxLines: 2, overflow: TextOverflow.ellipsis),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.brandDark,
        duration: const Duration(milliseconds: 1700),
        margin: EdgeInsets.fromLTRB(16, 0, 16, 124 + bottomInset),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
}
