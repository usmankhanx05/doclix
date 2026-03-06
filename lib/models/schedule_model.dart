class ScheduleModel {
  final String id;
  final String doctorId;
  final DateTime dateTime;
  final bool isAvailable;

  ScheduleModel({
    required this.id,
    required this.doctorId,
    required this.dateTime,
    required this.isAvailable,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String,
      dateTime: DateTime.parse(json['date_time'] as String),
      isAvailable: json['is_available'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctor_id': doctorId,
      'date_time': dateTime.toIso8601String(),
      'is_available': isAvailable,
    };
  }
}