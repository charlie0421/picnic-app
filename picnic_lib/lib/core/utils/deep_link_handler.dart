import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/utils/app_initializer_helper.dart';
import 'package:picnic_lib/core/utils/deep_link_navigation_plan.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/data/repositories/qna_repository.dart';
import 'package:picnic_lib/enums.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/pages/community/board_home_page.dart';
import 'package:picnic_lib/presentation/pages/community/board_list_page.dart';
import 'package:picnic_lib/presentation/pages/community/community_home_page.dart';
import 'package:picnic_lib/presentation/pages/community/community_post_detail_screen.dart';
import 'package:picnic_lib/presentation/pages/my_page/notice_detail_page.dart';
import 'package:picnic_lib/presentation/pages/my_page/qna/qna_thread_detail_page.dart';
import 'package:picnic_lib/presentation/pages/vote/store_page.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_achieve_page.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_page.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_list_page.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/presentation/screens/privacy.dart';
import 'package:picnic_lib/presentation/screens/terms.dart';
import 'package:picnic_lib/supabase_options.dart';

/// Deep link URL routing logic extracted from [AppInitializer].
///
/// Handles URL parsing, duplicate detection, and portal-specific navigation.
class DeepLinkHandler {
  static final _starCandyStoreLinks = {
    Uri.parse('picnic://store'),
    Uri.https('applink.picnic.fan', '/vote/store'),
  };

  // Duplicate deep link prevention state
  static String? _lastDeepLinkUrl;
  static DateTime? _lastDeepLinkTime;

  static Future<void> handleDeepLink(WidgetRef ref, String longUrl) async {
    try {
      final now = DateTime.now();
      if (AppInitializerHelper.isDuplicateDeepLink(
        url: longUrl,
        lastUrl: _lastDeepLinkUrl,
        lastTime: _lastDeepLinkTime,
        now: now,
      )) {
        logger.i('[DeepLink] Ignoring duplicate deep link: $longUrl');
        return;
      }
      _lastDeepLinkUrl = longUrl;
      _lastDeepLinkTime = now;

      final uri = Uri.parse(longUrl);
      final navigationNotifier = ref.read(navigationInfoProvider.notifier);

      if (_starCandyStoreLinks.contains(uri)) {
        _pushToCurrentPortal(
          ref,
          navigationNotifier,
          const StorePage(),
          fallbackPortal: PortalType.vote,
        );
        return;
      }

      if (uri.pathSegments.isNotEmpty) {
        final portal = uri.pathSegments[0];
        final page = uri.pathSegments[1];
        switch (portal) {
          case 'notice':
            _handleNotice(uri, page, ref, navigationNotifier);
            return;
          case 'vote':
            _handleVote(uri, page, longUrl, navigationNotifier, ref);
            return;
          case 'community':
            _handleCommunity(page, uri, navigationNotifier);
            return;
          case 'post':
            if (await _handlePost(uri, navigationNotifier)) return;
            break;
          case 'qna':
            if (await _handleQna(uri, navigationNotifier, ref)) return;
            break;
        }
      }

      _handleStaticPages(uri, ref);
    } catch (e, s) {
      logger.e('딥링크 처리 중 오류:', error: e, stackTrace: s);
    }
  }

  // --- Portal handlers ---

  static void _handleNotice(
    Uri uri,
    String page,
    WidgetRef ref,
    NavigationInfo navigationNotifier,
  ) {
    try {
      final noticeId = int.parse(page);
      final targetPage = NoticeDetailPage(noticeId: noticeId);
      _pushToCurrentPortal(ref, navigationNotifier, targetPage,
          fallbackPortal: PortalType.vote, usePushKeepScreen: true);
    } catch (_) {}
  }

  static void _handleVote(
    Uri uri,
    String page,
    String longUrl,
    NavigationInfo navigationNotifier,
    WidgetRef ref,
  ) {
    Widget targetPage;
    switch (page) {
      case 'list':
        targetPage = const VoteListPage();
        break;
      case 'detail':
        if (uri.pathSegments.length < 3) {
          logger.w('Invalid vote detail URL: $longUrl (missing voteId)');
          return;
        }
        // Vote ids are positive; anything else is a malformed or hostile link
        // and must not reach a page that would query it.
        final voteId = int.tryParse(uri.pathSegments[2]);
        if (voteId == null || voteId <= 0) {
          logger.w('Invalid vote detail URL: $longUrl (bad voteId)');
          return;
        }
        targetPage = uri.queryParameters['type'] == 'achieve'
            ? VoteDetailAchievePage(voteId: voteId)
            : VoteDetailPage(voteId: voteId);
        break;
      default:
        return;
    }
    _pushToCurrentPortal(ref, navigationNotifier, targetPage,
        fallbackPortal: PortalType.vote);
  }

  static void _handleCommunity(
    String page,
    Uri uri,
    NavigationInfo navigationNotifier,
  ) {
    navigationNotifier.setPortal(PortalType.community);
    switch (page) {
      case 'home':
        navigationNotifier.setCurrentPage(const CommunityHomePage());
        break;
      case 'board_list':
        navigationNotifier.setCurrentPage(const BoardListPage());
        break;
      case 'board_detail':
        final artistId = uri.pathSegments[2];
        logger.i('artistId: $artistId');
        navigationNotifier.setCurrentPage(BoardHomePage(int.parse(artistId)));
        break;
      case 'fortune':
        logger.i('Fortune/Goonghap 기능이 임시로 비활성화되었습니다.');
        break;
      case 'compatibility':
      case 'goonghap':
        logger.i('Goonghap 기능이 임시로 비활성화되었습니다.');
        break;
    }
  }

  /// Returns `true` if navigation was handled successfully.
  static Future<bool> _handlePost(
    Uri uri,
    NavigationInfo navigationNotifier,
  ) async {
    if (uri.pathSegments.length < 2) return false;
    final postId = uri.pathSegments[1];
    if (postId.isEmpty) return false;

    final context = navigatorKey.currentContext;
    if (context == null) {
      logger.w('Navigator context가 없어 게시물 페이지를 열 수 없습니다');
      return true; // handled (even though failed)
    }

    _pushFullScreenPage(
      context,
      navigationNotifier,
      CommunityPostDetailScreen(postId: postId),
    );
    return true;
  }

  /// 문의 링크가 토큰 갱신을 기다리는 시간의 한도.
  static const _tokenRefreshTimeout = Duration(seconds: 30);

  /// 지금 로그인에게 회원 화면을 열어도 되는가. 필수 동의 확인을 켠 앱에서만 본다.
  static bool _memberGateOpen(WidgetRef ref) {
    if (!RequiredAgreementPolicy.enforced) return true;
    if (!ref.context.mounted) return false;
    return isMemberGateOpen(
      ref.read(requiredAgreementGateProvider),
      liveAuthUserId(),
    );
  }

  /// Returns `true` if navigation was handled successfully.
  static Future<bool> _handleQna(
    Uri uri,
    NavigationInfo navigationNotifier,
    WidgetRef ref,
  ) async {
    if (uri.pathSegments.length < 2) return false;
    final questionIdStr = uri.pathSegments[1];
    if (questionIdStr.isEmpty) return false;

    try {
      final threadId = int.parse(questionIdStr);
      // 문의는 계정의 것이다. 링크를 연 로그인이 응답을 기다리는 사이 끝나면(로그아웃,
      // 다른 계정, 같은 계정의 새 로그인) 열지 않는다(PICNIC-3353). 열면 앞 로그인의
      // 문의 제목과 상태가 다음 사람의 화면에 보인다. 계정 ID 만 비교하면 A → B → A 와
      // 같은 계정의 재로그인을 놓치므로 로그인(세션)으로 비교한다.
      final openedBy = liveAuthLogin();
      bool sameAccount() => isSameAuthLogin(liveAuthLogin(), openedBy);
      // 읽기에는 링크를 연 로그인의 토큰을 직접 싣는다. SDK 에 맡기면 토큰 갱신을
      // 기다리는 사이 로그인한 다른 계정의 토큰으로 나갈 수 있다. 직접 실은 토큰은
      // SDK 가 바꾸지 않으므로, SDK 가 갱신을 기다릴 토큰이면 먼저 갱신한다(SDK 가
      // 스스로 갱신하는 때에만). 기다린 뒤에는 로그인과 회원 확인을 다시 본다. 기다린
      // 뒤의 그 확인부터 요청을 만드는 데까지 await 가 없어야 한다.
      String? token;
      if (openedBy != null) {
        // 보내지 않을 읽기를 위해 갱신하지 않도록 회원 확인을 먼저 묻는다.
        if (!_memberGateOpen(ref)) return true;
        final usable = await refreshShortLivedAccessToken(
          timeout: _tokenRefreshTimeout,
        );
        if (!sameAccount() || !_memberGateOpen(ref)) return true;
        if (!usable) return false;
        token = liveAuthAccessToken();
      }
      // 스레드 행 하나만 읽는다. 메시지와 분류 이름은 문의 화면이 열린 뒤에 스스로
      // 읽는다(그 읽기도 읽기를 시작한 로그인의 토큰을 싣고, 화면이 사라지면 멈춘다).
      // 앱의 클라이언트를 그대로 쓴다(운영에서는 같은 인스턴스다).
      final repo = QnaRepository(client: supabase);
      final thread = await repo.getQaThread(threadId, accessToken: token);
      if (!sameAccount()) return true;
      final context = navigatorKey.currentContext;
      if (context == null) {
        logger.w('Navigator context가 없어 QnA 페이지를 열 수 없습니다');
        return true;
      }
      _pushFullScreenPage(
        context,
        navigationNotifier,
        QnaThreadDetailPage(thread: thread, syncNavigation: false),
        stillWanted: sameAccount,
      );
      return true;
    } catch (e, s) {
      logger.e('QnA thread 로드 실패: $questionIdStr', error: e, stackTrace: s);
      return false;
    }
  }

  static void _handleStaticPages(Uri uri, WidgetRef ref) {
    if (uri.pathSegments.contains('terms')) {
      uri.pathSegments.contains('ko')
          ? const TermsScreen(language: 'ko')
          : const TermsScreen(language: 'en');
    } else if (uri.pathSegments.contains('privacy')) {
      uri.pathSegments.contains('ko')
          ? const PrivacyScreen(language: 'ko')
          : const PrivacyScreen(language: 'en');
    } else {
      try {
        final userInfoNotifier = ref.read(userInfoProvider.notifier);
        userInfoNotifier.getUserProfiles();
      } catch (e) {
        logger.e('getUserProfiles 호출 중 오류: $e');
      }
    }
  }

  // --- Navigation helpers ---

  /// Pushes [targetPage] into the current portal's page stack.
  ///
  /// When the link points outside the current portal we switch to
  /// [fallbackPortal] first; the push then happens in the same turn, so the
  /// portal's home page is never shown on its own (PICNIC-2693).
  static void _pushToCurrentPortal(
    WidgetRef ref,
    NavigationInfo navigationNotifier,
    Widget targetPage, {
    required PortalType fallbackPortal,
    bool usePushKeepScreen = false,
  }) {
    final plan = DeepLinkNavigationPlanner.plan(
      currentPortal: ref.read(navigationInfoProvider).portalType,
      fallbackPortal: fallbackPortal,
      usePushKeepScreen: usePushKeepScreen,
    );

    final switchToPortal = plan.switchToPortal;
    if (switchToPortal != null) {
      navigationNotifier.setPortal(switchToPortal);
    }

    switch (plan.push) {
      case DeepLinkPushTarget.community:
        navigationNotifier.setCommunityCurrentPage(targetPage);
      case DeepLinkPushTarget.pic:
        navigationNotifier.setPicCurrentPage(targetPage);
      case DeepLinkPushTarget.novel:
        navigationNotifier.setNovelCurrentPage(targetPage);
      case DeepLinkPushTarget.voteKeepScreen:
        navigationNotifier.pushVotePageKeepScreen(targetPage);
      case DeepLinkPushTarget.vote:
        navigationNotifier.setCurrentPage(targetPage);
    }
  }

  /// Pushes a full-screen page with bottom nav hidden during navigation.
  ///
  /// 올리는 일은 다음 프레임 뒤로 미뤄진다. 그 사이 내비게이터가 사라졌거나(필수 동의
  /// 확인이 닫히면 앱 내비게이터가 없어진다) [stillWanted] 가 false 가 되면 올리지
  /// 않고 하단 내비게이션만 되돌린다.
  static void _pushFullScreenPage(
    BuildContext context,
    NavigationInfo navigationNotifier,
    Widget page, {
    bool Function()? stillWanted,
  }) {
    navigationNotifier.setShowBottomNavigation(false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted || !(stillWanted?.call() ?? true)) {
        navigationNotifier.setShowBottomNavigation(true);
        return;
      }
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => page))
          .whenComplete(() {
        navigationNotifier.setShowBottomNavigation(true);
      });
    });
  }
}
