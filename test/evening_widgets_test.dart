import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_flutter/details/view/details_view2.dart';
import 'package:tvbc_flutter/details/cubit/showdetails_cubit.dart';

import 'partial_runtime_test.dart' show SeasonFixture, loadFixture, showDetails;

Future<void> tap(WidgetTester tester, String text) async {
  final control = find.text(text);
  await tester.ensureVisible(control);
  await tester.pumpAndSettle();
  await tester.tap(control);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'Clock schedule resumes the same episode and respects custom minutes',
      (tester) async {
    final c = await loadFixture(SeasonFixture());
    await showDetails(tester, c);
    expect(find.text('5 nights'), findsOneWidget);
    expect(find.text('4 nights'), findsOneWidget);
    await tap(tester, 'Stop at the clock');
    expect(find.text('Pause at 20 min'), findsOneWidget);
    await tap(tester, 'Schedule');
    expect(find.text('Resume at 20 min'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, 'Edit week');
    await tester.enterText(find.byType(TextFormField), '0');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    await tester.enterText(find.byType(TextFormField), '40');
    await tester.pumpAndSettle();
    await tap(tester, 'Apply schedule');
    expect(c.state.dailyMinutes, 40);
    expect(find.text('6 nights'), findsOneWidget);
    await tap(tester, 'Stop at the credits');
    expect(find.textContaining('needs 42 min'), findsOneWidget);
  });

  testWidgets('Mode survives a missing season and retry', (tester) async {
    final missing = {2};
    final c = await loadFixture(SeasonFixture(fail: missing));
    await showDetails(tester, c);
    await tap(tester, 'Season 1');
    await tap(tester, 'Stop at the clock');
    expect(find.text('Pause at 20 min'), findsOneWidget);
    await tap(tester, 'Season 2');
    expect(find.text('Tonight'), findsNothing);
    missing.clear();
    await tap(tester, 'Retry missing seasons');
    expect(c.state.selectedSeason, 2);
    expect(find.text('Pause at 9 min'), findsOneWidget);
  });

  for (final size in [const Size(320, 640), const Size(1000, 760)]) {
    testWidgets('Details and schedule fit $size at large text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = await loadFixture(SeasonFixture());
      await tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
        home: BlocProvider<ShowdetailsCubit>.value(
            value: c, child: const DetailsView2()),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tap(tester, 'Schedule');
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, 'Edit week');
      expect(tester.takeException(), isNull);
    });
  }
}
