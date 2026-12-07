import 'dart:async';

import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:picnic_lib/core/utils/app_initializer.dart';
import 'package:picnic_lib/data/models/common/banner.dart';
import 'package:picnic_lib/data/models/promotion/promotion_campaign.dart';
import 'package:picnic_lib/presentation/common/banner_image_descriptions.dart';
import 'package:picnic_lib/presentation/common/custom_pagination.dart';
import 'package:picnic_lib/presentation/common/candy_boost_banner.dart';
import 'package:picnic_lib/presentation/common/picnic_cached_network_image.dart';
import 'package:picnic_lib/presentation/common/picnic_image_request.dart';
import 'package:picnic_lib/presentation/common/picnic_image_prefetch.dart';
import 'package:picnic_lib/presentation/providers/banner_list_provider.dart';
import 'package:picnic_lib/presentation/providers/global_media_query.dart';
import 'package:picnic_lib/presentation/providers/promotion_badge_resolver_provider.dart';
import 'package:picnic_lib/presentation/widgets/error.dart';
import 'package:picnic_lib/ui/style.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shimmer/shimmer.dart';
import 'package:visibility_detector/visibility_detector.dart';

class CommonBanner extends ConsumerStatefulWidget {
  const CommonBanner(
    this.location,
    this.aspectRatio, {
    super.key,
    this.scheduler = const TimerCommonBannerScheduler(),
    this.onAutoplayMove,
  });

  final String location;
  final double aspectRatio;
  final CommonBannerScheduler scheduler;
  final ValueChanged<int>? onAutoplayMove;

  @override
  ConsumerState<CommonBanner> createState() => _CommonBannerState();
}

Duration commonBannerSlideDuration(int milliseconds) =>
    Duration(milliseconds: milliseconds > 0 ? milliseconds : 3000);

int commonBannerSafeIndex(int currentIndex, int length) =>
    length == 0 || currentIndex >= length ? 0 : currentIndex;

String _localizedBannerText(
  Map<String, dynamic> values,
  Locale locale, {
  bool allowEmpty = false,
}) {
  final keys = [
    locale.toLanguageTag(),
    if (locale.scriptCode == 'Hant' && locale.languageCode == 'zh') 'zh-TW',
    if (locale.scriptCode == 'Hans' && locale.languageCode == 'zh') 'zh-CN',
    locale.languageCode,
    if (locale.languageCode == 'fil') 'tl',
    'en',
    'ko',
  ];
  final normalized = {
    for (final entry in values.entries)
      entry.key.replaceAll('_', '-').toLowerCase(): entry.value,
  };
  for (final key in keys) {
    final value = values[key] ?? normalized[key.toLowerCase()];
    if (value is String && (allowEmpty || value.trim().isNotEmpty)) {
      return value;
    }
  }
  return '';
}

class _CommonBannerState extends ConsumerState<CommonBanner> {
  int _currentIndex = 0;
  SwiperController? _swiperController;
  CommonBannerScheduledTask? _autoplayTask;
  List<CommonBannerSlide> _slides = const [];
  String? _activeSlideId;
  String _slideSequence = '';
  int _slideRevision = 0;
  String? _autoplaySlideId;
  Duration? _autoplayDuration;
  int _autoplayGeneration = 0;
  final _prefetchScope = PicnicImagePrefetchScope();
  String? _prefetchSignature;
  int _prefetchGeneration = 0;
  List<PicnicImageRequest> _prefetchCandidates = const [];
  final Key _visibilityKey = UniqueKey();
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    // PicnicCachedNetworkImage 와 같은 설정이다. 이미지보다 먼저(로딩 중)
    // 그려지는 이 감지기가 기본 500ms 타이머를 만들면 모든 가시성 콜백이
    // 그 타이머를 기다린다.
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    _swiperController = SwiperController();
  }

  @override
  void dispose() {
    _cancelAutoplay();
    _prefetchGeneration++;
    _prefetchScope.dispose();
    VisibilityDetectorController.instance.forget(_visibilityKey);
    _swiperController?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CommonBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scheduler != widget.scheduler) _cancelAutoplay();
    if (oldWidget.location != widget.location) _clearSlides();
  }

  void _cancelAutoplay() {
    _autoplayGeneration++;
    _autoplayTask?.cancel();
    _autoplayTask = null;
    _autoplaySlideId = null;
    _autoplayDuration = null;
  }

  void _clearSlides() {
    _cancelAutoplay();
    _slides = const [];
    _activeSlideId = null;
    _currentIndex = 0;
    _slideSequence = '';
    _slideRevision++;
    _schedulePrefetch(const []);
  }

  void _schedulePrefetch(List<PicnicImageRequest> requests) {
    _prefetchCandidates = requests;
    _syncPrefetch(afterFrame: true);
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!mounted) return;
    final visible = info.visibleFraction > 0;
    if (visible == _isVisible) return;
    _isVisible = visible;
    _syncPrefetch(afterFrame: false);
  }

  /// 배너가 실제로 보일 때만 다음 슬라이드를 데운다.
  ///
  /// 홈은 IndexedStack 에서 다른 페이지에 가려져도 mount·layout 된 채 남고
  /// 자동재생도 계속 넘긴다. 가려지거나 스크롤로 벗어나면 대기 중인 후보를
  /// 비우고 다시 보이면 되살린다. 이미 시작된 다운로드는 끝까지 받는다.
  void _syncPrefetch({required bool afterFrame}) {
    final requests = _isVisible
        ? _prefetchCandidates
        : const <PicnicImageRequest>[];
    final signature = requests
        .map((r) => '${r.url}:${r.decodeWidth}:${r.decodeHeight}')
        .join('|');
    if (_prefetchSignature == signature) return;
    _prefetchSignature = signature;
    final generation = ++_prefetchGeneration;
    void apply() {
      if (mounted && generation == _prefetchGeneration) {
        _prefetchScope.replace(context, requests);
      }
    }

    // 빌드·레이아웃 중에는 프레임 뒤로 미루고, 가시성 콜백(프레임 밖)에서는
    // 새 프레임 없이도 바로 반영한다.
    if (afterFrame) {
      WidgetsBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  PicnicImageRequest _request(String url, Size size) =>
      PicnicImageRequest.resolve(
        context: context,
        imageUrl: url,
        width: size.width,
        height: size.height,
        cdnVariant: PicnicCdnImageVariant.large,
      );

  void _startAutoplay() {
    if (_slides.length < 2) {
      _cancelAutoplay();
      return;
    }
    final current = _slides[_currentIndex];
    if (_autoplayTask != null &&
        _autoplaySlideId == current.id &&
        _autoplayDuration == current.duration) {
      return;
    }
    _cancelAutoplay();
    _autoplaySlideId = current.id;
    _autoplayDuration = current.duration;
    final generation = _autoplayGeneration;
    _autoplayTask = widget.scheduler.schedule(current.duration, () {
      if (!mounted || generation != _autoplayGeneration || _slides.length < 2) {
        return;
      }
      _autoplayTask = null;
      _autoplayGeneration++;
      final nextIndex = (_currentIndex + 1) % _slides.length;
      widget.onAutoplayMove?.call(nextIndex);
      unawaited(_swiperController?.move(nextIndex));
    });
  }

  void _changeSlide(int index, int revision) {
    if (!mounted ||
        revision != _slideRevision ||
        index < 0 ||
        index >= _slides.length) {
      return;
    }
    if (_slides[index].id == _activeSlideId) return;
    setState(() {
      _currentIndex = index;
      _activeSlideId = _slides[index].id;
      _swiperController?.index = index;
    });
    _startAutoplay();
  }

  List<CommonBannerSlide> _ordinarySlides(
    List<BannerModel> banners,
    Size size,
  ) => [for (final item in banners) _ordinarySlide(item, size)];

  CommonBannerSlide _ordinarySlide(BannerModel item, Size size) {
    final locale = Localizations.localeOf(context);
    final request = _request(_localizedBannerText(item.image, locale), size);
    return CommonBannerSlide(
      id: 'ordinary:${item.id}',
      duration: commonBannerSlideDuration(item.duration),
      imageRequest: request,
      child: _buildBannerItem(
        item,
        size,
        request,
        _localizedBannerText(item.title, locale, allowEmpty: true),
      ),
    );
  }

  List<CommonBannerSlide> _homeSlides(
    List<BannerModel> ordinary,
    HomePromotionResolution resolved,
    Size size,
  ) {
    final emitted = <int>{};
    return [
      for (final slide in resolved.slides)
        if (emitted.add(slide.bannerId))
          _campaignSlide(
            id: 'campaign:${slide.bannerId}',
            duration: commonBannerSlideDuration(slide.durationMs),
            creative: slide.creative,
            size: size,
          ),
      ..._ordinarySlides(
        ordinary
            .where((banner) => !resolved.ownedBannerIds.contains(banner.id))
            .toList(),
        size,
      ),
    ];
  }

  CommonBannerSlide _campaignSlide({
    required String id,
    required Duration duration,
    required PromotionCreativeModel creative,
    required Size size,
  }) {
    final request = _request(
      creative.localizedImage(Localizations.localeOf(context).languageCode)!,
      size,
    );
    return CommonBannerSlide(
      id: id,
      duration: duration,
      imageRequest: request,
      child: CandyBoostBanner(creative: creative, imageRequest: request),
    );
  }

  Widget _renderSlides(List<CommonBannerSlide> slides) {
    if (slides.isEmpty) {
      _clearSlides();
      return const SizedBox.shrink();
    }
    final preservedIndex = slides.indexWhere(
      (slide) => slide.id == _activeSlideId,
    );
    _currentIndex = preservedIndex < 0 ? 0 : preservedIndex;
    _slides = slides;
    _activeSlideId = slides[_currentIndex].id;
    final nextRequest = slides.length > 1
        ? slides[(_currentIndex + 1) % slides.length].imageRequest
        : null;
    _schedulePrefetch([?nextRequest]);
    final sequence = slides.map((slide) => slide.id).join(',');
    if (_slideSequence != sequence) {
      _slideSequence = sequence;
      _slideRevision++;
    }
    final revision = _slideRevision;
    // Swiper reads this initial index when its slide sequence changes. Keep
    // ordinary rebuilds uncontrolled so swipes do not recreate its controller.
    _swiperController?.index = _currentIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && revision == _slideRevision) _startAutoplay();
    });
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: widget.aspectRatio,
          child: slides.length == 1
              ? KeyedSubtree(
                  key: ValueKey(slides.single.id),
                  child: slides.single.child,
                )
              : Swiper(
                  key: ValueKey(revision),
                  controller: _swiperController,
                  itemCount: slides.length,
                  itemBuilder: (_, index) => KeyedSubtree(
                    key: ValueKey(slides[index].id),
                    child: slides[index].child,
                  ),
                  onIndexChanged: (index) => _changeSlide(index, revision),
                  autoplay: false,
                  duration: 300,
                ),
        ),
        if (slides.length > 1)
          SizedBox(
            height: 20,
            child: CustomPagination(
              itemCount: slides.length,
              activeIndex: _currentIndex,
            ),
          ),
      ],
    );
  }

  Widget _buildBannerShimmer() {
    final width = ref.watch(globalMediaQueryProvider).size.width;
    return Shimmer.fromColors(
      baseColor: AppColors.grey300,
      highlightColor: AppColors.grey100,
      child: AspectRatio(
        aspectRatio: widget.aspectRatio,
        child: Container(width: width, color: Colors.white),
      ),
    );
  }

  Widget _buildBannerItem(
    BannerModel item,
    Size size,
    PicnicImageRequest request,
    String title,
  ) {
    final imageUrl = request.imageUrl;
    final isGif = imageUrl.toLowerCase().endsWith('.gif');
    final label = title.isNotEmpty ? title : bannerImageDescriptions[imageUrl];
    final link = item.link;
    final onTap = link == null || link.trim().isEmpty
        ? null
        : () => _openBannerLink(link);
    return Semantics(
      label: label,
      button: onTap != null,
      image: onTap == null && label != null,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 베너는 항상 고우선순위로 처리
            PicnicCachedNetworkImage(
              key: ValueKey('banner_${item.id}'),
              imageUrl: imageUrl,
              imageRequest: request,
              cdnVariant: PicnicCdnImageVariant.large,
              fit: BoxFit.cover,
              // 베너 최적화 설정
              priority: ImagePriority.high, // 베너는 높은 우선순위
              enableMemoryOptimization: true,
              enableProgressiveLoading: !isGif, // GIF가 아닌 경우만 점진적 로딩
              // 보이는 슬라이드만 받는다. 가려진 홈에서 자동재생이 넘긴 슬라이드나
              // 스크롤로 벗어난 배너는 다시 보일 때 받는다.
              lazyLoadingStrategy: LazyLoadingStrategy.viewport,
              timeout: const Duration(seconds: 12), // 베너는 조금 더 긴 타임아웃
              maxRetries: 3, // 베너는 더 많은 재시도
              width: size.width,
              height: size.height,
            ),
            if (title.isNotEmpty)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8.w),
                  color: Colors.black.withValues(alpha: 0.5),
                  child: Text(
                    title,
                    style: getTextStyle(
                      AppTypo.body14R,
                      Colors.white,
                    ).copyWith(overflow: TextOverflow.ellipsis),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openBannerLink(String link) async {
    try {
      final uri = Uri.parse(link);
      final isHttp = uri.scheme == 'http' || uri.scheme == 'https';
      final host = uri.host.toLowerCase();
      if (isHttp && host != 'applink.picnic.fan' && host != 'www.picnic.fan') {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await AppInitializer.handleDeepLink(ref, link);
      }
    } catch (_) {
      await AppInitializer.handleDeepLink(ref, link);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncBannerListState = ref.watch(
      asyncBannerListProvider(location: widget.location),
    );
    final campaign = widget.location == 'vote_home'
        ? ref.watch(
            homePromotionCampaignProvider(
              Localizations.localeOf(context).languageCode,
            ),
          )
        : null;
    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: _onVisibilityChanged,
      child: _buildState(asyncBannerListState, campaign),
    );
  }

  Widget _buildState(
    AsyncValue<List<BannerModel>> asyncBannerListState,
    AsyncValue<HomePromotionResolution>? campaign,
  ) {
    return asyncBannerListState.when(
      skipLoadingOnRefresh: false,
      skipError: false,
      data: (data) {
        // Never reuse account-bound campaign data during a refresh or error.
        final resolved = campaign?.when<HomePromotionResolution?>(
          skipLoadingOnRefresh: false,
          skipError: false,
          data: (value) => value,
          loading: () => null,
          error: (_, _) => null,
        );
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width;
            final size = Size(width, width / widget.aspectRatio);
            // Ordinary HOME rows exclude campaign-owned banners at the provider
            // boundary and can display while campaign data loads.
            return _renderSlides(
              resolved == null
                  ? _ordinarySlides(data, size)
                  : _homeSlides(data, resolved, size),
            );
          },
        );
      },
      loading: () {
        _clearSlides();
        return _buildBannerShimmer();
      },
      error: (error, stackTrace) {
        _clearSlides();
        return buildErrorView(
          context,
          error: error.toString(),
          stackTrace: stackTrace,
        );
      },
    );
  }
}

class CommonBannerSlide {
  const CommonBannerSlide({
    required this.id,
    required this.duration,
    required this.child,
    this.imageRequest,
  });
  final PicnicImageRequest? imageRequest;
  final String id;
  final Duration duration;
  final Widget child;
}

abstract interface class CommonBannerScheduledTask {
  void cancel();
}

abstract interface class CommonBannerScheduler {
  CommonBannerScheduledTask schedule(Duration delay, VoidCallback callback);
}

class TimerCommonBannerScheduler implements CommonBannerScheduler {
  const TimerCommonBannerScheduler();

  @override
  CommonBannerScheduledTask schedule(Duration delay, VoidCallback callback) =>
      _TimerCommonBannerScheduledTask(Timer(delay, callback));
}

class _TimerCommonBannerScheduledTask implements CommonBannerScheduledTask {
  _TimerCommonBannerScheduledTask(this.timer);
  final Timer timer;

  @override
  void cancel() => timer.cancel();
}
