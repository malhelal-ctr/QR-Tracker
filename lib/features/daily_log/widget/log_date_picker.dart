import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Choose a month first, with the year available as an optional adjustment.
Future<DateTime?> showLogDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  DateTime? lastDate,
}) {
  final initial = DateUtils.dateOnly(initialDate);
  final earliest = DateTime(2020);
  final latest = DateUtils.dateOnly(
    lastDate ?? DateTime(DateTime.now().year + 2, 12, 31),
  );
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _LogDatePicker(
      initial: initial,
      first: initial.isBefore(earliest) ? initial : earliest,
      last: initial.isAfter(latest) ? initial : latest,
    ),
  );
}

class _LogDatePicker extends StatefulWidget {
  const _LogDatePicker({
    required this.initial,
    required this.first,
    required this.last,
  });

  final DateTime initial;
  final DateTime first;
  final DateTime last;

  @override
  State<_LogDatePicker> createState() => _LogDatePickerState();
}

class _LogDatePickerState extends State<_LogDatePicker> {
  late int _year = widget.initial.year;
  DateTime? _month;

  bool _canSelect(int month) =>
      !DateTime(_year, month + 1, 0).isBefore(widget.first) &&
      !DateTime(_year, month).isAfter(widget.last);

  void _selectMonth(int month) {
    setState(() => _month = DateTime(_year, month));
  }

  @override
  Widget build(BuildContext context) {
    final month = _month;
    final monthName = DateFormat.MMMM();
    final firstDay = month != null && month.isBefore(widget.first)
        ? widget.first
        : month;

    return AlertDialog(
      title: Text(month == null ? 'Select month' : 'Select day'),
      contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      content: SizedBox(
        width: 328,
        height: month == null ? 288 : 400,
        child: month == null
            ? Column(
                children: [
                  DropdownButton<int>(
                    value: _year,
                    onChanged: (year) => setState(() => _year = year!),
                    items: [
                      for (
                        var year = widget.first.year;
                        year <= widget.last.year;
                        year++
                      )
                        DropdownMenuItem(value: year, child: Text('$year')),
                    ],
                  ),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3,
                      mainAxisExtent: 56,
                      children: [
                        for (var index = 1; index <= 12; index++)
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                            ),
                            onPressed: _canSelect(index)
                                ? () => _selectMonth(index)
                                : null,
                            child: Text(
                              monthName.format(DateTime(2000, index)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              )
            : CalendarDatePicker(
                initialDate:
                    widget.initial.year == month.year &&
                        widget.initial.month == month.month
                    ? widget.initial
                    : firstDay,
                firstDate: widget.first,
                lastDate: widget.last,
                onDateChanged: (day) => Navigator.pop(context, day),
                onDisplayedMonthChanged: (month) => _year = month.year,
              ),
      ),
      actions: [
        if (month != null)
          TextButton(
            onPressed: () => setState(() => _month = null),
            child: const Text('Back to months'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
