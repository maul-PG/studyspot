import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyspot/widgets/badges/crowd_badge.dart';
import 'package:studyspot/widgets/logo/studyspot_logo_widget.dart';

void main() {
  testWidgets('StudySpotLogo and CrowdBadge render test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              StudySpotLogo(stage: LogoStage.lockup),
              CrowdBadge(status: 'Sepi'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('StudySpot'), findsOneWidget);
    expect(find.text('CAMPUS SPACES DIRECTORY'), findsOneWidget);
    expect(find.text('Sepi'), findsOneWidget);
  });
}
