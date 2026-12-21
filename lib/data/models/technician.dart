import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_utils.dart';

/// الفني / مقدم الخدمة. مستند technicians/{id} في Firestore.
///
/// [ownerId] هو uid بتاع صاحب البروفايل في Firebase Auth،
/// وده اللي firestore.rules بيعتمد عليه عشان يسمح للفني يعدّل بروفايله بس.
class Technician {
  const Technician({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.headline,
    this.bio = '',
    this.tag = '',
    this.categoryIds = const <String>[],
    this.skills = const <String>[],
    this.hourlyRate = 0,
    this.rating = 0,
    this.reviewsCount = 0,
    this.experienceYears = 0,
    this.completedJobs = 0,
    this.responseMinutes = 0,
    this.photoUrl,
    this.gallery = const <String>[],
    this.workingHours = const <String, String>{},
    this.area = '',
    this.isAvailableToday = false,
    this.isFastResponder = false,
    this.acceptsScheduled = false,
    this.isVerified = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;

  /// uid صاحب البروفايل (Firebase Auth).
  final String ownerId;
  final String name;

  /// الوصف القصير اللي بيظهر تحت الاسم (يساعد في السباكة...).
  final String headline;
  final String bio;
  final String tag;
  final List<String> categoryIds;
  final List<String> skills;
  final double hourlyRate;
  final double rating;
  final int reviewsCount;
  final int experienceYears;
  final int completedJobs;
  final int responseMinutes;
  final String? photoUrl;
  final List<String> gallery;

  /// ساعات العمل: {'السبت - الخميس': '8:00 ص - 6:00 م'}
  final Map<String, String> workingHours;
  final String area;
  final bool isAvailableToday;
  final bool isFastResponder;
  final bool acceptsScheduled;
  final bool isVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get experienceText =>
      experienceYears > 10 ? 'خبرة $experienceYears سنة' : 'خبرة $experienceYears سنوات';

  bool servesCategory(String categoryId) => categoryIds.contains(categoryId);

  factory Technician.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Technician.fromMap(doc.data() ?? const <String, dynamic>{}, id: doc.id);
  }

  factory Technician.fromMap(Map<String, dynamic> data, {String id = ''}) {
    return Technician(
      id: id.isEmpty ? stringFrom(data['id']) : id,
      ownerId: stringFrom(data['ownerId']),
      name: stringFrom(data['name']),
      headline: stringFrom(data['headline']),
      bio: stringFrom(data['bio']),
      tag: stringFrom(data['tag']),
      categoryIds: stringListFrom(data['categoryIds']),
      skills: stringListFrom(data['skills']),
      hourlyRate: doubleFrom(data['hourlyRate']),
      rating: doubleFrom(data['rating']),
      reviewsCount: intFrom(data['reviewsCount']),
      experienceYears: intFrom(data['experienceYears']),
      completedJobs: intFrom(data['completedJobs']),
      responseMinutes: intFrom(data['responseMinutes']),
      photoUrl: stringFrom(data['photoUrl']).isEmpty
          ? null
          : stringFrom(data['photoUrl']),
      gallery: stringListFrom(data['gallery']),
      workingHours: stringMapFrom(data['workingHours']),
      area: stringFrom(data['area']),
      isAvailableToday: boolFrom(data['isAvailableToday']),
      isFastResponder: boolFrom(data['isFastResponder']),
      acceptsScheduled: boolFrom(data['acceptsScheduled']),
      isVerified: boolFrom(data['isVerified']),
      createdAt: dateFrom(data['createdAt']),
      updatedAt: dateFrom(data['updatedAt']),
    );
  }

  Map<String, Object?> toFirestore() {
    return <String, Object?>{
      'ownerId': ownerId,
      'name': name,
      'headline': headline,
      'bio': bio,
      'tag': tag,
      'categoryIds': categoryIds,
      'skills': skills,
      'hourlyRate': hourlyRate,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'experienceYears': experienceYears,
      'completedJobs': completedJobs,
      'responseMinutes': responseMinutes,
      'photoUrl': photoUrl,
      'gallery': gallery,
      'workingHours': workingHours,
      'area': area,
      'isAvailableToday': isAvailableToday,
      'isFastResponder': isFastResponder,
      'acceptsScheduled': acceptsScheduled,
      'isVerified': isVerified,
      'createdAt':
          createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Technician copyWith({
    String? name,
    String? headline,
    String? bio,
    String? tag,
    List<String>? categoryIds,
    List<String>? skills,
    double? hourlyRate,
    double? rating,
    int? reviewsCount,
    int? experienceYears,
    int? completedJobs,
    int? responseMinutes,
    String? photoUrl,
    List<String>? gallery,
    Map<String, String>? workingHours,
    String? area,
    bool? isAvailableToday,
    bool? isFastResponder,
    bool? acceptsScheduled,
    bool? isVerified,
    DateTime? updatedAt,
  }) {
    return Technician(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      headline: headline ?? this.headline,
      bio: bio ?? this.bio,
      tag: tag ?? this.tag,
      categoryIds: categoryIds ?? this.categoryIds,
      skills: skills ?? this.skills,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      experienceYears: experienceYears ?? this.experienceYears,
      completedJobs: completedJobs ?? this.completedJobs,
      responseMinutes: responseMinutes ?? this.responseMinutes,
      photoUrl: photoUrl ?? this.photoUrl,
      gallery: gallery ?? this.gallery,
      workingHours: workingHours ?? this.workingHours,
      area: area ?? this.area,
      isAvailableToday: isAvailableToday ?? this.isAvailableToday,
      isFastResponder: isFastResponder ?? this.isFastResponder,
      acceptsScheduled: acceptsScheduled ?? this.acceptsScheduled,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
