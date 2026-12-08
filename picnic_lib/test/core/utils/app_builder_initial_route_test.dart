// 플랫폼이 준 최초 경로와 AppBuilder.buildApp 의 내비게이터.
//
// Android 는 앱을 연 인텐트에서 최초 경로를 만든다(Flutter 3.41.4 의
// io.flutter.embedding.android).
//  - 인텐트에 문자열 extra `route` 가 있으면 그 값이다(FlutterActivity
//    .getInitialRoute). 런처 인텐트에 이 extra 를 붙이면 `/purchase` 같은 경로가
//    그대로 온다.
//  - 없으면 인텐트의 data 전체이다(FlutterActivityAndFragmentDelegate
//    .maybeGetInitialRouteFromIntent: Intent.getData().toString()). 링크로 열면
//    `https://applink.picnic.fan/...` 같은 전체 URL 이다.
// iOS 는 FlutterDeepLinkingEnabled 가 false 라 링크를 경로로 주지 않는다.
//
// 전체 URL 은 등록된 화면의 이름이 아니다. 그래서 startOnHome 이 없어도(main 의
// 구성) 링크로 연 앱의 내비게이터는 home 하나로 시작한다. 링크의 목적지는 Branch 가
// 따로 전한다. 경로가 그대로 오면 등록된 화면이 home 위에 올라간다. startOnHome 은
// 그것을 막는다(PICNIC-3353).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/utils/app_builder.dart';

void main() {
  const linkUrl = 'https://applink.picnic.fan/purchase';
  const schemeUrl = 'io.iconcasting.picnic.app://open/purchase';
  const registeredPath = '/purchase';

  late GlobalKey<NavigatorState> nav;

  /// [launchRoute] 를 최초 경로로 받은 앱을 만든다. `/purchase` 는 등록된 화면이다.
  Future<void> launch(
    WidgetTester tester, {
    required String launchRoute,
    required bool startOnHome,
  }) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = launchRoute;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      AppBuilder.buildApp(
        navigatorKey: nav,
        scaffoldKey: GlobalKey<ScaffoldMessengerState>(),
        routes: {
          registeredPath: (_) => const Scaffold(body: Text('purchase screen')),
        },
        title: 'Initial route test',
        theme: ThemeData(),
        home: const Scaffold(body: Text('home')),
        localizationsDelegates: const [],
        supportedLocales: const [Locale('en')],
        locale: const Locale('en'),
        startOnHome: startOnHome,
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectHomeOnly() {
    expect(find.text('home'), findsOneWidget);
    expect(find.text('purchase screen', skipOffstage: false), findsNothing);
    expect(nav.currentState!.canPop(), isFalse);
  }

  group('without startOnHome (the configuration of main)', () {
    for (final url in [linkUrl, schemeUrl]) {
      testWidgets(
        'the full link URL $url as the launch route builds home only',
        (tester) async {
          await launch(tester, launchRoute: url, startOnHome: false);

          expectHomeOnly();
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'a registered path as the launch route builds that screen on top of home',
      (tester) async {
        await launch(tester, launchRoute: registeredPath, startOnHome: false);

        expect(find.text('purchase screen'), findsOneWidget);
        expect(nav.currentState!.canPop(), isTrue);
      },
    );
  });

  group('with startOnHome (PICNIC)', () {
    for (final route in [registeredPath, linkUrl, schemeUrl]) {
      testWidgets('the launch route $route builds home only', (tester) async {
        await launch(tester, launchRoute: route, startOnHome: true);

        expectHomeOnly();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
