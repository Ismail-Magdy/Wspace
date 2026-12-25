import "package:equatable/equatable.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";

class BookingSchedule extends Equatable {
  const BookingSchedule({
    required this.date,
    required this.startHour,
    required this.durationHours,
  });

  /// The Booked Day At Midnight.
  final DateTime date;
  final int startHour;
  final int durationHours;

  DateTime get startTime =>
      DateTime(date.year, date.month, date.day, startHour);

  DateTime get endTime => startTime.add(Duration(hours: durationHours));

  String get dateKey => date.dateKey;

  List<int> get hours => [
    for (var hour = startHour; hour < startHour + durationHours; hour++) hour,
  ];

  /// Ids Of The Room Hour Documents This Booking Holds: The Hours Since The
  /// Epoch, Free Of Time Zones, So The Security Rules Can Recompute Them
  /// From The Start Time And Reject A Booking That Skips Its Locks.
  List<String> get slotIds => [
    for (var i = 0; i < durationHours; i++)
      "${startTime.millisecondsSinceEpoch ~/ AppConstants.millisecondsPerHour + i}",
  ];

  @override
  List<Object?> get props => [date, startHour, durationHours];
}
