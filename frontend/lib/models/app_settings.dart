class AppSettings {
  final int id;
  final double waterPricePerM3;
  final int reminderDays;
  final int dueDayOfMonth;

  AppSettings({
    required this.id,
    required this.waterPricePerM3,
    required this.reminderDays,
    required this.dueDayOfMonth,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        id: json['id'],
        waterPricePerM3: (json['water_price_per_m3'] as num).toDouble(),
        reminderDays: json['reminder_days'],
        dueDayOfMonth: json['due_day_of_month'],
      );
}
