import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:overlay_loading_progress/overlay_loading_progress.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/core/utils/date.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/core/utils/vote_share_util.dart';
import 'package:picnic_lib/data/models/vote/artist.dart';
import 'package:picnic_lib/data/models/vote/artist_group.dart';
import 'package:picnic_lib/data/models/vote/vote.dart';
import 'package:picnic_lib/l10n.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/avatar_container.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/common/picnic_cached_network_image.dart';
import 'package:picnic_lib/presentation/common/share_section.dart';
import 'package:picnic_lib/presentation/common/vote_share.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/presentation/widgets/ui/large_popup.dart';
import 'package:picnic_lib/presentation/widgets/vote/voting/voting_complete_helper.dart';
import 'package:picnic_lib/presentation/widgets/vote/voting/voting_dialog_widgets.dart';
import 'package:picnic_lib/ui/style.dart';

/// Lines an artist or group name may take in the completion popup.
///
/// Names come from the server with no length limit, and the popup is scaled
/// down as a whole to fit its natural height, so an unbounded name used to
/// shrink everything with it — the save button was drawn at about 14x8 px for
/// a 96-character name. Capping the lines caps the natural height, which puts
/// a floor under the scale.
const int _kNameMaxLines = 2;

Future showVotingCompleteDialog({
  required BuildContext context,
  required VoteModel voteModel,
  required VoteItemModel voteItemModel,
  required Map<String, dynamic> result,
}) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return VotingCompleteDialog(
        voteModel: voteModel,
        voteItemModel: voteItemModel,
        result: result,
      );
    },
  );
}

class VotingCompleteDialog extends ConsumerStatefulWidget {
  final VoteModel voteModel;
  final VoteItemModel voteItemModel;
  final Map<String, dynamic> result;

  const VotingCompleteDialog({
    super.key,
    required this.voteModel,
    required this.voteItemModel,
    required this.result,
  });

  @override
  ConsumerState<VotingCompleteDialog> createState() =>
      _VotingCompleteDialogState();
}

class _VotingCompleteDialogState extends ConsumerState<VotingCompleteDialog> {
  bool _isSaving = false;
  final GlobalKey _globalKey = GlobalKey();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userInfo = ref.watch(userInfoProvider);

    return RepaintBoundary(
      key: _globalKey,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        backgroundColor: Colors.transparent,
        // This popup is captured as the shared vote image, so it cannot
        // scroll: a scroll view only renders what is on screen and the
        // capture would lose the rest. Instead the whole card is laid out at
        // its natural size and then scaled down as one piece when the window
        // is shorter than it. One scale for everything keeps what is shown
        // and what is shared identical, which is the property the capture
        // depends on. scaleDown never enlarges, so roomy windows are
        // untouched.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: LargePopupWidget(
            showCloseButton: false,
            backgroundColor: AppColors.secondary500,
            content: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    width: 203.w,
                    // Every box below states a *minimum*, never a fixed extent.
                    // The design heights hold at 1.0x; past that the label is
                    // taller than the box and a fixed height clips it. Growing
                    // is safe because the popup is scaled to fit further down.
                    constraints: const BoxConstraints(minHeight: 51),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.grey00,
                      borderRadius: BorderRadius.circular(26.r),
                      border: Border.all(
                        color: AppColors.primary500,
                        width: 2.5.r,
                        strokeAlign: BorderSide.strokeAlignInside,
                      ),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      width: 195.w,
                      constraints: const BoxConstraints(minHeight: 43),
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26.r),
                        border: Border.all(
                          color: AppColors.secondary500,
                          width: 2.5.r,
                          strokeAlign: BorderSide.strokeAlignInside,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Image.asset(
                            package: 'picnic_lib',
                            'assets/icons/header/star.png',
                            width: 24.w,
                            height: 24,
                          ),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).text_vote_complete,
                              style: getTextStyle(
                                AppTypo.title18B,
                                AppColors.point900,
                              ).copyWith(height: 1),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Image.asset(
                            package: 'picnic_lib',
                            'assets/icons/header/star.png',
                            width: 24.w,
                            height: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 291.w,
                    constraints: const BoxConstraints(minHeight: 70),
                    padding: EdgeInsets.only(left: 12.w),
                    decoration: BoxDecoration(
                      color: AppColors.grey00,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: AppColors.primary500,
                        width: 1.5.r,
                        strokeAlign: BorderSide.strokeAlignInside,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(48.r),
                          child: ProfileImageContainer(
                            avatarUrl: userInfo.value?.avatarUrl,
                            width: 48,
                            height: 48,
                            borderRadius: 48,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        // Without Expanded this column took its natural width,
                        // so the date's ellipsis had nothing to ellipsise
                        // against and the row ran past the card on every
                        // viewport, 58px even on a stock portrait phone.
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userInfo.value?.nickname ?? '',
                                style: getTextStyle(
                                  AppTypo.caption12B,
                                  AppColors.grey900,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatLocalDateTime(
                                  VotingCompleteHelper.parseUpdatedAt(
                                    widget.result,
                                  ),
                                ),
                                style: getTextStyle(
                                  AppTypo.caption12R,
                                  AppColors.grey600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 291.w,
                    decoration: BoxDecoration(
                      color: AppColors.grey00,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: AppColors.primary500,
                        width: 1.5.r,
                        strokeAlign: BorderSide.strokeAlignInside,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.only(
                            top: 8,
                            bottom: 8,
                            left: 24.w,
                            right: 24.w,
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Expanded(
                                child: Text(
                                  getLocaleTextFromJson(widget.voteModel.title),
                                  style: getTextStyle(
                                    AppTypo.caption12B,
                                    AppColors.grey900,
                                  ),
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          color: AppColors.grey300,
                          indent: 13.w,
                          endIndent: 13.w,
                          thickness: 1,
                          height: 1,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: EdgeInsets.only(right: 16.w),
                          // The portrait and the amount card have to end up the
                          // same height, and that height has to follow their
                          // content. A fixed 120 clipped both once the text
                          // outgrew it: the amount card by up to 95px.
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  flex: 1,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 120,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: () {
                                        if ((widget.voteItemModel.artist?.id ??
                                                    0) !=
                                                0 &&
                                            widget.voteItemModel.artist !=
                                                null) {
                                          return _artist(
                                            widget.voteItemModel.artist!,
                                          );
                                        } else if (widget
                                                .voteItemModel
                                                .artistGroup !=
                                            null) {
                                          return _group(
                                            widget.voteItemModel.artistGroup!,
                                          );
                                        } else {
                                          // fallback: 기본 위젯 반환
                                          return [
                                            Container(
                                              width: 60,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: AppColors.grey200,
                                              ),
                                              child: Icon(
                                                Icons.person,
                                                size: 30,
                                                color: AppColors.grey500,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Unknown Artist',
                                              style: getTextStyle(
                                                AppTypo.body16B,
                                                AppColors.grey900,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ];
                                        }
                                      }(),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  flex: 1,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 120,
                                    ),
                                    child: _buildVoteAmountHighlight(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  if (!_isSaving)
                    ShareSection(
                      saveButtonText: AppLocalizations.of(context).save,
                      shareButtonText: AppLocalizations.of(context).share,
                      onSave: () {
                        if (_isSaving) return;
                        ShareUtils.saveImage(
                          _globalKey,
                          onStart: () {
                            OverlayLoadingProgress.start(
                              context,
                              color: AppColors.primary500,
                            );
                            setState(() => _isSaving = true);
                          },
                          onComplete: () {
                            OverlayLoadingProgress.stop();
                            setState(() => _isSaving = false);
                          },
                        );
                      },
                      onShare: () async {
                        if (_isSaving) return;
                        final artist =
                            (widget.voteItemModel.artist?.id ?? 0) != 0
                            ? getLocaleTextFromJson(
                                widget.voteItemModel.artist?.name ?? {},
                              )
                            : getLocaleTextFromJson(
                                widget.voteItemModel.artistGroup?.name ?? {},
                              );
                        final voteTitle = getLocaleTextFromJson(
                          widget.voteModel.title,
                        );

                        logger.i(
                          'Environment.appLinkPrefix: ${Environment.appLinkPrefix}',
                        );
                        if (navigatorKey.currentContext != null) {
                          await shareVote(
                            context,
                            voteId: widget.voteModel.id,
                            captureKey: _globalKey,
                            title: voteTitle,
                            message:
                                '$artist - $voteTitle ${AppLocalizations.of(navigatorKey.currentContext!).vote_share_message} 🎉',
                            hashtag:
                                '#Picnic #Vote #PicnicApp #${voteTitle.replaceAll(' ', '')}',
                            onStart: () {
                              if (!mounted) return;
                              OverlayLoadingProgress.start(
                                context,
                                color: AppColors.primary500,
                              );
                              setState(() => _isSaving = true);
                            },
                            // The dialog can close (system back) while the
                            // link share waits for Branch.
                            onComplete: () {
                              OverlayLoadingProgress.stop();
                              if (mounted) {
                                setState(() => _isSaving = false);
                              }
                            },
                          );
                        }
                      },
                    ),
                  SizedBox(height: 4),
                  Image.asset('assets/app_icon_128.png', width: 50),
                ],
              ),
            ),
            closeButton: _isSaving ? Container() : null,
          ),
        ),
      ),
    );
  }

  Widget _buildVoteAmountHighlight() {
    final addedVoteTotal = VotingCompleteHelper.extractAddedVoteTotal(
      widget.result,
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: LinearGradient(
          colors: [AppColors.primary500, AppColors.secondary500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary500.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            AppLocalizations.of(context).vote_completed_message,
            style: getTextStyle(
              AppTypo.caption12B,
              Colors.white.withValues(alpha: 0.9),
            ),
          ),
          SizedBox(height: 8.h),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: addedVoteTotal),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Text(
                '+${NumberFormat.decimalPattern().format(value)}',
                style: getTextStyle(
                  AppTypo.title18B,
                  Colors.white,
                ).copyWith(fontSize: 26.sp, height: 1),
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _artist(ArtistModel artist) {
    return [
      SizedBox(
        width: 60,
        height: 60,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(60.r),
          child: PicnicCachedNetworkImage(
            imageUrl: artist.image ?? '',
            width: 60,
            height: 60,
            cdnVariant: PicnicCdnImageVariant.avatar,
            placeholder: VoteDetailPortraitCachePlaceholder(
              imageUrl: artist.image ?? '',
            ),
            lazyLoadingStrategy: LazyLoadingStrategy.none,
            priority: ImagePriority.high,
          ),
        ),
      ),
      Text(
        getLocaleTextFromJson(artist.name),
        style: getTextStyle(AppTypo.body16B, AppColors.grey900),
        textAlign: TextAlign.center,
        maxLines: _kNameMaxLines,
        overflow: TextOverflow.ellipsis,
      ),
      // artistGroup이 null인 경우를 안전하게 처리
      if (artist.artistGroup?.name != null)
        Text(
          getLocaleTextFromJson(artist.artistGroup!.name),
          style: getTextStyle(
            AppTypo.caption12R,
            AppColors.grey600,
          ).copyWith(height: .8),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
    ];
  }

  List<Widget> _group(ArtistGroupModel group) {
    return [
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(120),
          border: Border.all(color: AppColors.primary500, width: 1.5.r),
        ),
        // The tight box is load-bearing, not decoration. PicnicCachedNetworkImage
        // contains a LayoutBuilder, which cannot answer an intrinsic query, and
        // the IntrinsicHeight above this row asks for one. A tightly sized
        // parent answers 60 without descending, so the query stops here. The
        // artist branch has had this box all along; the group branch had not,
        // which is why only the group path asserted.
        child: SizedBox(
          width: 60,
          height: 60,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(60.r),
            // ArtistGroupModel.image is nullable. The artist branch already
            // hands an empty URL to the image widget, which shows its
            // placeholder; the group branch force-unwrapped and threw.
            child: PicnicCachedNetworkImage(
              imageUrl: group.image ?? '',
              width: 60,
              height: 60,
              cdnVariant: PicnicCdnImageVariant.avatar,
              placeholder: VoteDetailPortraitCachePlaceholder(
                imageUrl: group.image ?? '',
              ),
              lazyLoadingStrategy: LazyLoadingStrategy.none,
              priority: ImagePriority.high,
            ),
          ),
        ),
      ),
      Text(
        getLocaleTextFromJson(group.name),
        style: getTextStyle(AppTypo.body16B, AppColors.grey900),
        textAlign: TextAlign.center,
        maxLines: _kNameMaxLines,
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        getLocaleTextFromJson(group.name),
        style: getTextStyle(
          AppTypo.caption12R,
          AppColors.grey600,
        ).copyWith(height: .8),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ];
  }

  @override
  void dispose() {
    super.dispose();
  }
}

class TrianglePainter extends CustomPainter {
  final Color color;

  TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
