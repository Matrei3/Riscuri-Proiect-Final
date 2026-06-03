class MonthlyBill {
  final int id;
  final int apartmentId;
  final int month;
  final int year;
  final double waterConsumption;
  final double waterAmount;
  final double gasAmount;
  final double commonAmount;
  final double totalAmount;
  final bool paid;
  final String? paidDate;
  final String? dueDate;
  final bool reminderSent;
  final String? apartmentNumber;
  final String? ownerName;

  MonthlyBill({
    required this.id,
    required this.apartmentId,
    required this.month,
    required this.year,
    required this.waterConsumption,
    required this.waterAmount,
    required this.gasAmount,
    required this.commonAmount,
    required this.totalAmount,
    required this.paid,
    this.paidDate,
    this.dueDate,
    required this.reminderSent,
    this.apartmentNumber,
    this.ownerName,
  });

  factory MonthlyBill.fromJson(Map<String, dynamic> json) => MonthlyBill(
        id: json['id'],
        apartmentId: json['apartment_id'],
        month: json['month'],
        year: json['year'],
        waterConsumption: (json['water_consumption'] as num).toDouble(),
        waterAmount: (json['water_amount'] as num).toDouble(),
        gasAmount: (json['gas_amount'] as num).toDouble(),
        commonAmount: (json['common_amount'] as num).toDouble(),
        totalAmount: (json['total_amount'] as num).toDouble(),
        paid: json['paid'] ?? false,
        paidDate: json['paid_date'],
        dueDate: json['due_date'],
        reminderSent: json['reminder_sent'] ?? false,
        apartmentNumber: json['apartment_number'],
        ownerName: json['owner_name'],
      );
}
