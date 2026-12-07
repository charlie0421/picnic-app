import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/core/navigation/app_route_observer.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/purchase/store_visibility.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:picnic_lib/presentation/providers/blue_check_provider.dart';
import 'package:picnic_lib/presentation/providers/product_provider.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/purchase/purchase_star_candy.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/purchase/blue_purchase_preview.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/purchase/purchase_confirm_dialog.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/purchase/purchase_reward_preview.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/purchase/purchase_reward_preview_view.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yet_another_json_isolate/yet_another_json_isolate.dart';

import '../../../../../helpers/test_app.dart';
import '../../../../../helpers/test_environment.dart';

class _JsonIsolate extends YAJsonIsolate {
  @override
  Future<void> initialize() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<String> encode(Object? value) async => jsonEncode(value);
  @override
  Future<dynamic> decode(String value) async => jsonDecode(value);
}

const product = <String, dynamic>{
  'id': 'STAR200',
  'star_candy': 200,
  'star_candy_bonus': 25,
  'price': 3.99,
  'description': {'en': '200 + 25 bonus'},
};

Map<String, dynamic> previewResponse({int quantity = 1}) => {
  'visible': true,
  'eligible': true,
  'conditions': {'verification': true, 'birth_date': true, 'gender': true},
  'rounding': 'ceil_per_transaction',
  'channel': 'MOBILE',
  'quantity': quantity,
  'products': [
    {
      'product_id': 'STAR100',
      'unit_base_reward': 100,
      'bonus_amount': quantity == 1 ? 50 : 100,
    },
    {
      'product_id': 'STAR200',
      'unit_base_reward': 225,
      'bonus_amount': quantity == 1 ? 113 : 225,
    },
  ],
};

class _Backend {
  Object status = {
    'enabled': false,
    'phone_verified': false,
    'has_birth_date': true,
    'has_reward_gender': true,
    'purchase_eligible': true,
    'supported_regions': ['KR'],
  };
  Object preview = previewResponse();
  int statusCode = 200;
  int previewCode = 200;
  Completer<http.Response>? gate;
  final calls = <http.Request>[];
  http.Response response(Object data, [int code = 200]) => http.Response(
    jsonEncode(data),
    code,
    headers: {'content-type': 'application/json'},
  );
  Future<http.Response> handle(http.Request request) async {
    calls.add(request);
    final http.Response result;
    if (request.url.path.endsWith('/get_blue_check_status')) {
      result = response(status, statusCode);
    } else if (request.url.path.endsWith('/get_blue_purchase_bonus_preview')) {
      result = gate != null
          ? await gate!.future
          : response(preview, previewCode);
    } else if (request.url.path.endsWith('/logout')) {
      result = http.Response('', 204);
    } else {
      result = response({}, 404);
    }
    return http.Response(
      result.body,
      result.statusCode,
      headers: result.headers,
      request: request,
    );
  }
}

String _encode(Object data) =>
    base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
int _serial = 0;
String session(String id) => jsonEncode({
  'access_token':
      '${_encode({'alg': 'HS256'})}.${_encode({'sub': id, 'jti': ++_serial, 'exp': 4102444800})}.synthetic',
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'synthetic',
  'user': {
    'id': id,
    'aud': 'authenticated',
    'role': 'authenticated',
    'app_metadata': {},
    'user_metadata': {},
    'created_at': '2026-11-01T00:00:00Z',
  },
});

void main() {
  late _Backend backend;
  late SupabaseClient client;
  late BluePurchasePreviewController controller;
  setUp(() async {
    initTestColors();
    backend = _Backend();
    client = SupabaseClient(
      'https://example.invalid',
      'synthetic',
      httpClient: MockClient(backend.handle),
      isolate: _JsonIsolate(),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    testSupabaseClient = client;
    await client.auth.recoverSession(session('member-a'));
    controller = BluePurchasePreviewController(client);
  });
  tearDown(() async {
    controller.dispose();
    testSupabaseClient = null;
    await client.dispose();
  });
  BigInt? amount([Map<String, dynamic> row = product, int quantity = 1]) =>
      controller.bonusFor(row, quantity: quantity);

  test(
    'one authenticated pair covers all products and uses server rounding',
    () async {
      await controller.refresh(quantity: 1);
      expect(amount(), BigInt.from(113));
      expect(amount({'id': 'STAR100', 'star_candy': 100}), BigInt.from(50));
      expect(backend.calls, hasLength(2));
      expect(
        backend.calls.every(
          (r) =>
              r.headers['Authorization'] ==
              'Bearer ${client.auth.currentSession!.accessToken}',
        ),
        isTrue,
      );
      expect(jsonDecode(backend.calls.last.body), {
        'p_channel': 'MOBILE',
        'p_quantity': 1,
      });
      backend.preview = previewResponse(quantity: 2);
      await controller.refresh(quantity: 2);
      expect(amount(product, 2), BigInt.from(225));
      expect(amount(), isNull);
    },
  );

  test('exact product ID and catalog uplift must match the response', () async {
    await controller.refresh(quantity: 1);
    expect(amount({...product, 'id': 'testSTAR200'}), isNull);
    expect(amount({...product, 'star_candy_bonus': 26}), isNull);
    expect(amount({...product, 'star_candy': -200}), isNull);
  });

  test('Blue is additive and burning never multiplies it', () async {
    await controller.refresh(quantity: 1);
    final reward = purchaseRewardPreviewForProduct(
      product,
      multiplierTenths: 20,
      extraBonusBps: null,
      blueBonus: amount(),
    );
    expect(reward.base, BigInt.from(200));
    expect(reward.productBonus, BigInt.from(25));
    expect(reward.eventBonus, BigInt.from(225));
    expect(reward.blueBonus, BigInt.from(113));
    expect(reward.expectedTotal, BigInt.from(563));
  });

  test('old preview that ignores pause is hidden by current status', () async {
    await controller.refresh(quantity: 1);
    backend.status = {...backend.status as Map, 'purchase_eligible': false};
    final future = controller.refresh(quantity: 1);
    expect(amount(), isNull);
    await future;
    expect(amount(), isNull);
    // Manual beta may be eligible without SMS or the SMS enabled flag.
    backend.status = {...backend.status as Map, 'purchase_eligible': true};
    await controller.refresh(quantity: 1);
    expect(amount(), BigInt.from(113));
  });

  for (final invalid in <Object>[
    {'visible': false},
    {...previewResponse(), 'eligible': false},
    {...previewResponse(), 'quantity': 2},
    {...previewResponse(), 'channel': 'WEB'},
    {...previewResponse(), 'rounding': 'floor'},
    {
      ...previewResponse(),
      'conditions': {'verification': true},
    },
    for (final key in ['verification', 'birth_date', 'gender'])
      {
        ...previewResponse(),
        'conditions': {
          'verification': true,
          'birth_date': true,
          'gender': true,
          key: false,
        },
      },
    {
      ...previewResponse(),
      'products': [
        {'product_id': 'STAR200', 'unit_base_reward': 225, 'bonus_amount': -1},
      ],
    },
    {
      ...previewResponse(),
      'products': [
        {
          'product_id': 'STAR200',
          'unit_base_reward': 225,
          'bonus_amount': 113.5,
        },
      ],
    },
    {
      ...previewResponse(),
      'products': [
        {
          'product_id': 'STAR200',
          'unit_base_reward': -225,
          'bonus_amount': 113,
        },
      ],
    },
    {
      ...previewResponse(),
      'products': [
        {
          'product_id': 'STAR200',
          'unit_base_reward': 225,
          'bonus_amount': '113',
        },
      ],
    },
  ]) {
    test(
      'unavailable or malformed preview hides only Blue: $invalid',
      () async {
        backend.preview = invalid;
        await controller.refresh(quantity: 1);
        expect(amount(), isNull);
        final reward = purchaseRewardPreviewForProduct(
          product,
          multiplierTenths: 20,
          extraBonusBps: null,
          blueBonus: amount(),
        );
        expect(reward.expectedTotal, BigInt.from(450));
      },
    );
  }

  for (final statusCode in [404, 500]) {
    test('missing or failed status RPC fails closed ($statusCode)', () async {
      backend.statusCode = statusCode;
      backend.status = {'code': 'PGRST202', 'message': 'missing'};
      await controller.refresh(quantity: 1);
      expect(amount(), isNull);
    });
  }
  test('malformed status and missing preview RPC fail closed', () async {
    final validStatus = backend.status;
    backend.status = {'purchase_eligible': true};
    await controller.refresh(quantity: 1);
    expect(amount(), isNull);
    backend.status = validStatus;
    backend.previewCode = 404;
    await controller.refresh(quantity: 1);
    expect(amount(), isNull);
  });

  test('signed out store makes no Blue RPC calls', () async {
    await client.auth.signOut(scope: SignOutScope.local);
    backend.calls.clear();
    await controller.refresh(quantity: 1);
    expect(amount(), isNull);
    expect(backend.calls, isEmpty);
  });

  test('backgrounding discards a delayed pair and resume re-queries', () async {
    backend.gate = Completer<http.Response>();
    final pending = controller.refresh(quantity: 1);
    await Future<void>.delayed(Duration.zero);
    controller.setActive(false);
    backend.gate!.complete(backend.response(previewResponse()));
    await pending;
    expect(amount(), isNull);
    backend.gate = null;
    controller.setActive(true);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(amount(), BigInt.from(113));
  });

  test('account round trip cannot reuse the old pair', () async {
    await controller.refresh(quantity: 1);
    backend.gate = Completer<http.Response>();
    await client.auth.recoverSession(session('member-b'));
    await client.auth.recoverSession(session('member-a'));
    expect(amount(), isNull);
    await Future<void>.delayed(Duration.zero);
    backend.gate!.complete(backend.response({'visible': false}));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(amount(), isNull);
  });

  test(
    'positive response from an earlier account round trip stays hidden',
    () async {
      backend.gate = Completer<http.Response>();
      final pending = controller.refresh(quantity: 1);
      await Future<void>.delayed(Duration.zero);
      final stale = backend.gate!;
      backend.gate = null;
      backend.status = {...backend.status as Map, 'purchase_eligible': false};
      await client.auth.recoverSession(session('member-b'));
      await client.auth.recoverSession(session('member-a'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      stale.complete(backend.response(previewResponse()));
      await pending;
      expect(amount(), isNull);
    },
  );

  Future<
    ({GlobalKey<NavigatorState> navigator, GlobalKey<ScaffoldState> scaffold})
  >
  mountCoveredStore(WidgetTester tester) async {
    final navigator = GlobalKey<NavigatorState>();
    final scaffold = GlobalKey<ScaffoldState>();
    await tester.pumpWidget(
      buildTestApp(
        Navigator(
          key: navigator,
          observers: [appRouteObserver],
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => Consumer(
              builder: (context, ref, _) {
                // Same Scaffold callback channel used by Picnic Portal.
                ref.watch(picnicPortalDrawerOpenProvider);
                return Scaffold(
                  key: scaffold,
                  onDrawerChanged: ref
                      .read(picnicPortalDrawerOpenProvider.notifier)
                      .setOpen,
                  drawer: const Drawer(
                    width: double.infinity,
                    child: Text('Profile'),
                  ),
                  body: const PurchaseStarCandy(),
                );
              },
            ),
          ),
        ),
        locale: const Locale('en'),
        extraOverrides: [
          picnicBlueCheckEnabledProvider.overrideWithValue(true),
          serverProductsProvider.overrideWithBuild(
            (ref, notifier) => [product],
          ),
          storeProductsProvider.overrideWithBuild(
            (ref, notifier) => const <ProductDetails>[],
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 3));
    return (navigator: navigator, scaffold: scaffold);
  }

  int statusCalls() => backend.calls
      .where((r) => r.url.path.endsWith('/get_blue_check_status'))
      .length;
  Finder blueIncludingCovered() =>
      find.byKey(const Key('purchase-blue-bonus'), skipOffstage: false);

  for (final drawer in [false, true]) {
    for (final initiallyEligible in [false, true]) {
      testWidgets(
        'real store clears covered quote and rechecks on return: drawer=$drawer eligible=$initiallyEligible',
        (tester) async {
          backend.status = {
            ...backend.status as Map,
            'purchase_eligible': initiallyEligible,
          };
          final host = await mountCoveredStore(tester);
          expect(
            blueIncludingCovered(),
            initiallyEligible ? findsOneWidget : findsNothing,
          );
          expect(statusCalls(), 1);
          if (drawer) {
            host.scaffold.currentState!.openDrawer();
          } else {
            unawaited(
              host.navigator.currentState!.push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('Profile')),
                ),
              ),
            );
          }
          await tester.pumpAndSettle();
          expect(blueIncludingCovered(), findsNothing);
          backend.status = {
            ...backend.status as Map,
            'purchase_eligible': !initiallyEligible,
          };
          if (drawer) {
            host.scaffold.currentState!.closeDrawer();
          } else {
            host.navigator.currentState!.pop();
          }
          await tester.pumpAndSettle();
          expect(
            statusCalls(),
            2,
            reason: 'one fresh pair on return, no per-card calls',
          );
          expect(
            blueIncludingCovered(),
            initiallyEligible ? findsNothing : findsOneWidget,
          );
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }

  testWidgets(
    'resume and drawer close cannot reactivate a PageRoute-covered store',
    (tester) async {
      final host = await mountCoveredStore(tester);
      host.scaffold.currentState!.openDrawer();
      await tester.pumpAndSettle();
      unawaited(
        host.navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Another page')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      host.scaffold.currentState!.closeDrawer();
      await tester.pumpAndSettle();
      expect(statusCalls(), 1);
      expect(blueIncludingCovered(), findsNothing);
      host.navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(statusCalls(), 2);
      expect(blueIncludingCovered(), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'PopupRoute does not stop a fresh pair reaching the mounted store',
    (tester) async {
      backend.gate = Completer<http.Response>();
      final host = await mountCoveredStore(tester);
      unawaited(
        showDialog<void>(
          context: host.scaffold.currentContext!,
          builder: (_) => const AlertDialog(content: Text('Confirm purchase')),
        ),
      );
      await tester.pumpAndSettle();
      backend.gate!.complete(backend.response(previewResponse()));
      await tester.pumpAndSettle();
      expect(statusCalls(), 1);
      expect(blueIncludingCovered(), findsOneWidget);
      host.navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(statusCalls(), 1);
      await tester.pumpWidget(const SizedBox());
    },
  );

  test('a later quantity request wins over delayed earlier response', () async {
    backend.gate = Completer<http.Response>();
    final pending = controller.refresh(quantity: 1);
    await Future<void>.delayed(Duration.zero);
    final gate = backend.gate!;
    backend.gate = null;
    backend.preview = previewResponse(quantity: 2);
    await controller.refresh(quantity: 2);
    gate.complete(backend.response(previewResponse()));
    await pending;
    expect(amount(product, 2), BigInt.from(225));
  });

  testWidgets(
    'card and confirmation show distinct estimated Blue at large text',
    (tester) async {
      await tester.runAsync(() => controller.refresh(quantity: 1));
      final reward = purchaseRewardPreviewForProduct(
        product,
        multiplierTenths: 20,
        extraBonusBps: null,
        blueBonus: amount(),
      );
      await tester.pumpWidget(
        buildTestApp(
          SizedBox(
            width: 280,
            child: PurchaseRewardPreviewView(preview: reward),
          ),
          locale: const Locale('en'),
          textScaler: TextScaler.linear(2),
        ),
      );
      expect(find.textContaining('Blue'), findsWidgets);
      expect(find.text('Blue Check +113 estimated'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        buildTestApp(
          PurchaseConfirmDialog(
            serverProduct: product,
            storeProducts: const [],
            displayedPromotion: (
              displayName: {'en': 'Burn'},
              code: 'CANDY_BOOST_DAY',
              multiplierTenths: 20,
              extraBonusBps: null,
            ),
            bluePreview: controller,
          ),
          locale: const Locale('en'),
          textScaler: TextScaler.linear(2),
        ),
      );
      expect(find.textContaining('Blue'), findsWidgets);
      expect(find.text('Blue Check +113 estimated'), findsOneWidget);
      expect(find.textContaining('363'), findsWidgets);
      expect(tester.takeException(), isNull);
      controller.setActive(false);
      await tester.pump();
      expect(find.textContaining('Blue'), findsNothing);
      expect(find.byKey(const Key('purchase-confirm-cta')), findsOneWidget);
      expect(find.textContaining('250'), findsWidgets);
    },
  );

  for (final picnic in [false, true]) {
    testWidgets(
      'real store shares a single quantity pair only for Picnic ($picnic)',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            const PurchaseStarCandy(),
            locale: const Locale('en'),
            extraOverrides: [
              picnicBlueCheckEnabledProvider.overrideWithValue(picnic),
              serverProductsProvider.overrideWithBuild(
                (ref, notifier) => [
                  {
                    ...product,
                    'id': 'STAR100',
                    'star_candy': 100,
                    'star_candy_bonus': 0,
                  },
                  product,
                ],
              ),
              storeProductsProvider.overrideWithBuild(
                (ref, notifier) => const <ProductDetails>[],
              ),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 3));
        expect(
          backend.calls.where(
            (r) => r.url.path.endsWith('/get_blue_check_status'),
          ),
          hasLength(picnic ? 1 : 0),
        );
        expect(
          backend.calls.where(
            (r) => r.url.path.endsWith('/get_blue_purchase_bonus_preview'),
          ),
          hasLength(picnic ? 1 : 0),
        );
        expect(
          find.byKey(const Key('purchase-blue-bonus')),
          picnic ? findsNWidgets(2) : findsNothing,
        );
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'old-server and in-flight Blue keep ordinary confirmation available',
    (tester) async {
      backend.statusCode = 404;
      await tester.runAsync(() => controller.refresh(quantity: 1));
      await tester.pumpWidget(
        buildTestApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                builder: (_) => PurchaseConfirmDialog(
                  serverProduct: product,
                  storeProducts: const [],
                  displayedPromotion: null,
                  bluePreview: controller,
                ),
              ),
              child: const Text('open'),
            ),
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Blue'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('purchase-confirm-base')),
          matching: find.text('200'),
        ),
        findsOneWidget,
      );
      expect(find.text('25'), findsOneWidget);
      expect(
        tester
            .widget<ElevatedButton>(
              find.byKey(const Key('purchase-confirm-cta')),
            )
            .onPressed,
        isNotNull,
      );
      backend.statusCode = 200;
      backend.gate = Completer<http.Response>();
      final pending = controller.refresh(quantity: 1);
      await tester.pump();
      expect(find.textContaining('Blue'), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('purchase-confirm-cta')));
      await tester.tap(find.byKey(const Key('purchase-confirm-cta')));
      await tester.pumpAndSettle();
      expect(find.byType(PurchaseConfirmDialog), findsNothing);
      backend.gate!.complete(backend.response(previewResponse()));
      await tester.pump();
      await pending;
    },
  );
}
