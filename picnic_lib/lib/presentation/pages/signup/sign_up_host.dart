import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_privacy_page.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_terms_page.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';

/// 지금 열려 있는 동의 화면의 경로. 가입 화면들은 하나의 스택을 함께 그리므로 동의
/// 화면은 한 번에 하나만 둔다.
final class _AgreementHost {
  Route<dynamic>? route;
}

final _agreementHostProvider = Provider<_AgreementHost>(
  (ref) => _AgreementHost(),
  name: 'agreementHost',
);

/// [route] 를 동의 화면의 경로로 삼고, 먼저 열려 있던 동의 화면의 경로를 닫는다.
void takeOverAgreementHost(ProviderContainer container, Route<dynamic> route) {
  final host = container.read(_agreementHostProvider);
  final previous = host.route;
  host.route = route;
  if (previous != null && !identical(previous, route)) {
    closeSignUpHost(previous);
  }
}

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
