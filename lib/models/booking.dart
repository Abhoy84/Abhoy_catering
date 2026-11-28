import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id;
  final String eventType;
  final String serviceType;
  final Map<String, int> selectedMenuItems;
  final int guestCount;
  final DateTime eventDate;
  final String mealCategory; // breakfast, lunch, dinner
  final String venueAddress;
  final String pincode;
  final DateTime createdAt;
  final String status; // pending, confirmed, cancelled
  final String? customerName;
  final String? customerPhone;
  final String? customerEmail;

  Booking({
    required this.id,
    required this.eventType,
    required this.serviceType,
    required this.selectedMenuItems,
    required this.guestCount,
    required this.eventDate,
    required this.mealCategory,
    required this.venueAddress,
    required this.pincode,
    required this.createdAt,
    this.status = 'pending',
    this.customerName,
    this.customerPhone,
    this.customerEmail,
  });

  // Convert Booking to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'eventType': eventType,
      'serviceType': serviceType,
      'selectedMenuItems': selectedMenuItems,
      'guestCount': guestCount,
      'eventDate': Timestamp.fromDate(eventDate),
      'mealCategory': mealCategory,
      'venueAddress': venueAddress,
      'pincode': pincode,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
    };
  }

  // Create Booking from Firestore document. Tolerates missing or
  // unexpectedly typed fields so one bad document can't break a list.
  factory Booking.fromMap(Map<String, dynamic> map, String documentId) {
    final rawItems = map['selectedMenuItems'];
    return Booking(
      id: documentId,
      eventType: map['eventType']?.toString() ?? '',
      serviceType: map['serviceType']?.toString() ?? '',
      selectedMenuItems: rawItems is Map
          ? rawItems.map(
              (k, v) => MapEntry(k.toString(), v is num ? v.toInt() : 0),
            )
          : <String, int>{},
      guestCount: (map['guestCount'] as num?)?.toInt() ?? 0,
      eventDate: _toDate(map['eventDate']),
      mealCategory: map['mealCategory']?.toString() ?? '',
      venueAddress: map['venueAddress']?.toString() ?? '',
      pincode: map['pincode']?.toString() ?? '',
      createdAt: _toDate(map['createdAt']),
      status: map['status']?.toString() ?? 'pending',
      customerName: map['customerName'] as String?,
      customerPhone: map['customerPhone'] as String?,
      customerEmail: map['customerEmail'] as String?,
    );
  }

  static DateTime _toDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime(1970);
    return DateTime(1970);
  }

  // Create a copy with updated fields
  Booking copyWith({
    String? id,
    String? eventType,
    String? serviceType,
    Map<String, int>? selectedMenuItems,
    int? guestCount,
    DateTime? eventDate,
    String? mealCategory,
    String? venueAddress,
    String? pincode,
    DateTime? createdAt,
    String? status,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
  }) {
    return Booking(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      serviceType: serviceType ?? this.serviceType,
      selectedMenuItems: selectedMenuItems ?? this.selectedMenuItems,
      guestCount: guestCount ?? this.guestCount,
      eventDate: eventDate ?? this.eventDate,
      mealCategory: mealCategory ?? this.mealCategory,
      venueAddress: venueAddress ?? this.venueAddress,
      pincode: pincode ?? this.pincode,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
    );
  }
}
