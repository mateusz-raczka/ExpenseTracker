class AuditableEntity {
  final String createdBy;
  final String? lastModifiedBy;
  final DateTime createdDate;
  final DateTime? lastModifiedDate;

  AuditableEntity({
    required this.createdBy,
    this.lastModifiedBy,
    required this.createdDate,
    this.lastModifiedDate,
  });

  factory AuditableEntity.fromJson(Map<String, dynamic> json) {
    return AuditableEntity(
      createdBy: json['createdBy'],
      lastModifiedBy: json['lastModifiedBy'],
      createdDate: DateTime.parse(json['createdDate']),
      lastModifiedDate: json['lastModifiedDate'] != null
          ? DateTime.parse(json['lastModifiedDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'createdBy': createdBy,
      'lastModifiedBy': lastModifiedBy,
      'createdDate': createdDate.toIso8601String(),
      'lastModifiedDate': lastModifiedDate?.toIso8601String(),
    };
  }
}