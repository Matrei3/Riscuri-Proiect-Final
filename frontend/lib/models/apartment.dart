class Apartment {
  final int id;
  final String number;
  final String ownerName;
  final String? phone;
  final String? email;
  final int personsCount;

  Apartment({
    required this.id,
    required this.number,
    required this.ownerName,
    this.phone,
    this.email,
    required this.personsCount,
  });

  factory Apartment.fromJson(Map<String, dynamic> json) => Apartment(
        id: json['id'],
        number: json['number'],
        ownerName: json['owner_name'],
        phone: json['phone'],
        email: json['email'],
        personsCount: json['persons_count'] ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'number': number,
        'owner_name': ownerName,
        'phone': phone,
        'email': email,
        'persons_count': personsCount,
      };
}
