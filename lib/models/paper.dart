import 'dart:convert';

class Paper {
  final String id;
  final String title;
  final String branch;
  final String subject;
  final int year;
  final int semester;
  final String examType;
  final String fileUrl;

  Paper({
    required this.id,
    required this.title,
    required this.branch,
    required this.subject,
    required this.year,
    required this.semester,
    required this.examType,
    required this.fileUrl,
  });

  factory Paper.fromJson(Map<String, dynamic> j) {
    return Paper(
      id: j['id'].toString(),
      title: j['title'] ?? '',
      branch: j['branch'] ?? '',
      subject: j['subject'] ?? '',
      year: j['year'] is int ? j['year'] : int.tryParse('${j['year']}') ?? 0,
      semester: j['semester'] is int ? j['semester'] : int.tryParse('${j['semester']}') ?? 0,
      examType: j['exam_type'] ?? j['examType'] ?? '',
      fileUrl: j['file_url'] ?? j['fileUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'branch': branch,
        'subject': subject,
        'year': year,
        'semester': semester,
        'exam_type': examType,
        'file_url': fileUrl,
      };
}
