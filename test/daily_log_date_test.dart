import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:intl/intl.dart';
import 'package:qr_tracker/core/data/tracker_repository.dart';
import 'package:qr_tracker/core/theme/app_theme.dart';
import 'package:qr_tracker/core/utils/format.dart';
import 'package:qr_tracker/core/widgets/date_row.dart';
import 'package:qr_tracker/features/daily_log/screen/daily_log_screen.dart';
import 'package:qr_tracker/features/daily_log/widget/machine_table.dart';
import 'package:qr_tracker/features/daily_log/widget/month_bar.dart';
import 'package:qr_tracker/features/daily_log/widget/month_calendar.dart';
import 'package:qr_tracker/features/daily_log/widget/month_table.dart';
import 'package:sizer/sizer.dart';

void main() {
  testWidgets(
    'Daily Log keeps one toolbar across views and picks a month then a day',
    (tester) async {
      final repository = TrackerRepository();
      await tester.runAsync(() async {
        final directory = await Directory.systemTemp.createTemp('qr_daily_log');
        addTearDown(() async {
          await Hive.close();
          await directory.delete(recursive: true);
        });
        await repository.init(path: directory.path);
      });
      await tester.binding.setSurfaceSize(const Size(375, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: repository,
          child: Sizer(
            builder: (_, _, _) => const MaterialApp(home: DailyLogScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<Icon>(find.byIcon(Icons.track_changes)).color,
        C.onSurface,
      );

      final toolbar = find.byType(MonthBar);
      Finder toolbarChild(Finder child) =>
          find.descendant(of: toolbar, matching: child);
      final toolbarPosition = tester.getRect(toolbar);
      for (final (viewIcon, view) in [
        (Icons.table_rows_outlined, MonthTable),
        (Icons.precision_manufacturing_outlined, MachineTable),
        (Icons.calendar_view_month, MonthCalendar),
      ]) {
        await tester.tap(toolbarChild(find.byIcon(viewIcon)));
        await tester.pumpAndSettle();
        expect(find.byType(view), findsOneWidget);
        expect(tester.getRect(toolbar), toolbarPosition);
      }
      final now = DateTime.now();
      final next = toolbarChild(find.byTooltip('Next month'));
      final previous = toolbarChild(find.byTooltip('Previous month'));
      await tester.ensureVisible(next);
      for (final arrow in [previous, next]) {
        expect(
          tester
              .widget<Icon>(
                find.descendant(of: arrow, matching: find.byType(Icon)),
              )
              .color,
          Colors.white,
        );
      }
      final monthLabel = toolbarChild(find.text(fmtMonth(now)));
      expect(
        tester.getRect(next).left - tester.getRect(monthLabel).right,
        lessThan(12),
      );
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(
        toolbarChild(find.text(fmtMonth(DateTime(now.year, now.month + 1)))),
        findsOneWidget,
      );
      await tester.tap(previous);
      await tester.pumpAndSettle();

      await tester.tap(toolbarChild(find.text(fmtMonth(now))));
      await tester.pumpAndSettle();
      expect(find.text('Select month'), findsOneWidget);
      final month = DateTime(now.year, now.month == 1 ? 2 : 1);
      await tester.tap(find.text(DateFormat.MMMM().format(month)));
      await tester.pumpAndSettle();
      expect(find.text('Select day'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(CalendarDatePicker),
          matching: find.text('15'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<DateRow>(find.byType(DateRow)).date,
        DateTime(month.year, month.month, 15),
      );
    },
  );
}
