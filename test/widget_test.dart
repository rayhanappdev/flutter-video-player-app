import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_video_player_app/main.dart';

void main() {
  testWidgets('home feed shows brand, search and first video',
      (tester) async {
    await tester.pumpWidget(const StreamPlayApp());
    await tester.pump();

    expect(find.text('StreamPlay'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Trending now'), findsOneWidget);
    expect(find.text('Big Buck Bunny'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('search with no match shows the empty state', (tester) async {
    await tester.pumpWidget(const StreamPlayApp());
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'zzzz-no-match');
    await tester.pump();

    expect(find.text('No videos found'), findsOneWidget);
    expect(find.text('Show everything'), findsOneWidget);
  });
}
