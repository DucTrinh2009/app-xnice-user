import 'package:flutter/material.dart';

import 'app_colors.dart';

/// xNice brand gradients from the web spec.
const kOnNiceGradient = LinearGradient(
  begin: Alignment(-0.8, -1),
  end: Alignment(0.8, 1),
  colors: [AppColors.mint200, AppColors.brand, AppColors.brandDark],
  stops: [0.0, 0.55, 1.0],
);

const kOnNiceAccentGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.coral200, AppColors.coral],
  stops: [0.0, 1.0],
);

const kOnNiceSoftGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [AppColors.bg, AppColors.brandSoft],
  stops: [0.0, 1.0],
);

BoxDecoration onNiceGradientDecoration({BorderRadius? borderRadius}) {
  return BoxDecoration(gradient: kOnNiceGradient, borderRadius: borderRadius);
}
