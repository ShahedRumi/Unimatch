class University {
  final String id;
  final String universityName;

  final String? imageUrl;
  final String? location;
  final String? shortDetails;

  final Undergraduate? undergraduate;
  final Masters? masters;
  final SupportAndContact? supportAndContact;

  final List<ExtraSection>? extraSections;

  University({
    required this.id,
    required this.universityName,
    this.imageUrl,
    this.location,
    this.shortDetails,
    this.undergraduate,
    this.masters,
    this.supportAndContact,
    this.extraSections,
  });

  factory University.fromJson(Map<String, dynamic> json) {
    return University(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      universityName: json['universityName'] ?? '',
      imageUrl: json['imageUrl'],
      location: json['location'],
      shortDetails: json['shortDetails'],

      undergraduate: (json['undergraduate'] is Map<String, dynamic>)
          ? Undergraduate.fromJson(json['undergraduate'])
          : null,

      masters: (json['masters'] is Map<String, dynamic>)
          ? Masters.fromJson(json['masters'])
          : null,

      supportAndContact: (json['supportAndContact'] is Map<String, dynamic>)
          ? SupportAndContact.fromJson(json['supportAndContact'])
          : null,

      extraSections: (json['extraSections'] is List)
          ? (json['extraSections'] as List)
          .whereType<Map<String, dynamic>>()
          .map(ExtraSection.fromJson)
          .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'universityName': universityName,
    'imageUrl': imageUrl,
    'location': location,
    'shortDetails': shortDetails,
    'undergraduate': undergraduate?.toJson(),
    'masters': masters?.toJson(),
    'supportAndContact': supportAndContact?.toJson(),
    'extraSections': (extraSections ?? []).map((e) => e.toJson()).toList(),
  };
}

class Undergraduate {
  final String? sscResult;
  final String? hscResult;
  final String? englishScore;
  final String? applicationFee;
  final String? applicationDeadlines;
  final String? tuitionFee;

  Undergraduate({
    this.sscResult,
    this.hscResult,
    this.englishScore,
    this.applicationFee,
    this.applicationDeadlines,
    this.tuitionFee,
  });

  factory Undergraduate.fromJson(Map<String, dynamic> json) {
    return Undergraduate(
      sscResult: json['sscResult'],
      hscResult: json['hscResult'],
      englishScore: json['englishScore'],
      applicationFee: json['applicationFee'],
      applicationDeadlines: json['applicationDeadlines'],
      tuitionFee: json['tuitionFee'],
    );
  }

  Map<String, dynamic> toJson() => {
    'sscResult': sscResult,
    'hscResult': hscResult,
    'englishScore': englishScore,
    'applicationFee': applicationFee,
    'applicationDeadlines': applicationDeadlines,
    'tuitionFee': tuitionFee,
  };
}

class Masters {
  final String? sscResult;
  final String? hscResult;
  final String? bscResult;
  final String? englishScore;
  final String? applicationFee;
  final String? applicationDeadlines;
  final String? tuitionFee;

  Masters({
    this.sscResult,
    this.hscResult,
    this.bscResult,
    this.englishScore,
    this.applicationFee,
    this.applicationDeadlines,
    this.tuitionFee,
  });

  factory Masters.fromJson(Map<String, dynamic> json) {
    return Masters(
      sscResult: json['sscResult'],
      hscResult: json['hscResult'],
      bscResult: json['bscResult'],
      englishScore: json['englishScore'],
      applicationFee: json['applicationFee'],
      applicationDeadlines: json['applicationDeadlines'],
      tuitionFee: json['tuitionFee'],
    );
  }

  Map<String, dynamic> toJson() => {
    'sscResult': sscResult,
    'hscResult': hscResult,
    'bscResult': bscResult,
    'englishScore': englishScore,
    'applicationFee': applicationFee,
    'applicationDeadlines': applicationDeadlines,
    'tuitionFee': tuitionFee,
  };
}

class SupportAndContact {
  final String? email;
  final String? phone;
  final String? whatsapp;
  final String? website;
  final String? officeAddress;
  final String? note;

  SupportAndContact({
    this.email,
    this.phone,
    this.whatsapp,
    this.website,
    this.officeAddress,
    this.note,
  });

  factory SupportAndContact.fromJson(Map<String, dynamic> json) {
    return SupportAndContact(
      email: json['email'],
      phone: json['phone'],
      whatsapp: json['whatsapp'],
      website: json['website'],
      officeAddress: json['officeAddress'],
      note: json['note'],
    );
  }

  Map<String, dynamic> toJson() => {
    'email': email,
    'phone': phone,
    'whatsapp': whatsapp,
    'website': website,
    'officeAddress': officeAddress,
    'note': note,
  };
}

class ExtraSection {
  final String? header;
  final List<SectionItem>? items;

  ExtraSection({this.header, this.items});

  factory ExtraSection.fromJson(Map<String, dynamic> json) {
    return ExtraSection(
      header: json['header'],
      items: (json['items'] is List)
          ? (json['items'] as List)
          .whereType<Map<String, dynamic>>()
          .map(SectionItem.fromJson)
          .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'header': header,
    'items': (items ?? []).map((e) => e.toJson()).toList(),
  };
}

class SectionItem {
  final String? label;
  final String? value;

  SectionItem({this.label, this.value});

  factory SectionItem.fromJson(Map<String, dynamic> json) {
    return SectionItem(
      label: json['label'],
      value: json['value'],
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'value': value,
  };
}
