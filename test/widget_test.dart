import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tech_new_feed_app/main.dart';

void main() {
  testWidgets('News App loads and shows title', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const MyApp());

    // Wait for first frame
    await tester.pumpAndSettle();

    // Check if AppBar title is "Tech News"
    expect(find.text('Tech News'), findsOneWidget);

    // Optional: Check if there's a Refresh button
    expect(find.byIcon(Icons.refresh), findsOneWidget);

    // Optional: Wait for news to load (if API is fast)
    // await tester.pump(Duration(seconds: 3));
    // expect(find.byType(Card), findsWidgets);
  });
}