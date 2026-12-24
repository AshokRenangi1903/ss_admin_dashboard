import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ss_admin_dashboard/core/response/api_response.dart';
import 'package:ss_admin_dashboard/core/routes/routes_name.dart';
import 'package:ss_admin_dashboard/features/dashboard/models/dashboard_analytics_model.dart';
import 'package:ss_admin_dashboard/features/dashboard/models/dashboard_menu.dart';
import 'package:ss_admin_dashboard/features/dashboard/repository/dashboard_analytics_repository.dart';

class DashboardController extends GetxController {
  final DashboardAnalyticsRepository _repository =
      DashboardAnalyticsRepository();

  // ---------------------------------------------------------------------------
  // NAVIGATION
  // ---------------------------------------------------------------------------

  final selectedMenuItem = DashboardMenu.dashboard.obs;

  // ---------------------------------------------------------------------------
  // ANALYTICS RESPONSE
  // ---------------------------------------------------------------------------

  final dashboardAnalyticsResponse =
      ApiResponse<DashboardAnalyticsModel>.loading().obs;

  // Prevents an older API request from overwriting newer filter results.
  int _requestVersion = 0;

  // ---------------------------------------------------------------------------
  // FILTERS
  // ---------------------------------------------------------------------------

  final selectedPeriod = '30d'.obs;
  final selectedRole = ''.obs;
  final selectedSubject = ''.obs;
  final selectedDifficulty = ''.obs;
  final selectedVerified = ''.obs;
  final selectedActive = ''.obs;
  final selectedPublished = ''.obs;
  final selectedPopular = ''.obs;

  // Custom date range
  final fromDate = Rxn<DateTime>();
  final toDate = Rxn<DateTime>();

  // ID filters
  final eraIdController = TextEditingController();
  final storyIdController = TextEditingController();
  final quizIdController = TextEditingController();

  // Export state
  final isExporting = false.obs;

  // ---------------------------------------------------------------------------
  // INITIALIZATION
  // ---------------------------------------------------------------------------

  @override
  void onInit() {
    super.onInit();

    syncMenuWithRoute();
    getDashboardAnalytics();
  }

  // ---------------------------------------------------------------------------
  // NAVIGATION METHODS
  // ---------------------------------------------------------------------------

  String routeForMenu(DashboardMenu menu) {
    switch (menu) {
      case DashboardMenu.dashboard:
        return RoutesName.dashboard;

      case DashboardMenu.eras:
        return RoutesName.eras;

      case DashboardMenu.stories:
        return RoutesName.stories;

      case DashboardMenu.quiz:
        return RoutesName.quiz;

      case DashboardMenu.settings:
        return RoutesName.settings;

      case DashboardMenu.testing:
        return RoutesName.testing;
    }
  }

  void selectMenuItem(DashboardMenu menuItem) {
    selectedMenuItem.value = menuItem;

    final targetRoute = routeForMenu(menuItem);

    if (Get.currentRoute != targetRoute) {
      Get.toNamed(targetRoute);
    }
  }

  void syncMenuWithRoute() {
    final currentRoute = Get.currentRoute;

    for (final menu in DashboardMenu.values) {
      if (routeForMenu(menu) == currentRoute) {
        selectedMenuItem.value = menu;
        return;
      }
    }

    selectedMenuItem.value = DashboardMenu.dashboard;
  }

  // ---------------------------------------------------------------------------
  // BUILD API FILTERS
  // ---------------------------------------------------------------------------

  Map<String, String> buildFilters() {
    final filters = <String, String>{};

    // Date filters
    if (selectedPeriod.value == 'custom') {
      if (fromDate.value != null) {
        filters['from'] = _dateString(fromDate.value!);
      }

      if (toDate.value != null) {
        filters['to'] = _dateString(toDate.value!);
      }
    } else {
      filters['period'] = selectedPeriod.value;
    }

    // Dropdown filters
    void add(String key, String value) {
      if (value.isNotEmpty) {
        filters[key] = value;
      }
    }

    add('role', selectedRole.value);
    add('subject', selectedSubject.value);
    add('difficulty', selectedDifficulty.value);
    add('verified', selectedVerified.value);
    add('active', selectedActive.value);
    add('published', selectedPublished.value);
    add('popular', selectedPopular.value);

    // ID filters
    add('eraId', eraIdController.text.trim());
    add('storyId', storyIdController.text.trim());
    add('quizId', quizIdController.text.trim());

    return filters;
  }

  // ---------------------------------------------------------------------------
  // DATE FORMATTING
  // ---------------------------------------------------------------------------

  String _dateString(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  // ---------------------------------------------------------------------------
  // CUSTOM DATE VALIDATION
  // ---------------------------------------------------------------------------

  bool _validateCustomDateRange() {
    if (selectedPeriod.value != 'custom') {
      return true;
    }

    if (fromDate.value == null || toDate.value == null) {
      Get.snackbar(
        'Select dates',
        'Please select both From date and To date.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.black87,
        margin: const EdgeInsets.all(12),
      );

      return false;
    }

    final from = DateUtils.dateOnly(fromDate.value!);
    final to = DateUtils.dateOnly(toDate.value!);

    if (from.isAfter(to)) {
      Get.snackbar(
        'Invalid date range',
        'From date cannot be later than To date.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.black87,
        margin: const EdgeInsets.all(12),
      );

      return false;
    }

    return true;
  }

  // ---------------------------------------------------------------------------
  // FETCH DASHBOARD ANALYTICS
  // ---------------------------------------------------------------------------

  Future<void> getDashboardAnalytics() async {
    // Validate dates before making the API request.
    if (!_validateCustomDateRange()) {
      return;
    }

    final currentRequest = ++_requestVersion;

    try {
      dashboardAnalyticsResponse.value = ApiResponse.loading();

      final filters = buildFilters();

      final result = await _repository.getDashboardAnalytics(filters: filters);

      // Ignore outdated API responses.
      if (currentRequest != _requestVersion) {
        return;
      }

      dashboardAnalyticsResponse.value = ApiResponse.completed(result);
    } catch (e) {
      // Ignore errors from outdated requests too.
      if (currentRequest != _requestVersion) {
        return;
      }

      dashboardAnalyticsResponse.value = ApiResponse.error(e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // RESET FILTERS
  // ---------------------------------------------------------------------------

  void resetFilters() {
    selectedPeriod.value = '30d';

    selectedRole.value = '';
    selectedSubject.value = '';
    selectedDifficulty.value = '';
    selectedVerified.value = '';
    selectedActive.value = '';
    selectedPublished.value = '';
    selectedPopular.value = '';

    fromDate.value = null;
    toDate.value = null;

    eraIdController.clear();
    storyIdController.clear();
    quizIdController.clear();

    getDashboardAnalytics();
  }

  // ---------------------------------------------------------------------------
  // DISPOSE
  // ---------------------------------------------------------------------------

  @override
  void onClose() {
    eraIdController.dispose();
    storyIdController.dispose();
    quizIdController.dispose();

    super.onClose();
  }
}
  