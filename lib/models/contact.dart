class Contact {
  final int? id;
  final String name;
  final String phone;
  final String email;
  final String? whatsapp; // Tambahkan field WhatsApp
  final String? address;
  final String? notes;

  const Contact({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.whatsapp,
    this.address,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'whatsapp': whatsapp,
      'address': address,
      'notes': notes,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      whatsapp: map['whatsapp'] as String?,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
    );
  }
}
