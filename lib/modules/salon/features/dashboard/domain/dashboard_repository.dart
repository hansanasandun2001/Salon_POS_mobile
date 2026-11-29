import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';

abstract class DashboardRepository {
  /// Loads the summary (required) and the charts the user may see.
  /// A failing chart never fails the whole screen.
  Future<DashboardData> load(DashboardPeriod period, DashboardAccess access);
}
