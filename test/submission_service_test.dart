import 'package:flutter_test/flutter_test.dart';
import 'package:foxplay/submission_service.dart';

void main() {
  test('submission status uses pending review for unknown values', () {
    expect(
      ApkSubmission.statusFromString('pending_review'),
      SubmissionStatus.pendingReview,
    );
    expect(
      ApkSubmission.statusFromString('unexpected'),
      SubmissionStatus.pendingReview,
    );
  });

  test('submission status maps review states', () {
    expect(ApkSubmission.statusFromString('in_review'), SubmissionStatus.inReview);
    expect(ApkSubmission.statusFromString('rejected'), SubmissionStatus.rejected);
    expect(ApkSubmission.statusFromString('approved'), SubmissionStatus.approved);
  });

  test('APK submission size limit is 2 GB', () {
    expect(SubmissionService.maxApkBytes, 2 * 1024 * 1024 * 1024);
  });
}
