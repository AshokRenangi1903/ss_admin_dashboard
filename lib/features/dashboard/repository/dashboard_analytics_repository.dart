import 'package:ss_admin_dashboard/core/network/base_api_services.dart';
import 'package:ss_admin_dashboard/core/network/network_api_services.dart';
import 'package:ss_admin_dashboard/core/constants/app_urls.dart';
import 'package:ss_admin_dashboard/features/dashboard/models/dashboard_analytics_model.dart';

class DashboardAnalyticsRepository {
  final BaseApiServices _api = NetworkApiServices();

  Future<DashboardAnalyticsModel> getDashboardAnalytics({
    Map<String, String> filters = const {},
  }) async {
    final uri = Uri.parse(
      AppUrls.getDashboardAnalytics,
    ).replace(queryParameters: filters.isEmpty ? null : filters);

    final response = await _api.getApi(uri.toString());

    return DashboardAnalyticsModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }
}
