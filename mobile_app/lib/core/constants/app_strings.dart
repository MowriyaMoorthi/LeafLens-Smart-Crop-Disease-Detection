/// UI string constants for LeafLens.
///
/// Covers empty states, error messages, section labels, and button text
/// for all new Phase-1 features (Farms, Notifications, Reports).
class AppStrings {
  AppStrings._();

  // ----------------------------------------------------------
  // Generic
  // ----------------------------------------------------------

  static const String retry = 'Retry';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String edit = 'Edit';
  static const String delete = 'Delete';
  static const String add = 'Add';
  static const String close = 'Close';
  static const String loading = 'Loading…';
  static const String somethingWentWrong =
      'Something went wrong. Please try again.';
  static const String noInternetConnection =
      'No internet connection. Please check your network.';
  static const String sessionExpired =
      'Your session has expired. Please log in again.';

  // ----------------------------------------------------------
  // Farm Management
  // ----------------------------------------------------------

  static const String farmsTitle = 'My Farms';
  static const String farmsEmptyTitle = 'No Farms Yet';
  static const String farmsEmptySubtitle =
      'Add your first farm to start tracking crop health.';
  static const String addFarm = 'Add Farm';
  static const String editFarm = 'Edit Farm';
  static const String farmDetails = 'Farm Details';
  static const String farmName = 'Farm Name';
  static const String farmLocation = 'Location';
  static const String farmArea = 'Area (hectares)';
  static const String farmCropType = 'Crop Type';
  static const String farmDescription = 'Description (optional)';
  static const String farmSoilType = 'Soil Type (optional)';
  static const String farmIrrigationType = 'Irrigation Type (optional)';
  static const String farmPlantingDate = 'Planting Date (optional)';
  static const String farmHarvestDate = 'Expected Harvest Date (optional)';
  static const String farmNameRequired = 'Farm name is required.';
  static const String farmLocationRequired = 'Location is required.';
  static const String farmAreaRequired = 'Area is required.';
  static const String farmAreaInvalid = 'Please enter a valid area > 0.';
  static const String farmCropTypeRequired = 'Crop type is required.';
  static const String deleteFarmTitle = 'Delete Farm?';
  static const String deleteFarmMessage =
      'This will permanently delete this farm and all its data. This cannot be undone.';
  static const String farmDeletedSuccess = 'Farm deleted successfully.';
  static const String farmSavedSuccess = 'Farm saved successfully.';
  static const String farmLoadError = 'Failed to load farms.';

  // ----------------------------------------------------------
  // Notification Center
  // ----------------------------------------------------------

  static const String notificationsTitle = 'Notifications';
  static const String notificationsEmptyTitle = 'All Clear!';
  static const String notificationsEmptySubtitle =
      'You have no notifications at this time.';
  static const String markAllRead = 'Mark All as Read';
  static const String notificationLoadError = 'Failed to load notifications.';
  static const String notificationMarkReadError =
      'Failed to mark notification as read.';

  // ----------------------------------------------------------
  // Reports
  // ----------------------------------------------------------

  static const String reportsTitle = 'Crop Reports';
  static const String reportsEmptyTitle = 'No Diagnoses Yet';
  static const String reportsEmptySubtitle =
      'Diagnose a crop disease first to generate reports.';
  static const String generateReport = 'Generate PDF Report';
  static const String generatingReport = 'Generating report…';
  static const String reportGeneratedSuccess =
      'Report generated and ready to share.';
  static const String reportLoadError = 'Failed to load diagnosis history.';
  static const String selectDiagnosisHint =
      'Select a diagnosis below to generate a report.';
}
