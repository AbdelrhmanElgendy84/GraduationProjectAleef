class AppUser {
  final String id, fullName, email, role;
  final String? phoneNumber, city, avatarUrl;
  final double? latitude, longitude;
  AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phoneNumber,
    this.city,
    this.avatarUrl,
    this.latitude,
    this.longitude,
  });
  bool get isAdmin => role == "Admin";
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j["id"].toString(),
        fullName: j["fullName"] ?? "",
        email: j["email"] ?? "",
        role: j["role"] ?? "User",
        phoneNumber: j["phoneNumber"],
        city: j["city"],
        avatarUrl: j["avatarUrl"],
        latitude: (j["latitude"] as num?)?.toDouble(),
        longitude: (j["longitude"] as num?)?.toDouble(),
      );
}

class Pet {
  final String id, name, species, gender;
  final String? breed, color, imageUrl, allergies, notes;
  final DateTime? birthDate;
  final double? weightKg;
  final bool isNeutered;
  Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.gender,
    this.breed,
    this.color,
    this.imageUrl,
    this.allergies,
    this.notes,
    this.birthDate,
    this.weightKg,
    this.isNeutered = false,
  });
  String get ageText {
    if (birthDate == null) return "Age not set";
    final days = DateTime.now().difference(birthDate!).inDays;
    if (days < 30) return "$days days";
    if (days < 365) return "${(days / 30).floor()} months";
    return "${(days / 365).floor()} years";
  }

  factory Pet.fromJson(Map<String, dynamic> j) => Pet(
        id: j["id"].toString(),
        name: j["name"] ?? "",
        species: j["species"] ?? "",
        gender: j["gender"] ?? "Male",
        breed: j["breed"],
        color: j["color"],
        imageUrl: j["imageUrl"],
        allergies: j["allergies"],
        notes: j["notes"],
        birthDate:
            j["birthDate"] != null ? DateTime.tryParse(j["birthDate"]) : null,
        weightKg: (j["weightKg"] as num?)?.toDouble(),
        isNeutered: j["isNeutered"] ?? false,
      );
  Map<String, dynamic> toJson() => {
        "name": name,
        "species": species,
        "breed": breed,
        "gender": gender,
        "birthDate": birthDate?.toIso8601String(),
        "weightKg": weightKg,
        "color": color,
        "isNeutered": isNeutered,
        "allergies": allergies,
        "notes": notes,
        "imageUrl": imageUrl,
      };
}

class Clinic {
  final String id, name, address, city, phoneNumber;
  final double latitude, longitude, averageRating;
  final double? distanceKm;
  final bool isEmergency24h, hasHomeVisit;
  final int totalReviews;
  final String? imageUrl, openTime, closeTime;
  Clinic({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.phoneNumber,
    required this.latitude,
    required this.longitude,
    required this.averageRating,
    required this.totalReviews,
    this.distanceKm,
    this.isEmergency24h = false,
    this.hasHomeVisit = false,
    this.imageUrl,
    this.openTime,
    this.closeTime,
  });
  factory Clinic.fromJson(Map<String, dynamic> j) => Clinic(
        id: j["id"].toString(),
        name: j["name"] ?? "",
        address: j["address"] ?? "",
        city: j["city"] ?? "",
        phoneNumber: j["phoneNumber"] ?? "",
        latitude: (j["latitude"] as num).toDouble(),
        longitude: (j["longitude"] as num).toDouble(),
        averageRating: (j["averageRating"] as num?)?.toDouble() ?? 0,
        totalReviews: j["totalReviews"] ?? 0,
        distanceKm: (j["distanceKm"] as num?)?.toDouble(),
        isEmergency24h: j["isEmergency24h"] ?? false,
        hasHomeVisit: j["hasHomeVisit"] ?? false,
        imageUrl: j["imageUrl"],
        openTime: j["openTime"],
        closeTime: j["closeTime"],
      );
}

class Booking {
  final String id, bookingNumber, status, paymentStatus;
  final DateTime scheduledAt;
  final double totalPrice;
  final String petName, clinicName, serviceName;
  final String? doctorName;
  Booking({
    required this.id,
    required this.bookingNumber,
    required this.status,
    required this.paymentStatus,
    required this.scheduledAt,
    required this.totalPrice,
    required this.petName,
    required this.clinicName,
    required this.serviceName,
    this.doctorName,
  });
  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j["id"].toString(),
        bookingNumber: j["bookingNumber"] ?? "",
        status: j["status"] ?? "Pending",
        paymentStatus: j["paymentStatus"] ?? "Unpaid",
        scheduledAt: DateTime.parse(j["scheduledAt"]),
        totalPrice: (j["totalPrice"] as num).toDouble(),
        petName: j["pet"]?["name"] ?? "",
        clinicName: j["clinic"]?["name"] ?? "",
        serviceName:
            j["service"]?["nameEn"] ?? j["service"]?["nameAr"] ?? "",
        doctorName: j["doctor"]?["fullName"],
      );
  String get statusLabel => switch (status) {
        "Pending" => "Pending",
        "Confirmed" => "Confirmed",
        "Completed" => "Completed",
        "Cancelled" => "Cancelled",
        "NoShow" => "No Show",
        _ => status,
      };
}

class AiMessage {
  final String sender, content;
  final DateTime sentAt;
  AiMessage({
    required this.sender,
    required this.content,
    required this.sentAt,
  });
  bool get isUser => sender == "User";
  factory AiMessage.fromJson(Map<String, dynamic> j) => AiMessage(
        sender: j["sender"] ?? "Ai",
        content: j["content"] ?? "",
        sentAt: DateTime.parse(j["sentAt"]),
      );
}
