import '../core/constants/blood_constants.dart';

class BloodCamp {
  const BloodCamp({
    required this.id,
    required this.title,
    required this.description,
    required this.purpose,
    required this.organizerId,
    required this.organizerName,
    required this.organizerVerified,
    required this.partnerBloodCentreId,
    required this.partnerBloodCentreName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.venue,
    required this.address,
    required this.city,
    required this.distanceKm,
    required this.contactPhone,
    required this.capacity,
    required this.registrationDeadline,
    required this.status,
    this.posterLabel = 'Official Camp Banner (Demo)',
    this.hospitalPartnerInterest = false,
    this.isReported = false,
    this.registrations = const [],
  });

  final String id;
  final String title;
  final String description;
  final String purpose;
  final String organizerId;
  final String organizerName;
  final bool organizerVerified;
  final String partnerBloodCentreId;
  final String partnerBloodCentreName;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String venue;
  final String address;
  final String city;
  final double distanceKm;
  final String contactPhone;
  final int capacity;
  final DateTime registrationDeadline;
  final CampStatus status;
  final String posterLabel;
  final bool hospitalPartnerInterest;
  final bool isReported;
  final List<CampRegistration> registrations;

  int get registeredCount => registrations.length;
  int get attendedCount => registrations.where((r) => r.attended).length;

  BloodCamp copyWith({
    String? title,
    String? description,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? venue,
    String? address,
    int? capacity,
    CampStatus? status,
    bool? hospitalPartnerInterest,
    bool? isReported,
    List<CampRegistration>? registrations,
  }) {
    return BloodCamp(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      purpose: purpose,
      organizerId: organizerId,
      organizerName: organizerName,
      organizerVerified: organizerVerified,
      partnerBloodCentreId: partnerBloodCentreId,
      partnerBloodCentreName: partnerBloodCentreName,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      venue: venue ?? this.venue,
      address: address ?? this.address,
      city: city,
      distanceKm: distanceKm,
      contactPhone: contactPhone,
      capacity: capacity ?? this.capacity,
      registrationDeadline: registrationDeadline,
      status: status ?? this.status,
      posterLabel: posterLabel,
      hospitalPartnerInterest:
          hospitalPartnerInterest ?? this.hospitalPartnerInterest,
      isReported: isReported ?? this.isReported,
      registrations: registrations ?? this.registrations,
    );
  }
}

class CampRegistration {
  const CampRegistration({
    required this.donorId,
    required this.donorName,
    required this.bloodGroup,
    required this.phoneMasked,
    required this.registeredAt,
    this.attended = false,
  });

  final String donorId;
  final String donorName;
  final BloodGroup bloodGroup;
  final String phoneMasked;
  final DateTime registeredAt;
  final bool attended;

  CampRegistration copyWith({bool? attended}) {
    return CampRegistration(
      donorId: donorId,
      donorName: donorName,
      bloodGroup: bloodGroup,
      phoneMasked: phoneMasked,
      registeredAt: registeredAt,
      attended: attended ?? this.attended,
    );
  }
}
