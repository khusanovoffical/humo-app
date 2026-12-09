/// Offline-capable local reminder scheduler with quiet hours support.
class ReminderSchedule {
  const ReminderSchedule({
    required this.hour,
    required this.minute,
    this.quietStartHour = 22,
    this.quietEndHour = 7,
    this.enabled = true,
  });

  final int hour;
  final int minute;
  final int quietStartHour;
  final int quietEndHour;
  final bool enabled;

  bool isInQuietHours(int checkHour) {
    if (quietStartHour > quietEndHour) {
      return checkHour >= quietStartHour || checkHour < quietEndHour;
    }
    return checkHour >= quietStartHour && checkHour < quietEndHour;
  }
}
