import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ss_admin_dashboard/core/response/status.dart';
import 'package:ss_admin_dashboard/features/dashboard/controllers/dashboard_controller.dart';
import 'package:ss_admin_dashboard/features/dashboard/models/dashboard_analytics_model.dart';
import 'package:ss_admin_dashboard/features/dashboard/services/analytics_pdf_service.dart';
import 'package:ss_admin_dashboard/features/dashboard/widgets/analytics_charts.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _ink = Color(0xFF172235);
  static const _muted = Color(0xFF687386);
  static const _blue = Color(0xFF3867D6);
  static const _border = Color(0xFFE9EDF3);
  static const _background = Color(0xFFF6F8FB);

  @override
  Widget build(BuildContext context) {
    final c = Get.find<DashboardController>();

    return Container(
      color: _background,
      child: Obx(() {
        final response = c.dashboardAnalyticsResponse.value;
        final data = response.data;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(c, data),
              const SizedBox(height: 20),
              _filters(context, c),
              const SizedBox(height: 22),
              if (response.status == Status.loading && data == null)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(64),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (response.status == Status.error && data == null)
                _error(response.message ?? 'Unable to load analytics', c)
              else if (data != null) ...[
                if (response.status == Status.loading)
                  const LinearProgressIndicator(minHeight: 2),
                _content(data),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _header(
    DashboardController c,
    DashboardAnalyticsModel? data,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 600;

      const title = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Analytics overview',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Understand platform growth, reading behaviour and student performance.',
            style: TextStyle(fontSize: 12, color: _muted),
          ),
        ],
      );

      final actions = Wrap(
        spacing: 9,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: c.getDashboardAnalytics,
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: const Text('Refresh'),
          ),
          Obx(
            () => FilledButton.icon(
              onPressed: data == null || c.isExporting.value
                  ? null
                  : () async {
                      c.isExporting.value = true;
                      try {
                        await AnalyticsPdfService.download(
                          data,
                          filters: c.buildFilters(),
                        );
                      } catch (e) {
                        Get.snackbar(
                          'PDF export failed',
                          e.toString(),
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      } finally {
                        c.isExporting.value = false;
                      }
                    },
              icon: c.isExporting.value
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined, size: 17),
              label: Text(
                c.isExporting.value ? 'Preparing...' : 'Download PDF',
              ),
            ),
          ),
        ],
      );

      return compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, const SizedBox(height: 14), actions],
            )
          : Row(
              children: [
                const Expanded(child: title),
                actions,
              ],
            );
    },
  );

  Widget _filters(BuildContext context, DashboardController c) => _surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.tune_rounded, color: _blue, size: 19),
            const SizedBox(width: 9),
            const Expanded(
              child: Text(
                'Filters',
                style: TextStyle(fontWeight: FontWeight.w800, color: _ink),
              ),
            ),
            TextButton(
              onPressed: c.resetFilters,
              child: const Text('Reset all'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 1000
                ? 4
                : constraints.maxWidth > 600
                ? 2
                : 1;
            final width = (constraints.maxWidth - (columns - 1) * 10) / columns;

            Widget field(
              String label,
              String value,
              Map<String, String> options,
              ValueChanged<String> onChanged,
            ) => SizedBox(
              width: width,
              child: DropdownButtonFormField<String>(
                value: value,
                isExpanded: true,
                decoration: _decoration(label),
                items: options.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(
                          e.value,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) onChanged(v);
                },
              ),
            );

            return Wrap(
              spacing: 10,
              runSpacing: 12,
              children: [
                field('Date range', c.selectedPeriod.value, {
                  'today': 'Today',
                  '7d': 'Last 7 days',
                  '30d': 'Last 30 days',
                  '90d': 'Last 90 days',
                  'year': 'This year',
                  'all': 'All time',
                  'custom': 'Custom range',
                }, (v) => c.selectedPeriod.value = v),
                field('User role', c.selectedRole.value, {
                  '': 'All roles',
                  'STUDENT': 'Student',
                  'PREMIUM_STUDENT': 'Premium student',
                  'ADMIN': 'Admin',
                  'EDITOR': 'Editor',
                }, (v) => c.selectedRole.value = v),
                field('Subject', c.selectedSubject.value, {
                  '': 'All subjects',
                  'PHYSICS': 'Physics',
                  'CHEMISTRY': 'Chemistry',
                  'BIOLOGY': 'Biology',
                  'MEDICINE': 'Medicine',
                  'ASTRONOMY_SPACE': 'Astronomy & Space',
                  'EARTH_ENVIRONMENT': 'Earth & Environment',
                  'MATHEMATICS': 'Mathematics',
                  'COMPUTER_SCIENCE': 'Computer Science',
                  'MATERIALS_TECHNOLOGY': 'Materials & Technology',
                }, (v) => c.selectedSubject.value = v),
                field('Difficulty', c.selectedDifficulty.value, {
                  '': 'All difficulties',
                  'EASY': 'Easy',
                  'MODERATE': 'Moderate',
                  'ADVANCED': 'Advanced',
                }, (v) => c.selectedDifficulty.value = v),
                field('Verification', c.selectedVerified.value, {
                  '': 'All accounts',
                  'true': 'Verified',
                  'false': 'Unverified',
                }, (v) => c.selectedVerified.value = v),
                field('Account status', c.selectedActive.value, {
                  '': 'All statuses',
                  'true': 'Active',
                  'false': 'Inactive',
                }, (v) => c.selectedActive.value = v),
                field('Story visibility', c.selectedPublished.value, {
                  '': 'All stories',
                  'true': 'Published',
                  'false': 'Draft',
                }, (v) => c.selectedPublished.value = v),
                field('Popularity', c.selectedPopular.value, {
                  '': 'All stories',
                  'true': 'Popular',
                  'false': 'Not popular',
                }, (v) => c.selectedPopular.value = v),
              ],
            );
          },
        ),
        Obx(
          () => c.selectedPeriod.value == 'custom'
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      _dateButton(context, 'From date', c.fromDate.value, (
                        date,
                      ) {
                        c.fromDate.value = date;
                        if (c.toDate.value != null &&
                            c.toDate.value!.isBefore(date)) {
                          c.toDate.value = null;
                        }
                      }),
                      _dateButton(
                        context,
                        'To date',
                        c.toDate.value,
                        (date) => c.toDate.value = date,
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth > 750
                ? 190.0
                : constraints.maxWidth;

            return Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: width,
                  child: _idField(c.eraIdController, 'Era ID'),
                ),
                SizedBox(
                  width: width,
                  child: _idField(c.storyIdController, 'Story ID'),
                ),
                SizedBox(
                  width: width,
                  child: _idField(c.quizIdController, 'Quiz ID'),
                ),
                FilledButton.icon(
                  onPressed: c.getDashboardAnalytics,
                  icon: const Icon(Icons.filter_alt_rounded, size: 17),
                  label: const Text('Apply filters'),
                ),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _dateButton(
    BuildContext context,
    String label,
    DateTime? value,
    ValueChanged<DateTime> onPicked,
  ) {
    final today = DateUtils.dateOnly(DateTime.now());
    final first = DateTime(2020);
    final selected = value == null ? today : DateUtils.dateOnly(value);
    final initial = selected.isBefore(first)
        ? first
        : selected.isAfter(today)
        ? today
        : selected;

    return OutlinedButton.icon(
      onPressed: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: first,
          lastDate: today,
        );
        if (date != null) onPicked(DateUtils.dateOnly(date));
      },
      icon: const Icon(Icons.calendar_month_outlined, size: 16),
      label: Text(
        value == null
            ? label
            : '$label: ${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}',
      ),
    );
  }

  Widget _idField(TextEditingController controller, String label) => TextField(
    controller: controller,
    style: const TextStyle(fontSize: 12),
    decoration: _decoration(label),
  );

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(fontSize: 11, color: _muted),
    isDense: true,
    filled: true,
    fillColor: const Color(0xFFFBFCFE),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: _border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: _border),
    ),
  );

  Widget _content(DashboardAnalyticsModel data) {
    final o = data.overview;
    final q = data.quizzes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section('Platform overview', 'Overall platform inventory'),
        _metricGrid([
          _Metric(
            'Total users',
            o.totalUsers,
            Icons.people_alt_outlined,
            _blue,
          ),
          _Metric(
            'Total eras',
            o.totalEras,
            Icons.history_edu_outlined,
            const Color(0xFF159A83),
          ),
          _Metric(
            'Total stories',
            o.totalStories,
            Icons.auto_stories_outlined,
            const Color(0xFFD99432),
          ),
          _Metric(
            'Total quizzes',
            o.totalQuizzes,
            Icons.quiz_outlined,
            const Color(0xFF8E63CE),
          ),
          _Metric(
            'Published stories',
            o.publishedStories,
            Icons.public_outlined,
            const Color(0xFF159A83),
          ),
          _Metric(
            'Draft stories',
            o.draftStories,
            Icons.edit_note_rounded,
            const Color(0xFFD99432),
          ),
          _Metric(
            'Popular stories',
            o.popularStories,
            Icons.star_outline_rounded,
            const Color(0xFFCE7B43),
          ),
          _Metric(
            'Published eras',
            o.publishedEras,
            Icons.collections_bookmark_outlined,
            const Color(0xFF6574CD),
          ),
        ]),
        const SizedBox(height: 26),
        _section(
          'Users & growth',
          'Registration trends and account composition',
        ),
        _panels([
          AnalyticsPanel(
            title: 'New registrations',
            subtitle: 'Daily registrations',
            child: RegistrationLineChart(points: data.users.registrationSeries),
          ),
          AnalyticsPanel(
            title: 'User roles',
            child: StatusDonutChart(values: data.users.roleDistribution),
          ),
        ]),
        const SizedBox(height: 14),
        _panels([
          AnalyticsPanel(
            title: 'Account verification',
            child: StatusDonutChart(values: data.users.verification),
          ),
          AnalyticsPanel(
            title: 'Account status',
            child: StatusDonutChart(values: data.users.accountStatus),
          ),
        ]),
        const SizedBox(height: 26),
        _section(
          'Content analytics',
          'Published content and subject distribution',
        ),
        _panels([
          AnalyticsPanel(
            title: 'Stories by subject',
            child: DistributionBarChart(
              points: data.content.subjectDistribution,
            ),
          ),
          AnalyticsPanel(
            title: 'Story visibility',
            child: StatusDonutChart(
              values: {
                'Published': o.publishedStories,
                'Draft': o.draftStories,
              },
            ),
          ),
        ]),
        const SizedBox(height: 26),
        _section(
          'Learning performance',
          'Reading and quiz activity for the selected filters',
        ),
        _metricGrid([
          _Metric(
            'Stories started',
            data.reading.startedStories,
            Icons.menu_book_outlined,
            _blue,
          ),
          _Metric(
            'Stories completed',
            data.reading.completedStories,
            Icons.task_alt_rounded,
            const Color(0xFF159A83),
          ),
          _Metric(
            'Completion rate',
            data.reading.completionRate,
            Icons.donut_large_rounded,
            const Color(0xFF8E63CE),
            suffix: '%',
            decimal: true,
          ),
          _Metric(
            'Blocks read',
            data.reading.totalBlocksRead,
            Icons.article_outlined,
            const Color(0xFFD99432),
          ),
          _Metric('Quiz attempts', q.totalAttempts, Icons.quiz_outlined, _blue),
          _Metric(
            'Completed attempts',
            q.completedAttempts,
            Icons.check_circle_outline,
            const Color(0xFF159A83),
          ),
          _Metric(
            'Average accuracy',
            q.averageAccuracy,
            Icons.track_changes_outlined,
            const Color(0xFF8E63CE),
            suffix: '%',
            decimal: true,
          ),
          _Metric(
            'Average score',
            q.averageScore,
            Icons.grade_outlined,
            const Color(0xFFD99432),
            decimal: true,
          ),
        ]),
        const SizedBox(height: 14),
        _panels([
          AnalyticsPanel(
            title: 'Daily reading activity',
            child: RegistrationLineChart(points: data.reading.dailyStarts),
          ),
          AnalyticsPanel(
            title: 'Question difficulty',
            child: DistributionBarChart(points: q.difficultyDistribution),
          ),
        ]),
        const SizedBox(height: 26),
        _section(
          'Student engagement',
          'Rankings based on reading activity and completed quiz accuracy',
        ),
        _panels([
          _leaderboardPanel(
            'Top readers',
            'Ranked by total blocks read',
            _readerTable(data.engagement.topReaders),
          ),
          _leaderboardPanel(
            'Top quiz performers',
            'Ranked by average accuracy',
            _quizTable(data.engagement.topQuizPerformers),
          ),
        ]),
        const SizedBox(height: 14),
        _panels([
          AnalyticsPanel(
            title: 'Reading by subject',
            subtitle: 'Story starts and blocks read',
            child: _engagementBars(
              data.engagement.subjectEngagement
                  .map(
                    (e) => _EngagementPoint(
                      e.subject.replaceAll('_', ' '),
                      e.blocksRead,
                    ),
                  )
                  .toList(),
            ),
          ),
          AnalyticsPanel(
            title: 'Reading by era',
            subtitle: 'Story starts and blocks read',
            child: _engagementBars(
              data.engagement.eraEngagement
                  .map((e) => _EngagementPoint(e.era, e.blocksRead))
                  .toList(),
            ),
          ),
        ]),
        const SizedBox(height: 26),
        _section('Audio analytics', 'Audio generation inventory'),
        _panels([
          AnalyticsPanel(
            title: 'Audio generation status',
            subtitle: 'All-time audio inventory',
            child: StatusDonutChart(values: data.audio.status),
          ),
          _simpleStat(
            'Total audio sentences',
            '${data.audio.totalSentences}',
            Icons.record_voice_over_outlined,
          ),
        ]),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _section(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(fontSize: 11, color: _muted)),
      ],
    ),
  );

  Widget _metricGrid(List<_Metric> metrics) => LayoutBuilder(
    builder: (context, constraints) {
      final cols = constraints.maxWidth > 1100
          ? 4
          : constraints.maxWidth > 650
          ? 2
          : 1;

      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: cols,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: cols == 1
            ? 4.0
            : cols == 2
            ? 2.5
            : 2.15,
        children: metrics.map(_metricCard).toList(),
      );
    },
  );

  Widget _metricCard(_Metric m) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _border),
    ),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: m.color.withOpacity(.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(m.icon, color: m.color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.value is double
                    ? '${(m.value as double).toStringAsFixed(1)}${m.suffix ?? ''}'
                    : '${m.value}${m.suffix ?? ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                m.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: _muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panels(List<Widget> children) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 800) {
        return Column(
          children: [
            for (final child in children)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
          ],
        );
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == 0 ? 12 : 0),
                child: children[i],
              ),
            ),
        ],
      );
    },
  );

  Widget _leaderboardPanel(String title, String subtitle, Widget table) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: _ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 10, color: _muted)),
            const SizedBox(height: 14),
            table,
          ],
        ),
      );

  Widget _readerTable(List<ReaderLeaderboard> rows) {
    if (rows.isEmpty) return _emptyTable();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 38,
        dataRowMinHeight: 42,
        dataRowMaxHeight: 52,
        columnSpacing: 18,
        horizontalMargin: 8,
        columns: const [
          DataColumn(label: Text('#')),
          DataColumn(label: Text('Student')),
          DataColumn(label: Text('Blocks')),
          DataColumn(label: Text('Started')),
          DataColumn(label: Text('Completed')),
        ],
        rows: rows
            .map(
              (e) => DataRow(
                cells: [
                  DataCell(_rank(e.rank)),
                  DataCell(
                    SizedBox(
                      width: 130,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            e.email ?? e.grade,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _muted, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                  ),
                  DataCell(Text('${e.blocksRead}')),
                  DataCell(Text('${e.storiesStarted}')),
                  DataCell(Text('${e.storiesCompleted}')),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _quizTable(List<QuizLeaderboard> rows) {
    if (rows.isEmpty) return _emptyTable();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 38,
        dataRowMinHeight: 42,
        dataRowMaxHeight: 52,
        columnSpacing: 18,
        horizontalMargin: 8,
        columns: const [
          DataColumn(label: Text('#')),
          DataColumn(label: Text('Student')),
          DataColumn(label: Text('Attempts')),
          DataColumn(label: Text('Accuracy')),
          DataColumn(label: Text('Score')),
        ],
        rows: rows
            .map(
              (e) => DataRow(
                cells: [
                  DataCell(_rank(e.rank)),
                  DataCell(
                    SizedBox(
                      width: 130,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            e.email ?? e.grade,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _muted, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                  ),
                  DataCell(Text('${e.attempts}')),
                  DataCell(Text('${e.averageAccuracy.toStringAsFixed(1)}%')),
                  DataCell(Text('${e.totalScore}')),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _rank(int rank) => Container(
    width: 25,
    height: 25,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: rank <= 3 ? const Color(0xFFEAF0FF) : const Color(0xFFF2F4F7),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      '$rank',
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 10,
        color: _blue,
      ),
    ),
  );

  Widget _emptyTable() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 22),
    child: Center(
      child: Text(
        'No student records for these filters',
        style: TextStyle(fontSize: 11, color: _muted),
      ),
    ),
  );

  Widget _engagementBars(List<_EngagementPoint> points) {
    final items = points.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (items.isEmpty) {
      return const Center(
        child: Text(
          'No reading activity',
          style: TextStyle(color: _muted, fontSize: 11),
        ),
      );
    }

    final max = items.map((e) => e.value).fold<int>(0, (a, b) => a > b ? a : b);

    return ListView.separated(
      itemCount: mathMin(items.length, 7),
      separatorBuilder: (_, __) => const SizedBox(height: 13),
      itemBuilder: (context, index) {
        final item = items[index];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: _ink),
                  ),
                ),
                Text(
                  '${item.value}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: max == 0 ? 0 : item.value / max,
                minHeight: 8,
                backgroundColor: const Color(0xFFEEF1F6),
                color: _blue,
              ),
            ),
          ],
        );
      },
    );
  }

  int mathMin(int a, int b) => a < b ? a : b;

  Widget _simpleStat(String label, String value, IconData icon) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _blue, size: 23),
        const SizedBox(height: 18),
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 12, color: _muted)),
      ],
    ),
  );

  Widget _surface({required Widget child}) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _border),
    ),
    child: child,
  );

  Widget _error(String message, DashboardController c) => _surface(
    child: Column(
      children: [
        const Icon(
          Icons.cloud_off_outlined,
          color: Colors.deepOrange,
          size: 34,
        ),
        const SizedBox(height: 10),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: c.getDashboardAnalytics,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    ),
  );
}

class _Metric {
  final String label;
  final num value;
  final IconData icon;
  final Color color;
  final String? suffix;
  final bool decimal;

  _Metric(
    this.label,
    this.value,
    this.icon,
    this.color, {
    this.suffix,
    this.decimal = false,
  });
}

class _EngagementPoint {
  final String label;
  final int value;

  _EngagementPoint(this.label, this.value);
}
