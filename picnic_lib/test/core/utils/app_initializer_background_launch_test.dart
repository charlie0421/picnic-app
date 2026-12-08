// AppInitializer.initializeApp 이 백그라운드 작업에 넘기는 "앱이 살아 있는가".
//
// 백그라운드 작업은 이 값으로 알림 탭 핸들러를 만든다. PICNIC 앱이 초기화에 넘기는
// context 는 시작 화면의 Navigator 이고, 회원 확인 화면은 확인하는 동안 그 Navigator
// 를 없앤다(PICNIC-3353). 이 값이 그 context 를 보면 그 뒤의 알림 탭이 모두 버려진다.
//
// 테스트를 돌리는 컴퓨터는 모바일이 아니고 실제 백그라운드 작업은 기기의 플러그인을
// 부른다. 그래서 그 둘만 바꾸고 나머지는 실제 initializeApp 을 돌린다.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/utils/app_initializer.dart';
import 'package:picnic_lib/presentation/providers/check_update_provider.dart';

import '../../helpers/mock_supabase.dart';

void main() {
  final checksPass = StartupCheckOperations(
    checkNetwork: () async => true,
    checkUpdate: ({required forceRefresh}) async => const UpdateInfo(
      status: UpdateStatus.upToDate,
      currentVersion: '1.0.0',
      latestVersion: '1.0.0',
      forceVersion: '1.0.0',
    ),
    checkBan: () async => false,
  );

  setUp(() => setupMockSupabase({}));

  tearDown(() {
    AppInitializer.resetSupabaseAuthListenerForTest();
    tearDownMockSupabase();
  });

  testWidgets(
    'the liveness given to the background tasks is that of the caller, after the context given to initializeApp is unmounted',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      // 앱이 시작 화면에서 잡는 Navigator 의 자리. 회원 확인이 이것을 없앤다.
      final startScreen = ValueNotifier<bool>(true);
      addTearDown(startScreen.dispose);
      late WidgetRef ref;
      late BuildContext captured;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (context, widgetRef, _) {
                ref = widgetRef;
                return ValueListenableBuilder<bool>(
                  valueListenable: startScreen,
                  builder: (_, shown, _) => shown
                      ? Builder(
                          builder: (context) {
                            captured = context;
                            return const SizedBox.shrink();
                          },
                        )
                      : const SizedBox.shrink(),
                );
              },
            ),
          ),
        ),
      );

      var ownerAlive = true;
      bool Function()? liveness;
      await AppInitializer.initializeApp(
        captured,
        ref,
        isActive: () => ownerAlive,
        isMobilePlatform: () => true,
        startupCheckOperations: checksPass,
        launchBackgroundTasks: (_, {required isActive}) => liveness = isActive,
      );
      expect(liveness, isNotNull, reason: 'the background tasks were started');

      startScreen.value = false;
      await tester.pump();
      expect(captured.mounted, isFalse);

      expect(
        liveness!(),
        isTrue,
        reason:
            'the owner of the ref is alive; the tasks do not use the context',
      );

      ownerAlive = false;
      expect(liveness!(), isFalse);
    },
  );
}
