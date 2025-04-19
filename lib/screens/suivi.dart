import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class SuiviPage extends StatefulWidget {
  final int cycleLength;
  final int periodLength;
  final DateTime lastPeriodStart;
  final Function(DateTime) updateLastPeriodStart;

  SuiviPage({
    required this.cycleLength,
    required this.periodLength,
    required this.lastPeriodStart,
    required this.updateLastPeriodStart,
  });

  @override
  _SuiviPageState createState() => _SuiviPageState();
}

class _SuiviPageState extends State<SuiviPage> with WidgetsBindingObserver {
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  Map<DateTime, List<String>> _events = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focusedDay = widget.lastPeriodStart;
    _selectedDay = widget.lastPeriodStart;
    _calculateCycleEvents(widget.lastPeriodStart);

    // Initialiser le plugin de notification
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    var initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    var initializationSettingsIOS = DarwinInitializationSettings();
    var initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    flutterLocalNotificationsPlugin.initialize(initializationSettings);

    _checkForLatePeriod();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkForLatePeriod();
    }
  }

  void _calculateCycleEvents(DateTime startDate) {
    _events.clear();
    DateTime currentDate = startDate;

    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < widget.periodLength; j++) {
        _events[currentDate.add(Duration(days: j))] = ['Période'];
      }

      DateTime ovulationDay =
          currentDate.add(Duration(days: widget.cycleLength - 15));
      _events[ovulationDay] = ['Ovulation'];

      DateTime fertilityStart =
          currentDate.add(Duration(days: widget.periodLength + 3));
      DateTime fertilityEnd = ovulationDay.add(Duration(days: 4));

      for (DateTime day = fertilityStart;
          day.isBefore(fertilityEnd.add(Duration(days: 1)));
          day = day.add(Duration(days: 1))) {
        _events[day] = _events[day] ?? [];
        if (!_events[day]!.contains('Période') &&
            !_events[day]!.contains('Ovulation')) {
          _events[day]!.add('Fertilité');
        }
      }

      currentDate = currentDate.add(Duration(days: widget.cycleLength));
    }
    setState(() {});
  }

  DateTime _calculateNextPeriodStart() {
    if (_selectedDay == null) return widget.lastPeriodStart;
    return _selectedDay!.add(Duration(days: widget.cycleLength));
  }

  void _showNextPeriodAlert() {
    DateTime nextPeriodStart = _calculateNextPeriodStart();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Prochaine période',
            style: TextStyle(
              color: Colors.pink,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: Text(
            'Votre prochaine période devrait commencer le ${nextPeriodStart.day}/${nextPeriodStart.month}/${nextPeriodStart.year}.',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.normal,
              fontSize: 16,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'OK',
                style: TextStyle(
                  color: Colors.pink,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _scheduleRecurringNotifications(DateTime startDate) {
    flutterLocalNotificationsPlugin.cancelAll();

    for (int i = 0; i < 12; i++) {
      DateTime nextPeriodStart =
          startDate.add(Duration(days: widget.cycleLength * i));
      DateTime notificationStartDate =
          nextPeriodStart.subtract(Duration(days: 5));

      for (int j = 0; j <= 5; j++) {
        DateTime notificationDate =
            notificationStartDate.add(Duration(days: j));

        if (notificationDate.isAfter(DateTime.now())) {
          String notificationBody;
          String notificationTitle;

          switch (j) {
            case 0:
              notificationBody = 'Vos règles sont prévues dans 5 jours.';
              notificationTitle = 'Rappel de période';
              break;
            case 1:
              notificationBody = 'Vos règles sont prévues dans 4 jours.';
              notificationTitle = 'Rappel de période';
              break;
            case 2:
              notificationBody = 'Vos règles sont prévues dans 3 jours.';
              notificationTitle = 'Rappel de période';
              break;
            case 3:
              notificationBody = 'Vos règles sont prévues dans 2 jours.';
              notificationTitle = 'Rappel de période';
              break;
            case 4:
              notificationBody = 'Vos règles sont prévues demain.';
              notificationTitle = 'Rappel de période';
              break;
            case 5:
              notificationBody =
                  'Vos règles sont prévues aujourd\'hui. N\'oubliez pas de confirmer le début de votre période dans l\'application.';
              notificationTitle = 'Début de période';
              break;
            default:
              notificationBody = 'Rappel de votre cycle menstruel';
              notificationTitle = 'Rappel de période';
          }

          var androidPlatformChannelSpecifics = AndroidNotificationDetails(
            'cycle_tracking_channel',
            'Cycle Tracking Notifications',
            importance: Importance.max,
            priority: Priority.high,
          );
          var iOSPlatformChannelSpecifics = DarwinNotificationDetails();
          var platformChannelSpecifics = NotificationDetails(
            android: androidPlatformChannelSpecifics,
            iOS: iOSPlatformChannelSpecifics,
          );

          flutterLocalNotificationsPlugin.schedule(
            i * 6 + j,
            notificationTitle,
            notificationBody,
            notificationDate,
            platformChannelSpecifics,
          );
        }
      }
    }
  }

  void _scheduleConfirmationReminder(DateTime periodStartDate) {
    var androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'confirmation_channel',
      'Confirmation Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    var iOSPlatformChannelSpecifics = DarwinNotificationDetails();
    var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    flutterLocalNotificationsPlugin.schedule(
      100, // Un ID unique pour cette notification
      'Confirmation de période',
      'N\'oubliez pas de confirmer le début de votre période dans l\'application.',
      periodStartDate.add(Duration(hours: 12)),
      platformChannelSpecifics,
    );
  }

  void _checkForLatePeriod() {
    DateTime nextPeriodStart = _calculateNextPeriodStart();
    if (DateTime.now().isAfter(nextPeriodStart) &&
        _selectedDay != nextPeriodStart) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(
              'Période en retard',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            content: Text(
              'Votre période est en retard. Veuillez sélectionner le jour de début de vos règles.',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.normal,
                fontSize: 16,
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  _scheduleConfirmationReminder(nextPeriodStart);
                },
              ),
            ],
          );
        },
      );
    }
  }

  bool isSameDay(DateTime? date1, DateTime? date2) {
    if (date1 == null || date2 == null) return false;
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  Color _getColorForDay(DateTime day) {
    List<String> events = _events[day] ?? [];
    if (events.contains('Période')) return Colors.red;
    if (events.contains('Ovulation')) return Colors.purple;
    if (events.contains('Fertilité')) return Colors.green;
    return Colors.transparent;
  }

  void _testNotification() async {
    var androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'cycle_tracking_channel',
      'Cycle Tracking Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    var iOSPlatformChannelSpecifics = DarwinNotificationDetails();
    var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Suivi du Cycle'),
        backgroundColor: Colors.pink,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8),
            Center(
              child: Text(
                'Veuillez sélectionner le dernier jour de vos règles :',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink,
                ),
              ),
            ),
            SizedBox(height: 16),
            TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                  widget.updateLastPeriodStart(selectedDay);
                  _calculateCycleEvents(selectedDay);
                  _scheduleRecurringNotifications(selectedDay);
                });
              },
              eventLoader: (day) {
                return _events[day] ?? [];
              },
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, _) {
                  return _buildCalendarDay(day, false);
                },
                selectedBuilder: (context, day, _) {
                  return _buildCalendarDay(day, true);
                },
                todayBuilder: (context, day, _) {
                  return _buildCalendarDay(day, isSameDay(day, _selectedDay));
                },
                markerBuilder: (context, date, events) {
                  return SizedBox.shrink();
                },
              ),
            ),
            SizedBox(height: 8),
            _buildLegend(),
            SizedBox(height: 40),
            Center(
              child: ElevatedButton(
                onPressed: _showNextPeriodAlert,
                child: Text('Afficher la Prochaine Période'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarDay(DateTime day, bool isSelected) {
    Color backgroundColor = _getColorForDay(day);
    Color textColor =
        backgroundColor == Colors.transparent ? Colors.black : Colors.white;

    if (isSelected) {
      backgroundColor = Colors.red;
      textColor = Colors.white;
    }

    return Container(
      margin: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        day.day.toString(),
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem(Colors.red, 'Période'),
        _buildLegendItem(Colors.purple, 'Ovulation'),
        _buildLegendItem(Colors.green, 'Fertilité'),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}
