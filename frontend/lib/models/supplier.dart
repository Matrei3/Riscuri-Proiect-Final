class Supplier {
  final int id;
  final String name;
  final String serviceType;
  final double monthlyAmount;
  final bool active;

  Supplier({
    required this.id,
    required this.name,
    required this.serviceType,
    required this.monthlyAmount,
    required this.active,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) => Supplier(
        id: json['id'],
        name: json['name'],
        serviceType: json['service_type'],
        monthlyAmount: (json['monthly_amount'] as num).toDouble(),
        active: json['active'] ?? true,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'service_type': serviceType,
        'monthly_amount': monthlyAmount,
        'active': active,
      };
}
