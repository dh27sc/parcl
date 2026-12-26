/// Layout thresholds. Decisions follow the window, not the device: a folded
/// Magic V is a phone (~350 dp wide), open it is a small tablet (~730–830 dp).
class ParclBreakpoints {
  ParclBreakpoints._();

  /// At or above this width the list and the detail sit side by side.
  static const double twoPane = 600;

  /// List pane width when the window has no hinge to split on.
  static const double listPaneMin = 300;
  static const double listPaneMax = 420;

  /// Reading width for a single column of content.
  static const double maxContentWidth = 720;
}
