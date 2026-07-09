class DebugConfig {
  static bool forceDashboardError = false;
  static bool forceTransactionNotFound = false;
  static bool forceServerErrorOnReport = false;

  static bool get anyEnabled =>
      forceDashboardError ||
      forceTransactionNotFound ||
      forceServerErrorOnReport;

  static void resetAll() {
    forceDashboardError = false;
    forceTransactionNotFound = false;
    forceServerErrorOnReport = false;
  }
}
