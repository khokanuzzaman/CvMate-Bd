import 'dart:typed_data';

import 'package:careermatebd/core/errors/failure.dart';
import 'package:careermatebd/core/utils/result.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/features/cv_import/data/cv_pdf_source.dart';
import 'package:careermatebd/shared/models/ai/cv_import_result.dart';
import 'package:careermatebd/shared/services/ai/ai_career_service.dart';

/// A picked PDF of [sizeBytes] whose text is [text].
class FakePdfSource implements CvPdfSource {
  FakePdfSource({this.text = '', this.sizeBytes = 1000});

  String text;
  int sizeBytes;
  int extractCalls = 0;

  @override
  Future<PickedPdf?> pick() async =>
      PickedPdf(sizeBytes: sizeBytes, readBytes: () async => Uint8List(0));

  @override
  Future<String> extractText(Uint8List bytes) async {
    extractCalls++;
    return text;
  }
}

/// Answers `importCv` with [result] (or [failure]); nothing else is used.
class FakeImportAi implements AiCareerService {
  FakeImportAi({this.result, this.failure});

  CvImportResult? result;
  Failure? failure;
  final List<String> texts = [];

  @override
  Future<Result<CvImportResult>> importCv({required String cvText}) async {
    texts.add(cvText);
    if (failure case final error?) {
      return FailureResult(error);
    }
    return Success(result!);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Enough real-looking CV text to pass the picture check.
final String cvText = [
  'Ayesha Rahman',
  'Staff Nurse',
  'ayesha@example.com',
  'Experience',
  'Staff Nurse, Dhaka Medical College Hospital, Jan 2021 - Present',
  '- Monitored vital signs and cared for patients on a busy medical ward',
  'Skills: Patient care, IV therapy',
].join('\n');

/// An imported CV with two flagged fields.
CvImportResult importedCv() => CvImportResult(
  profile: CvProfile.empty().copyWith(
    id: 'imported',
    personalInfo: const PersonalInfo(
      fullName: 'Ayesha Rahman',
      desiredRole: 'Staff Nurse',
      email: 'ayesha@example.com',
    ),
    experiences: const [
      ExperienceInfo(id: 'job1', companyName: 'Clinic A', startDate: '2021'),
      ExperienceInfo(id: 'job2', companyName: 'Clinic B', startDate: '2019'),
    ],
  ),
  lowConfidence: const {'personalInfo.desiredRole', 'experiences.1.startDate'},
);
