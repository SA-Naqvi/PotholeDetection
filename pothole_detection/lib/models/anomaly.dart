import 'package:equatable/equatable.dart';

enum SeverityLevel { low, medium, high }

enum AnomalyStatus { pending, inspected, fixed, falsePositive }

extension SeverityLevelExt on SeverityLevel {
  String get label {
    switch (this) {
      case SeverityLevel.low:
        return 'LOW';
      case SeverityLevel.medium:
        return 'MEDIUM';
      case SeverityLevel.high:
        return 'HIGH';
    }
  }

  static SeverityLevel fromConfidence(double confidence) {
    if (confidence >= 0.80) return SeverityLevel.high;
    if (confidence >= 0.60) return SeverityLevel.medium;
    return SeverityLevel.low;
  }

  static SeverityLevel fromString(String s) {
    switch (s.toLowerCase()) {
      case 'high':
        return SeverityLevel.high;
      case 'medium':
        return SeverityLevel.medium;
      default:
        return SeverityLevel.low;
    }
  }
}

extension AnomalyStatusExt on AnomalyStatus {
  String get label {
    switch (this) {
      case AnomalyStatus.pending:
        return 'Pending';
      case AnomalyStatus.inspected:
        return 'Inspected';
      case AnomalyStatus.fixed:
        return 'Fixed';
      case AnomalyStatus.falsePositive:
        return 'False Positive';
    }
  }

  String get dbValue {
    switch (this) {
      case AnomalyStatus.pending:
        return 'pending';
      case AnomalyStatus.inspected:
        return 'inspected';
      case AnomalyStatus.fixed:
        return 'fixed';
      case AnomalyStatus.falsePositive:
        return 'false_positive';
    }
  }

  static AnomalyStatus fromString(String s) {
    switch (s) {
      case 'inspected':
        return AnomalyStatus.inspected;
      case 'fixed':
        return AnomalyStatus.fixed;
      case 'false_positive':
        return AnomalyStatus.falsePositive;
      default:
        return AnomalyStatus.pending;
    }
  }
}

class Anomaly extends Equatable {
  final String id;
  final String detectionType;
  final double confidence;
  final double latitude;
  final double longitude;
  final double? heading;
  final double? speed;
  final String timestamp;
  final String? workerId;
  final AnomalyStatus status;
  final String? photoPath;
  final String createdAt;
  final SeverityLevel severity;
  final double? area;
  final String? filename;

  const Anomaly({
    required this.id,
    required this.detectionType,
    required this.confidence,
    required this.latitude,
    required this.longitude,
    this.heading,
    this.speed,
    required this.timestamp,
    this.workerId,
    this.status = AnomalyStatus.pending,
    this.photoPath,
    required this.createdAt,
    required this.severity,
    this.area,
    this.filename,
  });

  factory Anomaly.fromMap(Map<String, dynamic> map) {
    return Anomaly(
      id: map['id'] as String,
      detectionType: map['detection_type'] as String,
      confidence: (map['confidence'] as num).toDouble(),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      heading: map['heading'] != null
          ? (map['heading'] as num).toDouble()
          : null,
      speed:
          map['speed'] != null ? (map['speed'] as num).toDouble() : null,
      timestamp: map['timestamp'] as String,
      workerId: map['worker_id'] as String?,
      status: AnomalyStatusExt.fromString(
          map['status'] as String? ?? 'pending'),
      photoPath: map['photo_path'] as String?,
      createdAt: map['created_at'] as String,
      severity: SeverityLevelExt.fromString(
          map['severity'] as String? ?? 'low'),
      area: map['area'] != null ? (map['area'] as num).toDouble() : null,
      filename: map['filename'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'detection_type': detectionType,
      'confidence': confidence,
      'latitude': latitude,
      'longitude': longitude,
      'heading': heading,
      'speed': speed,
      'timestamp': timestamp,
      'worker_id': workerId,
      'status': status.dbValue,
      'photo_path': photoPath,
      'created_at': createdAt,
      'severity': severity.label.toLowerCase(),
      'area': area,
      'filename': filename,
    };
  }

  Anomaly copyWith({
    String? id,
    String? detectionType,
    double? confidence,
    double? latitude,
    double? longitude,
    double? heading,
    double? speed,
    String? timestamp,
    String? workerId,
    AnomalyStatus? status,
    String? photoPath,
    String? createdAt,
    SeverityLevel? severity,
    double? area,
    String? filename,
  }) {
    return Anomaly(
      id: id ?? this.id,
      detectionType: detectionType ?? this.detectionType,
      confidence: confidence ?? this.confidence,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      heading: heading ?? this.heading,
      speed: speed ?? this.speed,
      timestamp: timestamp ?? this.timestamp,
      workerId: workerId ?? this.workerId,
      status: status ?? this.status,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      severity: severity ?? this.severity,
      area: area ?? this.area,
      filename: filename ?? this.filename,
    );
  }

  @override
  List<Object?> get props => [id, status, confidence, latitude, longitude];
}
