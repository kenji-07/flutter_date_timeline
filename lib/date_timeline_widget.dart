import '../date_widget.dart';
import '../extra/color.dart';
import '../extra/style.dart';
import '../gestures/tap.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

class DateTimeLine extends StatefulWidget {
  /// Start Date in case user wants to show past dates
  /// If not provided calendar will start from the initialSelectedDate
  final DateTime startDate;

  /// Width of the selector
  final double width;

  /// Height of the selector
  final double height;

  /// DateTimeLine Controller
  final DateTimeLineController? controller;

  /// Text color for the selected Date
  final Color selectedTextColor;

  /// Background color for the selector
  final Color selectionColor;

  /// Text Color for the deactivated dates
  final Color deactivatedColor;

  /// TextStyle for Month Value
  final TextStyle monthTextStyle;

  /// TextStyle for day Value
  final TextStyle dayTextStyle;

  /// TextStyle for the date Value
  final TextStyle dateTextStyle;

  /// Current Selected Date
  final DateTime? /*?*/ initialSelectedDate;

  /// Contains the list of inactive dates.
  /// All the dates defined in this List will be deactivated
  final List<DateTime>? inactiveDates;

  /// Contains the list of active dates.
  /// Only the dates in this list will be activated.
  final List<DateTime>? activeDates;

  /// Callback function for when a different date is selected
  final DateChangeListener? onDateChange;

  /// Max limit up to which the dates are shown.
  /// Days are counted from the startDate
  final int daysCount;

  /// Locale for the calendar default: en_us
  final String locale;

  const DateTimeLine(
    this.startDate, {
    super.key,
    this.width = 60,
    this.height = 80,
    this.controller,
    this.monthTextStyle = defaultMonthTextStyle,
    this.dayTextStyle = defaultDayTextStyle,
    this.dateTextStyle = defaultDateTextStyle,
    this.selectedTextColor = Colors.white,
    this.selectionColor = AppColors.defaultSelectionColor,
    this.deactivatedColor = AppColors.defaultDeactivatedColor,
    this.initialSelectedDate,
    this.activeDates,
    this.inactiveDates,
    this.daysCount = 500,
    this.onDateChange,
    this.locale = 'en_US',
  }) : assert(
         activeDates == null || inactiveDates == null,
         "Can't "
         'provide both activated and deactivated dates List at the same time.',
       );

  @override
  State<StatefulWidget> createState() => DateTimeLineState();
}

class DateTimeLineState extends State<DateTimeLine> {
  DateTime? _currentDate;

  final ScrollController _controller = ScrollController();

  late final TextStyle selectedDateStyle;
  late final TextStyle selectedMonthStyle;
  late final TextStyle selectedDayStyle;

  late final TextStyle deactivatedDateStyle;
  late final TextStyle deactivatedMonthStyle;
  late final TextStyle deactivatedDayStyle;

  @override
  void initState() {
    // Init the calendar locale
    initializeDateFormatting(widget.locale, null);
    // Set initial Values
    _currentDate = widget.initialSelectedDate;

    widget.controller?.setDateTimeLineState(this);

    selectedDateStyle = widget.dateTextStyle.copyWith(
      color: widget.selectedTextColor,
    );
    selectedMonthStyle = widget.monthTextStyle.copyWith(
      color: widget.selectedTextColor,
    );
    selectedDayStyle = widget.dayTextStyle.copyWith(
      color: widget.selectedTextColor,
    );

    deactivatedDateStyle = widget.dateTextStyle.copyWith(
      color: widget.deactivatedColor,
    );
    deactivatedMonthStyle = widget.monthTextStyle.copyWith(
      color: widget.deactivatedColor,
    );
    deactivatedDayStyle = widget.dayTextStyle.copyWith(
      color: widget.deactivatedColor,
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: ListView.builder(
        itemCount: widget.daysCount,
        scrollDirection: Axis.horizontal,
        controller: _controller,
        itemBuilder: (context, index) {
          // get the date object based on the index position
          // if widget.startDate is null then use the initialDateValue
          DateTime date;
          final DateTime date0 = widget.startDate.add(Duration(days: index));
          date = DateTime(date0.year, date0.month, date0.day);

          bool isDeactivated = false;

          // check if this date needs to be deactivated for only DeactivatedDates
          if (widget.inactiveDates != null) {
            for (DateTime inactiveDate in widget.inactiveDates!) {
              if (DateUtils.isSameDay(date, inactiveDate)) {
                isDeactivated = true;
                break;
              }
            }
          }

          // check if this date needs to be deactivated for only ActivatedDates
          if (widget.activeDates != null) {
            isDeactivated = true;
            for (DateTime activateDate in widget.activeDates!) {
              if (DateUtils.isSameDay(date, activateDate)) {
                isDeactivated = false;
                break;
              }
            }
          }

          // Check if this date is the one that is currently selected
          final bool isSelected = _currentDate != null
              ? DateUtils.isSameDay(date, _currentDate!)
              : false;

          // Return the Date Widget
          return DateWidget(
            date: date,
            monthTextStyle: isDeactivated
                ? deactivatedMonthStyle
                : isSelected
                ? selectedMonthStyle
                : widget.monthTextStyle,
            dateTextStyle: isDeactivated
                ? deactivatedDateStyle
                : isSelected
                ? selectedDateStyle
                : widget.dateTextStyle,
            dayTextStyle: isDeactivated
                ? deactivatedDayStyle
                : isSelected
                ? selectedDayStyle
                : widget.dayTextStyle,
            width: widget.width,
            locale: widget.locale,
            selectionColor: isSelected
                ? widget.selectionColor
                : const Color(0xFF1F1F1F).withValues(alpha: 0.5),
            onDateSelected: (selectedDate) {
              // Don't notify listener if date is deactivated
              if (isDeactivated) return;

              // A date is selected
              widget.onDateChange?.call(selectedDate);

              setState(() {
                _currentDate = selectedDate;
              });
            },
          );
        },
      ),
    );
  }
}

class DateTimeLineController {
  DateTimeLineState? _dateTimeLineState;

  void setDateTimeLineState(DateTimeLineState state) {
    _dateTimeLineState = state;
  }

  void jumpToSelection() {
    assert(
      _dateTimeLineState != null,
      'DateTimeLineController is not attached to any DateTimeLine View.',
    );

    // jump to the current Date
    _dateTimeLineState!._controller.jumpTo(
      _calculateDateOffset(_dateTimeLineState!._currentDate!),
    );
  }

  /// This function will animate the Timeline to the currently selected Date
  void animateToSelection({
    Duration duration = const Duration(milliseconds: 500),
    Curve curve = Curves.linear,
  }) {
    assert(
      _dateTimeLineState != null,
      'DateTimeLineController is not attached to any DateTimeLine View.',
    );

    // animate to the current date
    _dateTimeLineState!._controller.animateTo(
      _calculateDateOffset(_dateTimeLineState!._currentDate!),
      duration: duration,
      curve: curve,
    );
  }

  /// This function will animate to any date that is passed as an argument
  /// In case a date is out of range nothing will happen
  void animateToDate(
    DateTime date, {
    duration = const Duration(milliseconds: 500),
    curve = Curves.linear,
  }) {
    assert(
      _dateTimeLineState != null,
      'DateTimeLineController is not attached to any DateTimeLine View.',
    );

    _dateTimeLineState!._controller.animateTo(
      _calculateDateOffset(date),
      duration: duration,
      curve: curve,
    );
  }

  /// This function will animate to any date that is passed as an argument
  /// this will also set that date as the current selected date
  void setDateAndAnimate(
    DateTime date, {
    duration = const Duration(milliseconds: 500),
    curve = Curves.linear,
  }) {
    assert(
      _dateTimeLineState != null,
      'DateTimeLineController is not attached to any DateTimeLine View.',
    );

    _dateTimeLineState!._controller.animateTo(
      _calculateDateOffset(date),
      duration: duration,
      curve: curve,
    );

    if (date.compareTo(_dateTimeLineState!.widget.startDate) >= 0 &&
        date.compareTo(
              _dateTimeLineState!.widget.startDate.add(
                Duration(days: _dateTimeLineState!.widget.daysCount),
              ),
            ) <=
            0) {
      // date is in the range
      _dateTimeLineState!._currentDate = date;
    }
  }

  /// Calculate the number of pixels that needs to be scrolled to go to the
  /// date provided in the argument
  double _calculateDateOffset(DateTime date) {
    final startDate = DateTime(
      _dateTimeLineState!.widget.startDate.year,
      _dateTimeLineState!.widget.startDate.month,
      _dateTimeLineState!.widget.startDate.day,
    );

    final int offset = date.difference(startDate).inDays;
    return (offset * _dateTimeLineState!.widget.width) + (offset * 6);
  }
}
