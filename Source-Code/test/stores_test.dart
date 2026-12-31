import 'package:caregiver_care/models/burnout_assessment.dart';
import 'package:caregiver_care/models/care_task.dart';
import 'package:caregiver_care/models/respite_session.dart';
import 'package:caregiver_care/providers/app_data.dart';
import 'package:caregiver_care/providers/app_settings.dart';
import 'package:caregiver_care/providers/community_store.dart';
import 'package:caregiver_care/providers/respite_store.dart';
import 'package:caregiver_care/providers/task_store.dart';
import 'package:caregiver_care/providers/wellbeing_store.dart';
import 'package:caregiver_care/services/local_store.dart';
import 'package:caregiver_care/services/respite_reminder_service.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await resetAppData();
  });

  group('LocalStore', () {
    test('returns an empty list for corrupted or missing JSON', () async {
      SharedPreferences.setMockInitialValues({'demo': 'not-json', 'obj': '{}'});
      final prefs = await SharedPreferences.getInstance();
      final store = LocalStore(prefs);
      expect(store.getJsonList('missing'), isEmpty);
      expect(store.getJsonList('demo'), isEmpty);
      expect(store.getJsonList('obj'), isEmpty);
      expect(store.hasKey('demo'), isTrue);
    });
  });

  group('AppSettings', () {
    test('starts with sensible defaults', () {
      expect(appSettings.displayName, 'Alex');
      expect(appSettings.themeMode, ThemeMode.system);
      expect(appSettings.respiteReminders, isTrue);
      expect(appSettings.reminderLeadMinutes, 30);
      expect(appSettings.communityNotifications, isFalse);
      expect(appSettings.shareProfileInCommunity, isFalse);
    });

    test('persists profile, theme, reminder and privacy settings', () async {
      appSettings.updateDisplayName('  Priya  ');
      appSettings.setThemeMode(ThemeMode.dark);
      appSettings.setMedicationReminders(false);
      appSettings.setCommunityNotifications(true);
      appSettings.setRespiteReminders(false);
      appSettings.setReminderLeadMinutes(60);
      appSettings.setReminderSound(false);
      appSettings.setReminderVibration(false);
      appSettings.setShareProfileInCommunity(true);
      appSettings.setShowCareSchedule(true);

      await bootstrapAppData();

      expect(appSettings.displayName, 'Priya');
      expect(appSettings.themeMode, ThemeMode.dark);
      expect(appSettings.medicationReminders, isFalse);
      expect(appSettings.communityNotifications, isTrue);
      expect(appSettings.respiteReminders, isFalse);
      expect(appSettings.reminderLeadMinutes, 60);
      expect(appSettings.reminderSound, isFalse);
      expect(appSettings.reminderVibration, isFalse);
      expect(appSettings.shareProfileInCommunity, isTrue);
      expect(appSettings.showCareSchedule, isTrue);
    });

    test('ignores empty names and invalid lead times', () {
      appSettings.updateDisplayName('   ');
      expect(appSettings.displayName, 'Alex');
      appSettings.setReminderLeadMinutes(7);
      expect(appSettings.reminderLeadMinutes, 30);
    });
  });

  group('RespiteStore', () {
    test('seeds upcoming, completed and cancelled sessions', () {
      expect(respiteStore.upcoming, hasLength(3));
      expect(respiteStore.completed, hasLength(2));
      expect(respiteStore.cancelled, hasLength(1));
      expect(respiteStore.nextUpcoming, isNotNull);
      // Upcoming sessions are sorted soonest first.
      final upcoming = respiteStore.upcoming;
      expect(
        upcoming.first.startsAt.isBefore(upcoming.last.startsAt),
        isTrue,
      );
    });

    test('adds, edits, changes status and deletes sessions persistently',
        () async {
      final date = DateTime.now().add(const Duration(days: 4));
      final added = respiteStore.addSession(
        breakType: 'Companion Visit',
        date: date,
        startHour: 15,
        startMinute: 45,
        notes: '  Tea in the garden  ',
      );
      expect(respiteStore.byId(added.id)?.notes, 'Tea in the garden');
      expect(respiteStore.upcoming, hasLength(4));

      respiteStore.updateSession(
        added.id,
        breakType: 'Overnight Relief',
        date: date,
        startHour: 20,
        startMinute: 0,
        notes: '   ',
      );
      expect(respiteStore.byId(added.id)?.breakType, 'Overnight Relief');
      expect(respiteStore.byId(added.id)?.startHour, 20);
      expect(respiteStore.byId(added.id)?.notes, isNull);

      respiteStore.setStatus(added.id, RespiteStatus.completed);
      expect(respiteStore.byId(added.id)?.status, RespiteStatus.completed);
      expect(respiteStore.completed, hasLength(3));
      expect(respiteStore.upcoming, hasLength(3));

      respiteStore.setStatus('seed_upcoming_1', RespiteStatus.cancelled);
      expect(respiteStore.byId('seed_upcoming_1')?.status,
          RespiteStatus.cancelled);
      expect(respiteStore.cancelled, hasLength(2));

      respiteStore.deleteSession('seed_upcoming_2');
      expect(respiteStore.byId('seed_upcoming_2'), isNull);

      // Simulate an app restart from the same on-device storage.
      await bootstrapAppData();
      expect(respiteStore.byId(added.id)?.breakType, 'Overnight Relief');
      expect(respiteStore.byId(added.id)?.status, RespiteStatus.completed);
      expect(respiteStore.byId('seed_upcoming_1')?.status,
          RespiteStatus.cancelled);
      expect(respiteStore.byId('seed_upcoming_2'), isNull);
      // Only the third seeded upcoming break remains.
      expect(respiteStore.upcoming, hasLength(1));
      expect(respiteStore.upcoming.single.id, 'seed_upcoming_3');
    });

    test('upcoming sessions remain sorted after adding an earlier break', () {
      final soon = DateTime.now().add(const Duration(hours: 1));
      respiteStore.addSession(
        breakType: 'Short Break',
        date: soon,
        startHour: soon.hour,
        startMinute: soon.minute,
      );
      expect(respiteStore.nextUpcoming?.breakType, 'Short Break');
    });
  });

  group('TaskStore', () {
    test('seeds tasks with family caregivers and resolves self label', () {
      expect(taskStore.tasks, hasLength(6));
      expect(taskStore.members.map((m) => m.id),
          containsAll(['me', 'jordan', 'maya', 'sam']));
      expect(taskStore.memberLabel('me', selfName: 'Priya'), 'Priya');
      expect(taskStore.memberLabel('me', selfName: '  '), 'You');
      expect(taskStore.memberLabel('jordan', selfName: 'Priya'), 'Jordan');
      expect(taskStore.memberLabel(null, selfName: 'Priya'), 'Unassigned');
      expect(taskStore.tasksDueOn(DateTime.now()), hasLength(3));
      expect(taskStore.upcomingTasks.every((t) => t.isActive), isTrue);
      expect(taskStore.completedTasks.every((t) => t.isCompleted), isTrue);
      expect(taskStore.completedCount, 2);
    });

    test('adds, assigns, updates, filters and deletes tasks persistently',
        () async {
      final today = DateTime.now();
      final added = taskStore.addTask(
        TaskDraft(
          title: '  Evening check-in  ',
          description: '  Call to say goodnight  ',
          date: today,
          priority: TaskPriority.high,
          status: TaskStatus.pending,
          assigneeId: 'sam',
        ),
      );
      expect(added.title, 'Evening check-in');
      expect(added.description, 'Call to say goodnight');
      expect(taskStore.tasksForMember('sam').map((t) => t.id),
          contains(added.id));
      expect(taskStore.tasksForStatus(TaskStatus.pending).length, 4);

      taskStore.setAssignee(added.id, 'jordan');
      expect(taskStore.memberById(taskStore.byId(added.id)?.assigneeId)?.name,
          'Jordan');
      taskStore.setAssignee(added.id, null);
      expect(taskStore.tasks.firstWhere((t) => t.id == added.id).assigneeId,
          isNull);

      taskStore.updateTask(
        added.id,
        TaskDraft(
          title: 'Night check-in',
          description: 'Call at 8pm',
          date: today,
          priority: TaskPriority.low,
          status: TaskStatus.inProgress,
          assigneeId: 'maya',
        ),
      );
      final updated = taskStore.tasks.firstWhere((t) => t.id == added.id);
      expect(updated.title, 'Night check-in');
      expect(updated.status, TaskStatus.inProgress);
      expect(updated.assigneeId, 'maya');

      taskStore.setStatus(added.id, TaskStatus.completed);
      expect(taskStore.countForStatus(TaskStatus.completed), 3);
      expect(taskStore.tasksForStatus(TaskStatus.completed).map((t) => t.id),
          contains(added.id));

      taskStore.deleteTask('seed_task_3');
      expect(taskStore.tasks.any((t) => t.id == 'seed_task_3'), isFalse);

      await bootstrapAppData();
      final rehydrated = taskStore.tasks.firstWhere((t) => t.id == added.id);
      expect(rehydrated.title, 'Night check-in');
      expect(rehydrated.status, TaskStatus.completed);
      expect(rehydrated.assigneeId, 'maya');
      expect(taskStore.tasks.any((t) => t.id == 'seed_task_3'), isFalse);
    });
  });

  group('CommunityStore', () {
    test('seeds supportive posts across every category', () {
      expect(communityStore.posts, hasLength(5));
      for (final category in CommunityStore.categories) {
        expect(
          communityStore.postsInCategory(category),
          isNotEmpty,
          reason: 'expected a seeded post in $category',
        );
      }
      expect(CommunityStore.categories, contains('Support'));
      // Newest first.
      final all = communityStore.postsInCategory('All');
      expect(all.first.createdAt.isAfter(all.last.createdAt), isTrue);
    });

    test('validates new posts before saving', () {
      expect(
        () => communityStore.addPost(
          title: '   ',
          description: 'Body',
          category: 'Daily Care',
          author: 'Alex',
        ),
        throwsArgumentError,
      );
      expect(
        () => communityStore.addPost(
          title: 't' * 101,
          description: 'Body',
          category: 'Daily Care',
          author: 'Alex',
        ),
        throwsArgumentError,
      );
      expect(
        () => communityStore.addPost(
          title: 'Title',
          description: '   ',
          category: 'Daily Care',
          author: 'Alex',
        ),
        throwsArgumentError,
      );
      expect(
        () => communityStore.addPost(
          title: 'Title',
          description: 'd' * 301,
          category: 'Daily Care',
          author: 'Alex',
        ),
        throwsArgumentError,
      );
      expect(
        () => communityStore.addPost(
          title: 'Title',
          description: 'Body',
          category: 'Unknown',
          author: 'Alex',
        ),
        throwsArgumentError,
      );
      expect(communityStore.posts, hasLength(5));
    });

    test('persists posts, reactions and comments across restarts', () async {
      final post = communityStore.addPost(
        title: '  A calm morning  ',
        description: '  Sharing what helped today.  ',
        category: 'Support',
        author: 'Priya',
      );
      expect(post.title, 'A calm morning');
      expect(post.author, 'Priya');
      expect(post.isMine, isTrue);
      expect(communityStore.postsInCategory('Support').first.id, post.id);

      communityStore.toggleHelpful(post.id);
      communityStore.toggleSendingCare(post.id);
      expect(communityStore.byId(post.id)?.helpfulCount, 1);
      expect(communityStore.byId(post.id)?.careCount, 1);
      expect(communityStore.byId(post.id)?.isMarkedHelpful, isTrue);

      expect(
        communityStore.addComment(post.id,
            author: 'Priya', message: '  Thank you all  '),
        isTrue,
      );
      expect(
        communityStore.addComment(post.id, author: 'Priya', message: '   '),
        isFalse,
      );
      expect(
        communityStore.addComment('missing', author: 'Priya', message: 'Hi'),
        isFalse,
      );
      expect(communityStore.byId(post.id)?.comments.single.message,
          'Thank you all');

      await bootstrapAppData();
      final restored = communityStore.byId(post.id)!;
      expect(restored.title, 'A calm morning');
      expect(restored.helpfulCount, 1);
      expect(restored.careCount, 1);
      expect(restored.isSendingCare, isTrue);
      expect(restored.comments.single.message, 'Thank you all');
      expect(restored.comments.single.author, 'Priya');
    });

    test('toggling a reaction twice restores the original count', () {
      communityStore.toggleHelpful('seed_post_1');
      expect(communityStore.byId('seed_post_1')?.helpfulCount, 19);
      communityStore.toggleHelpful('seed_post_1');
      expect(communityStore.byId('seed_post_1')?.helpfulCount, 18);
      expect(communityStore.byId('seed_post_1')?.isMarkedHelpful, isFalse);
    });
  });

  group('WellbeingStore', () {
    test('starts empty and saves scored reflections newest first', () async {
      expect(wellbeingStore.records, isEmpty);
      expect(wellbeingStore.latest, isNull);

      final first = wellbeingStore.addAssessment(const [0, 0, 0, 0, 0]);
      final second = wellbeingStore.addAssessment(const [2, 2, 2, 2, 2]);

      expect(wellbeingStore.records, hasLength(2));
      expect(wellbeingStore.latest?.id, second.id);
      expect(wellbeingStore.previous?.id, first.id);
      expect(second.result.score, 10);
      expect(second.result.level, WellbeingSupportLevel.moderate);

      await bootstrapAppData();
      expect(wellbeingStore.records, hasLength(2));
      expect(wellbeingStore.latest?.result.score, 10);
      expect(wellbeingStore.latest?.answers, [2, 2, 2, 2, 2]);
      expect(wellbeingStore.previous?.result.level, WellbeingSupportLevel.low);
    });

    test('treats unanswered entries as zero and clears history', () {
      final record = wellbeingStore.addAssessment(const [1, null, 1, null, 0]);
      expect(record.answers, [1, 0, 1, 0, 0]);
      expect(record.result.score, 2);
      wellbeingStore.clearAll();
      expect(wellbeingStore.records, isEmpty);
    });
  });

  group('RespiteReminderService', () {
    final session = RespiteSession(
      id: 'abc',
      breakType: 'In-Home Relief Care',
      date: DateTime(2026, 1, 2),
      startHour: 10,
      startMinute: 0,
    );

    test('builds friendly reminder text', () {
      expect(
        RespiteReminderService.reminderBodyFor(session, 30),
        'In-Home Relief Care starts in 30 min (Jan 2, 2026 at 10:00 AM).',
      );
      expect(
        RespiteReminderService.reminderBodyFor(session, 60),
        'In-Home Relief Care starts in 1 hour (Jan 2, 2026 at 10:00 AM).',
      );
      expect(
        RespiteReminderService.reminderBodyFor(session, 1440),
        'In-Home Relief Care starts in 1 day (Jan 2, 2026 at 10:00 AM).',
      );
    });

    test('derives stable positive notification ids', () {
      final id = RespiteReminderService.notificationIdFor('abc');
      expect(id, greaterThanOrEqualTo(0));
      expect(id, RespiteReminderService.notificationIdFor('abc'));
    });

    test('soft-fails when notifications are unsupported on the host', () async {
      final service = RespiteReminderService();
      await service.initialize();
      if (!service.isSupported) {
        expect(service.isInitialized, isFalse);
        expect(await service.requestPermission(), isFalse);
        expect(service.scheduledCount, 0);
      }
    });
  });
}
