import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_privacy_page.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_terms_page.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';

/// 지금 가장 위에 있는 경로. 방금 연 창의 경로를 얻을 때 쓴다.
Route<dynamic>? topRouteOf(NavigatorState? navigator) {
  Route<dynamic>? top;
  navigator?.popUntil((route) {
    top = route;
    return true;
  });
  return top;
}

/// [route] 를 [owner] 의 것으로 둔다. 소유자가 끝나면 [route] 만 닫는다. 소유자가 연
/// 화면과 창은 모두 이 함수로 닫는다(PICNIC-3353).
void closeWithOwner(AuthOwner owner, Route<dynamic>? route) {
  if (route == null) return;
  final cancel = owner.whenEnded(() => closeSignUpHost(route));
  route.popped.whenComplete(cancel);
}

/// [owner] 가 유효하고 [dialog] 이 아직 맨 위에 있는가. 창의 버튼은 이것이 true 일 때만
/// 동작한다. 저절로 닫힌 창의 늦은 누름(접근성 동작 등)이 다른 화면을 닫지 않게 한다.
bool ownsTop(AuthOwner owner, Route<dynamic>? dialog) =>
    owner.isCurrent && (dialog?.isCurrent ?? false);

/// 가입 스택이 [owner] 의 동의 화면이면 로그인 화면으로 되돌린다. 다른 로그인이 이미
/// 연 동의 화면은 건드리지 않는다.
void resetSignUpOf(ProviderContainer container, AuthOwner owner) {
  if (owner.isScopeDisposed) return;
  final page = container
      .read(navigationInfoProvider)
      .signUpNavigationStack
      ?.peek();
  final pageOwner = switch (page) {
    AgreementTermsPage(:final owner) => owner,
    AgreementPrivacyPage(:final owner) => owner,
    _ => null,
  };
  if (identical(pageOwner, owner)) {
    container.read(navigationInfoProvider.notifier).setResetStackSignUp();
  }
}

/// [host] 경로만 닫는다. 위에 다른 화면이 있으면 그 화면은 그대로 둔다.
void closeSignUpHost(Route<dynamic>? host) {
  final navigator = host?.navigator;
  if (host == null || navigator == null || !host.isActive) return;
  if (host.isCurrent) {
    navigator.pop();
  } else {
    navigator.removeRoute(host);
  }
}
