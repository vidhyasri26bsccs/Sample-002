import 'package:caregiver_care/providers/app_data.dart';
import 'package:caregiver_care/providers/app_settings.dart';
import 'package:caregiver_care/providers/community_store.dart';
import 'package:caregiver_care/screens/community_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(() async {
    await resetAppData();
  });

  Future<void> pumpCommunity(WidgetTester tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(const MaterialApp(home: CommunityScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('CommunityScreen requires title and description', (tester) async {
    await pumpCommunity(tester);

    await tester.tap(find.text('Add post'));
    await tester.pump();

    expect(find.text('Title is required.'), findsOneWidget);
    expect(communityStore.posts, hasLength(5));
  });

  testWidgets('CommunityScreen validates a missing description', (
    tester,
  ) async {
    await pumpCommunity(tester);

    await tester.enterText(find.byKey(const Key('post-title-field')), 'Hello');
    await tester.tap(find.text('Add post'));
    await tester.pump();

    expect(find.text('Description is required.'), findsOneWidget);
  });

  testWidgets('CommunityScreen creates a persisted post under display name', (
    tester,
  ) async {
    appSettings.updateDisplayName('Priya');
    await pumpCommunity(tester);

    await tester.enterText(
      find.byKey(const Key('post-title-field')),
      'My new post',
    );
    await tester.enterText(
      find.byKey(const Key('post-description-field')),
      'A brand new community post',
    );
    await tester.tap(find.text('Add post'));
    await tester.pumpAndSettle();

    expect(find.text('My new post'), findsOneWidget);
    expect(find.text('A brand new community post'), findsOneWidget);
    expect(find.text('Priya (you)'), findsOneWidget);
    expect(communityStore.posts.first.title, 'My new post');
    expect(communityStore.posts.first.author, 'Priya');
    // The form is cleared after posting.
    final titleField = tester.widget<TextField>(
      find.byKey(const Key('post-title-field')),
    );
    expect(titleField.controller?.text, isEmpty);

    await bootstrapAppData();
    expect(communityStore.posts.first.title, 'My new post');
  });

  testWidgets('Category filters include Support and narrow the feed', (
    tester,
  ) async {
    await pumpCommunity(tester);

    final supportChip = find.widgetWithText(FilterChip, 'Support');
    expect(supportChip, findsOneWidget);
    await tester.ensureVisible(supportChip);
    await tester.tap(supportChip);
    await tester.pumpAndSettle();

    expect(find.text('A small reminder: you are allowed to rest'), findsOneWidget);
    expect(find.text('My new post'), findsNothing);
    expect(communityStore.postsInCategory('Support'), hasLength(1));
  });

  testWidgets('Helpful and Sending Care reactions update counts and persist', (
    tester,
  ) async {
    await pumpCommunity(tester);

    final firstPost = communityStore.postsInCategory('All').first;
    final initialHelpful = firstPost.helpfulCount;
    final initialCare = firstPost.careCount;

    await tester.tap(find.byTooltip('Mark as helpful').first);
    await tester.pumpAndSettle();
    expect(communityStore.byId(firstPost.id)?.helpfulCount, initialHelpful + 1);
    expect(communityStore.byId(firstPost.id)?.isMarkedHelpful, isTrue);

    await tester.tap(find.byTooltip('Send care').first);
    await tester.pumpAndSettle();
    expect(communityStore.byId(firstPost.id)?.careCount, initialCare + 1);
    expect(communityStore.byId(firstPost.id)?.isSendingCare, isTrue);

    // Toggling again removes the reaction.
    await tester.tap(find.byTooltip('Mark as helpful').first);
    await tester.pumpAndSettle();
    expect(communityStore.byId(firstPost.id)?.helpfulCount, initialHelpful);
  });

  testWidgets('Opening a post shows details and adds supportive comments', (
    tester,
  ) async {
    appSettings.updateDisplayName('Priya');
    await pumpCommunity(tester);

    final supportPost = communityStore.postsInCategory('Support').first;
    // Narrow the feed to Support so the post is at the top of the list.
    await tester.tap(find.widgetWithText(FilterChip, 'Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A small reminder: you are allowed to rest'));
    await tester.pumpAndSettle();

    expect(find.text('Comments (0)'), findsOneWidget);
    expect(
      find.text('Be the first to leave a kind, supportive reply.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('comment-field')),
      'Thank you for this reminder.',
    );
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pumpAndSettle();

    expect(find.text('Comments (1)'), findsOneWidget);
    expect(find.text('Thank you for this reminder.'), findsOneWidget);
    expect(find.textContaining('Priya (you)'), findsWidgets);
    expect(communityStore.byId(supportPost.id)?.comments, hasLength(1));

    // Supportive reactions inside the detail sheet also work.
    await tester.tap(find.text('Helpful (${supportPost.helpfulCount})'));
    await tester.pumpAndSettle();
    expect(communityStore.byId(supportPost.id)?.isMarkedHelpful, isTrue);
    expect(
      find.text('Helpful (${supportPost.helpfulCount + 1})'),
      findsOneWidget,
    );
  });
}
