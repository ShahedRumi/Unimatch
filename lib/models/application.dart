import 'file_item.dart';
import 'university.dart';

class Application {
  final String id;
  final University? university;

  final String name;
  final String? shortDescription;
  final int? age;

  final ContactInfo? contactInfo;

  final String? sscResult;
  final int? sscPassingYear;
  final FileItem? sscTranscript;

  final String? hscResult;
  final int? hscPassingYear;
  final FileItem? hscTranscript;

  final String? bachelorResult;
  final FileItem? bachelorTranscript;

  final String? ieltsScore;
  final FileItem? ieltsPdf;

  final List<FileItem> recommendationLetters;
  final FileItem? sop;

  final FileItem? scholarshipApplication;
  final List<FileItem> achievements;

  final String? status;
  final String? notes;

  final DateTime? createdAt;

  Application({
    required this.id,
    required this.name,
    this.university,
    this.shortDescription,
    this.age,
    this.contactInfo,
    this.sscResult,
    this.sscPassingYear,
    this.sscTranscript,
    this.hscResult,
    this.hscPassingYear,
    this.hscTranscript,
    this.bachelorResult,
    this.bachelorTranscript,
    this.ieltsScore,
    this.ieltsPdf,
    this.recommendationLetters = const [],
    this.sop,
    this.scholarshipApplication,
    this.achievements = const [],
    this.status,
    this.notes,
    this.createdAt,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      shortDescription: json['shortDescription'],
      age: (json['age'] is num) ? (json['age'] as num).toInt() : null,

      university: (json['university'] is Map<String, dynamic>)
          ? University.fromJson(json['university'])
          : null,

      contactInfo: (json['contactInfo'] is Map<String, dynamic>)
          ? ContactInfo.fromJson(json['contactInfo'])
          : null,

      sscResult: json['sscResult'],
      sscPassingYear: (json['sscPassingYear'] is num)
          ? (json['sscPassingYear'] as num).toInt()
          : null,
      sscTranscript: (json['sscTranscript'] is Map<String, dynamic>)
          ? FileItem.fromJson(json['sscTranscript'])
          : null,

      hscResult: json['hscResult'],
      hscPassingYear: (json['hscPassingYear'] is num)
          ? (json['hscPassingYear'] as num).toInt()
          : null,
      hscTranscript: (json['hscTranscript'] is Map<String, dynamic>)
          ? FileItem.fromJson(json['hscTranscript'])
          : null,

      bachelorResult: json['bachelorResult'],
      bachelorTranscript: (json['bachelorTranscript'] is Map<String, dynamic>)
          ? FileItem.fromJson(json['bachelorTranscript'])
          : null,

      ieltsScore: json['ieltsScore'],
      ieltsPdf: (json['ieltsPdf'] is Map<String, dynamic>)
          ? FileItem.fromJson(json['ieltsPdf'])
          : null,

      recommendationLetters: (json['recommendationLetters'] is List)
          ? (json['recommendationLetters'] as List)
          .whereType<Map<String, dynamic>>()
          .map(FileItem.fromJson)
          .toList()
          : const [],

      sop: (json['sop'] is Map<String, dynamic>) ? FileItem.fromJson(json['sop']) : null,

      scholarshipApplication: (json['scholarshipApplication'] is Map<String, dynamic>)
          ? FileItem.fromJson(json['scholarshipApplication'])
          : null,

      achievements: (json['achievements'] is List)
          ? (json['achievements'] as List)
          .whereType<Map<String, dynamic>>()
          .map(FileItem.fromJson)
          .toList()
          : const [],

      status: json['status'],
      notes: json['notes'],
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'shortDescription': shortDescription,
    'age': age,
    'contactInfo': contactInfo?.toJson(),

    'sscResult': sscResult,
    'sscPassingYear': sscPassingYear,
    'sscTranscript': sscTranscript?.toJson(),

    'hscResult': hscResult,
    'hscPassingYear': hscPassingYear,
    'hscTranscript': hscTranscript?.toJson(),

    'bachelorResult': bachelorResult,
    'bachelorTranscript': bachelorTranscript?.toJson(),

    'ieltsScore': ieltsScore,
    'ieltsPdf': ieltsPdf?.toJson(),

    'recommendationLetters': recommendationLetters.map((e) => e.toJson()).toList(),
    'sop': sop?.toJson(),

    'scholarshipApplication': scholarshipApplication?.toJson(),
    'achievements': achievements.map((e) => e.toJson()).toList(),
  };
}

class ContactInfo {
  final String? email;
  final String? phone;
  final String? whatsapp;

  ContactInfo({this.email, this.phone, this.whatsapp});

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      email: json['email'],
      phone: json['phone'],
      whatsapp: json['whatsapp'],
    );
  }

  Map<String, dynamic> toJson() => {
    'email': email,
    'phone': phone,
    'whatsapp': whatsapp,
  };
}
