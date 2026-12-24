import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:ss_admin_dashboard/features/dashboard/models/dashboard_analytics_model.dart';

class AnalyticsPdfService {
  static Future<void> download(
    DashboardAnalyticsModel data, {
    Map<String, String> filters = const {},
  }) async {
    final document = pw.Document();
    final generatedAt = DateTime.now();

    final ink = PdfColor.fromHex('#172235');
    final blue = PdfColor.fromHex('#3867D6');
    final muted = PdfColor.fromHex('#687386');
    final border = PdfColor.fromHex('#E6EAF0');

    pw.Widget heading(String text) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 18, bottom: 8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 14,
          fontWeight: pw.FontWeight.bold,
          color: ink,
        ),
      ),
    );

    pw.Widget metric(String label, String value) => pw.Container(
      width: 125,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: border),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 17,
              fontWeight: pw.FontWeight.bold,
              color: blue,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(label, style: pw.TextStyle(fontSize: 8, color: muted)),
        ],
      ),
    );

    pw.Widget table(List<String> headers, List<List<String>> rows) {
      if (rows.isEmpty) {
        return pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 8),
          child: pw.Text(
            'No records available for the selected filters.',
            style: pw.TextStyle(fontSize: 9, color: muted),
          ),
        );
      }

      return pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#EEF3FF')),
        headerStyle: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
          color: ink,
        ),
        cellStyle: const pw.TextStyle(fontSize: 8),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        border: pw.TableBorder.all(color: border, width: .5),
        headerAlignment: pw.Alignment.centerLeft,
        cellAlignment: pw.Alignment.centerLeft,
      );
    }

    final filterText = filters.entries
        .where((entry) => entry.value.trim().isNotEmpty)
        .map((entry) => '${entry.key}: ${entry.value}')
        .join('   •   ');

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(32, 34, 32, 38),
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 10),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: border)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'SCIENCE STORIES',
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: blue,
                ),
              ),
              pw.Text(
                'ANALYTICS REPORT',
                style: pw.TextStyle(fontSize: 8, color: muted),
              ),
            ],
          ),
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          padding: const pw.EdgeInsets.only(top: 8),
          child: pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: pw.TextStyle(fontSize: 8, color: muted),
          ),
        ),
        build: (context) => [
          pw.SizedBox(height: 14),
          pw.Text(
            'Platform analytics report',
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: ink,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            'Generated ${generatedAt.toLocal().toString().substring(0, 16)}',
            style: pw.TextStyle(fontSize: 9, color: muted),
          ),
          if (filterText.isNotEmpty) ...[
            pw.SizedBox(height: 7),
            pw.Text(
              'Applied filters: $filterText',
              style: pw.TextStyle(fontSize: 8, color: muted),
            ),
          ],

          heading('Platform overview'),
          pw.Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              metric('Total users', '${data.overview.totalUsers}'),
              metric('Total eras', '${data.overview.totalEras}'),
              metric('Total stories', '${data.overview.totalStories}'),
              metric('Total quizzes', '${data.overview.totalQuizzes}'),
              metric('Published stories', '${data.overview.publishedStories}'),
              metric('Draft stories', '${data.overview.draftStories}'),
              metric('Popular stories', '${data.overview.popularStories}'),
              metric('Published eras', '${data.overview.publishedEras}'),
            ],
          ),

          heading('Users and growth'),
          table(
            ['Metric', 'Value'],
            [
              [
                'Registrations in selected range',
                '${data.users.registrations}',
              ],
              [
                'Verified accounts',
                '${data.users.verification['verified'] ?? 0}',
              ],
              [
                'Unverified accounts',
                '${data.users.verification['unverified'] ?? 0}',
              ],
              ['Active accounts', '${data.users.accountStatus['active'] ?? 0}'],
              [
                'Inactive accounts',
                '${data.users.accountStatus['inactive'] ?? 0}',
              ],
            ],
          ),
          pw.SizedBox(height: 8),
          table(
            ['Role', 'Users'],
            data.users.roleDistribution.entries
                .map((e) => [e.key, '${e.value}'])
                .toList(),
          ),
          pw.SizedBox(height: 8),
          table(
            ['Grade', 'Users'],
            data.users.gradeDistribution
                .map((e) => [e.label, '${e.count}'])
                .toList(),
          ),

          heading('Reading analytics'),
          table(
            ['Metric', 'Value'],
            [
              ['Stories started', '${data.reading.startedStories}'],
              [
                'Stories completed (quiz completed)',
                '${data.reading.completedStories}',
              ],
              [
                'Completion rate',
                '${data.reading.completionRate.toStringAsFixed(1)}%',
              ],
              ['Blocks read', '${data.reading.totalBlocksRead}'],
            ],
          ),

          heading('Top readers'),
          table(
            [
              'Rank',
              'Student',
              'Email',
              'Grade',
              'Blocks',
              'Started',
              'Completed',
            ],
            data.engagement.topReaders
                .map(
                  (e) => [
                    '${e.rank}',
                    e.name,
                    e.email ?? '-',
                    e.grade,
                    '${e.blocksRead}',
                    '${e.storiesStarted}',
                    '${e.storiesCompleted}',
                  ],
                )
                .toList(),
          ),

          heading('Subject engagement'),
          table(
            ['Subject', 'Story starts', 'Blocks read'],
            data.engagement.subjectEngagement
                .map(
                  (e) => [
                    e.subject.replaceAll('_', ' '),
                    '${e.storiesStarted}',
                    '${e.blocksRead}',
                  ],
                )
                .toList(),
          ),

          heading('Era engagement'),
          table(
            ['Era', 'Story starts', 'Blocks read'],
            data.engagement.eraEngagement
                .map((e) => [e.era, '${e.storiesStarted}', '${e.blocksRead}'])
                .toList(),
          ),

          heading('Quiz performance'),
          table(
            ['Metric', 'Value'],
            [
              ['Total attempts', '${data.quizzes.totalAttempts}'],
              ['Completed attempts', '${data.quizzes.completedAttempts}'],
              ['In-progress attempts', '${data.quizzes.inProgressAttempts}'],
              [
                'Average accuracy',
                '${data.quizzes.averageAccuracy.toStringAsFixed(1)}%',
              ],
              ['Average score', data.quizzes.averageScore.toStringAsFixed(1)],
              [
                'Average time (seconds)',
                data.quizzes.averageTimeTaken.toStringAsFixed(1),
              ],
            ],
          ),

          heading('Top quiz performers'),
          table(
            [
              'Rank',
              'Student',
              'Email',
              'Grade',
              'Attempts',
              'Avg. accuracy',
              'Total score',
            ],
            data.engagement.topQuizPerformers
                .map(
                  (e) => [
                    '${e.rank}',
                    e.name,
                    e.email ?? '-',
                    e.grade,
                    '${e.attempts}',
                    '${e.averageAccuracy.toStringAsFixed(1)}%',
                    '${e.totalScore}',
                  ],
                )
                .toList(),
          ),

          heading('Audio generation'),
          table(
            ['Metric', 'Value'],
            [
              ['Total sentences', '${data.audio.totalSentences}'],
              ...data.audio.status.entries.map((e) => [e.key, '${e.value}']),
            ],
          ),
        ],
      ),
    );

    final bytes = await document.save();

    // On Flutter Web, choose "Save as PDF" in the browser print dialog.
    await Printing.layoutPdf(
      name:
          'science_stories_analytics_${generatedAt.year}'
          '${generatedAt.month.toString().padLeft(2, '0')}'
          '${generatedAt.day.toString().padLeft(2, '0')}.pdf',
      onLayout: (_) async => bytes,
    );
  }
}
