import 'package:flutter/material.dart';

import '../theme/parcl_colors.dart';

extension ParclBuildContext on BuildContext {
  /// Quick access to PARCL semantic theme colors.
  ParclThemeColors get parclColors =>
      Theme.of(this).extension<ParclThemeColors>()!;
}
