import 'package:caregiver_care/models/burnout_assessment.dart';
import 'package:caregiver_care/models/care_task.dart';
import 'package:caregiver_care/models/community_post.dart';
import 'package:caregiver_care/models/respite_session.dart';
import 'package:caregiver_care/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatters', () {
    test('formats calendar dates and clocks', () {
      expect(formatDate(DateTime(2026, 12, 31)), 'Dec 31, 2026');
      expect(formatClock(0, 0), '12:00 AM');
      expect(formatClock(9, 5), '9:05 AM');
      expect(formatClock(12, 30), '12:30 PM');
      expect(formatClock(23, 59), '11:59 PM');
      expect(
        formatDateWithWeekday(DateTime(2026, 12, 31), hour: 10, minute: 0),
        'Thu, Dec 31, 2026 · 10:00 AM',
      );
    });

    test('greets according to the time of day', () {
      expect(greetingForHour(3), 'Good night');
      expect(greetingForHour(8), 'Good morning');
      expect(greetingForHour(14), 'Good afternoon');
      expect(greetingForHour(20), 'Good evening');
    });

    test('formats lead times and durations in friendly language', () {
      expect(formatLeadTime(15), '15 min before');
      expect(formatLeadTime(60), '1 hour before');
      expect(formatLeadTime(120), '2 hours before');
      expect(formatLeadTime(1440), '1 day before');
      expect(formatDurationMinutes(45), '45 min');
      expect(formatDurationMinutes(60), '1 hr');
      expect(formatDurationMinutes(95), '1 hr 35 min');
      expect(formatDurationMinutes(120), '2 hrs');
    });

    test('builds initials and relative timestamps', () {
      expect(initialsFor('Hannah M.'), 'HM');
      expect(initialsFor('Alex'), 'AL');
      expect(initialsFor('  '), '?');

      final now = DateTime(2026, 12, 31, 12);
      expect(relativeTime(now.subtract(const Duration(seconds: 10)), now: now),
          'just now');
      expect(relativeTime(now.subtract(const Duration(minutes: 12)), now: now),
          '12m ago');
      expect(relativeTime(now.subtract(const Duration(hours: 3)), now: now),
          '3h ago');
      expect(relativeTime(now.subtract(const Duration(days: 2)), now: now),
          '2d ago');
      expect(
        relativeTime(now.subtract(const Duration(days: 30)), now: now),
        'Dec 1, 2026',
      );
    });
  });

  group('BurnoutAssessment scoring', () {
    test('low support level for everyday balance', () {
      final result = BurnoutAssessment.evaluate(const [0, 0, 1, 0, 0]);
      expect(result.score, 1);
      expect(result.maxScore, 15);
      expect(result.level, WellbeingSupportLevel.low);
      expect(result.label, 'Everyday Balance');
      expect(result.disclaimer, BurnoutAssessment.nonDiagnosticDisclaimer);
    });

    test('moderate support level when carrying a lot', () {
      final result = BurnoutAssessment.evaluate(const [1, 2, 2, 2, 1]);
      expect(result.score, 8);
      expect(result.level, WellbeingSupportLevel.moderate);
      expect(result.label, 'Extra Rest Helpful');
    });

    test('elevated support level for heavier periods', () {
      final result = BurnoutAssessment.evaluate(const [3, 3, 2, 3, 2]);
      expect(result.score, 13);
      expect(result.level, WellbeingSupportLevel.elevated);
      expect(result.label, 'Support Recommended');
    });

    test('handles unanswered questions and clamps out-of-range values', () {
      final unanswered = BurnoutAssessment.evaluate(const [null, null, null, null, null]);
      expect(unanswered.score, 0);
      expect(unanswered.level, WellbeingSupportLevel.low);

      // 99 clamps to 3, -5 clamps to 0, and the explicit 3 also counts.
      final clamped = BurnoutAssessment.evaluate(const [99, -5, 3, 0, 0]);
      expect(clamped.score, 6);
      expect(clamped.maxScore, 15);
    });

    test('disclaimer clearly states it is not a diagnosis', () {
      expect(
        BurnoutAssessment.nonDiagnosticDisclaimer,
        contains('not a medical diagnosis'),
      );
    });
  });

  group('model JSON round-trips', () {
    test('RespiteSession survives encode/decode', () {
      final session = RespiteSession(
        id: 'r1',
        breakType: 'Short Break',
        date: DateTime(2026, 6, 15),
        startHour: 9,
        startMinute: 30,
        status: RespiteStatus.completed,
        notes: 'Bring tea',
        provider: 'Maya',
        location: 'Home',
      );
      final decoded = RespiteSession.fromJson(session.toJson())!;
      expect(decoded.id, 'r1');
      expect(decoded.breakType, 'Short Break');
      expect(decoded.date, DateTime(2026, 6, 15));
      expect(decoded.startHour, 9);
      expect(decoded.startMinute, 30);
      expect(decoded.status, RespiteStatus.completed);
      expect(decoded.notes, 'Bring tea');
      expect(decoded.startsAt, DateTime(2026, 6, 15, 9, 30));
    });

    test('RespiteSession rejects malformed JSON', () {
      expect(RespiteSession.fromJson(const {'id': 'x'}), isNull);
      expect(
        RespiteSession.fromJson(const {
          'id': 'x',
          'breakType': 'Short Break',
          'date': 'not-a-date',
          'startHour': 9,
          'startMinute': 0,
        }),
        isNull,
      );
    });

    test('CareTask and FamilyMember survive encode/decode', () {
      final task = CareTask(
        id: 't1',
        title: 'Medication',
        description: 'Morning tablets',
        date: DateTime(2026, 6, 15, 14, 45),
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
        assigneeId: 'jordan',
      );
      final decoded = CareTask.fromJson(task.toJson())!;
      expect(decoded.id, 't1');
      expect(decoded.title, 'Medication');
      expect(decoded.date, DateTime(2026, 6, 15));
      expect(decoded.priority, TaskPriority.high);
      expect(decoded.status, TaskStatus.inProgress);
      expect(decoded.assigneeId, 'jordan');
      expect(decoded.priorityLabel, 'High');
      expect(decoded.statusLabel, 'In Progress');

      final member = FamilyMember.fromJson(
        const FamilyMember(id: 'me', name: 'You', role: 'Primary', isSelf: true)
            .toJson(),
      )!;
      expect(member.isSelf, isTrue);
    });

    test('CommunityPost survives encode/decode with comments and reactions', () {
      final post = CommunityPost(
        id: 'p1',
        author: 'Alex',
        category: 'Support',
        title: 'Hello',
        body: 'A kind note',
        createdAt: DateTime(2026, 6, 15, 8),
        isMine: true,
        helpfulCount: 4,
        isMarkedHelpful: true,
        careCount: 2,
        isSendingCare: true,
        comments: [
          PostComment(
            id: 'c1',
            author: 'Jordan',
            message: 'Thank you',
            createdAt: DateTime(2026, 6, 15, 9),
          ),
        ],
      );
      final decoded = CommunityPost.fromJson(post.toJson())!;
      expect(decoded.author, 'Alex');
      expect(decoded.isMine, isTrue);
      expect(decoded.helpfulCount, 4);
      expect(decoded.isMarkedHelpful, isTrue);
      expect(decoded.careCount, 2);
      expect(decoded.isSendingCare, isTrue);
      expect(decoded.comments, hasLength(1));
      expect(decoded.comments.first.message, 'Thank you');
      expect(decoded.comments.first.author, 'Jordan');
    });

    test('AssessmentRecord recalculates its result and persists answers', () {
      final record = AssessmentRecord(
        id: 'a1',
        takenAt: DateTime(2026, 6, 15, 18, 5),
        answers: const [2, 2, 2, 2, 2],
      );
      final decoded = AssessmentRecord.fromJson(record.toJson())!;
      expect(decoded.id, 'a1');
      expect(decoded.answers, [2, 2, 2, 2, 2]);
      expect(decoded.takenAt, DateTime(2026, 6, 15, 18, 5));
      expect(decoded.result.score, 10);
      expect(decoded.result.level, WellbeingSupportLevel.moderate);

      expect(AssessmentRecord.fromJson(const {'id': 'a'}), isNull);
      expect(
        AssessmentRecord.fromJson(const {
          'id': 'a',
          'takenAt': '2026-06-15T18:05:00.000',
          'answers': <int>[],
        }),
        isNull,
      );
    });
  });
}
