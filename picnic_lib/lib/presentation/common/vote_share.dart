import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:picnic_lib/core/utils/deeplink.dart';
import 'package:picnic_lib/core/utils/vote_share_util.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/ui/presentation_tokens.dart';

/// How a vote is shared.
enum VoteShareMode {
  /// The captured image with the message, the hashtags and the link as text.
  image,

  /// The message and the link as text, without an image.
  link,
}

/// Asks how to share a vote. Answers null when the user closes the sheet.
///
/// Some messengers drop the text of a share that has an image (KakaoTalk on
/// Android keeps only the image). The vote link is in that text, so an image
/// share does not bring the link there. The app cannot know the target app
/// before the share, so the user selects.
Future<VoteShareMode?> showVoteShareModeSheet(BuildContext context) {
  return showModalBottomSheet<VoteShareMode>(
    context: context,
    backgroundColor: PicnicUi.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    clipBehavior: Clip.antiAlias,
    useSafeArea: true,
    // Without this, the sheet stops at 9/16 of the screen height, and large
    // text does not fit.
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      // `useSafeArea` keeps the sheet off the top and the sides only. The
      // sheet goes to the bottom edge, below the system bar.
      return SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The grip is out of the scroll, so a drag on it always moves the
            // sheet.
            const SizedBox(height: 8),
            Container(
              key: const ValueKey('vote-share-sheet-grip'),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: PicnicUi.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            // Large text on a short screen is higher than the sheet.
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _VoteShareModeOption(
                      key: const ValueKey('vote-share-mode-image'),
                      icon: 'assets/icons/post_media_style=line.svg',
                      title: l10n.share_mode_image_title,
                      description: l10n.share_mode_image_description,
                      onTap: () =>
                          Navigator.of(sheetContext).pop(VoteShareMode.image),
                    ),
                    Divider(height: 1, color: PicnicUi.border),
                    _VoteShareModeOption(
                      key: const ValueKey('vote-share-mode-link'),
                      icon: 'assets/icons/post_link_style=line.svg',
                      title: l10n.share_mode_link_title,
                      description: l10n.share_mode_link_description,
                      onTap: () =>
                          Navigator.of(sheetContext).pop(VoteShareMode.link),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _VoteShareModeOption extends StatelessWidget {
  const _VoteShareModeOption({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  /// An SVG file in picnic_lib. Not an [Icons] glyph: a Shorebird patch
  /// cannot add glyphs to the icon font of the store build, but this file is
  /// in the store build.
  final String icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: PicnicUi.minimumTapTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                SvgPicture.asset(
                  package: 'picnic_lib',
                  icon,
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(PicnicUi.ink, BlendMode.srcIn),
                  // The icon only decorates: the option is a button.
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: PicnicUi.text(size: 16, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: PicnicUi.text(
                          size: 13,
                          color: PicnicUi.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Where the share sheet points on an iPad: the part of the box of [context]
/// that is on the screen. When none of the box is on the screen, a point at
/// the screen center.
///
/// The screen is the app's view, not the MediaQuery size: on an iPad,
/// FixedWidthLayout tells its 600pt column a narrower size, but the box
/// position is in view coordinates.
///
/// On an iPad the share sheet is a popover, and the share fails without this
/// position. Other devices do not use it.
Rect voteShareOrigin(BuildContext context) {
  final view = View.maybeOf(context);
  final screen =
      Offset.zero &
      (view == null
          ? MediaQuery.sizeOf(context)
          : view.physicalSize / view.devicePixelRatio);
  final box = context.findRenderObject();
  if (box is RenderBox && box.attached && box.hasSize) {
    final visible = (box.localToGlobal(Offset.zero) & box.size).intersect(
      screen,
    );
    if (visible.width > 0 && visible.height > 0) return visible;
  }
  return Rect.fromCenter(center: screen.center, width: 1, height: 1);
}

/// A point at the center of the app's view: the share sheet position for a
/// link share whose screen is gone.
Rect _viewCenter() {
  final view = WidgetsBinding.instance.platformDispatcher.implicitView;
  final size = view == null
      ? Size.zero
      : view.physicalSize / view.devicePixelRatio;
  return Rect.fromCenter(center: size.center(Offset.zero), width: 1, height: 1);
}

/// The capture keys of the shares in progress. An image share asks for the
/// link before [shareVote]'s `onStart`, so its share button stays active
/// while Branch is slow.
final Set<GlobalKey> _sharesInProgress = <GlobalKey>{};

/// Shares the vote [voteId] in the way that the user selects.
///
/// [title] is the title of the Branch link and of its preview card.
/// [message] is the first line of the shared text. [hashtag] and
/// [captureKey] are for the image share only.
///
/// An image share calls [onStart] and [onComplete] around the capture, after
/// the link is ready: the same order as before the user could select. A link
/// share calls them around the link request and the share.
///
/// Nothing is shared when the user closes the sheet or when the screen of
/// [context] leaves while the sheet is open. A call while a share of the
/// same [captureKey] is in progress does nothing.
Future<void> shareVote(
  BuildContext context, {
  required int voteId,
  required GlobalKey captureKey,
  required String title,
  required String message,
  required String hashtag,
  VoidCallback? onStart,
  VoidCallback? onComplete,
}) async {
  if (!_sharesInProgress.add(captureKey)) return;
  try {
    final mode = await showVoteShareModeSheet(context);
    if (mode == null || !context.mounted) return;

    // A null link makes each share use the download link. The share sheet
    // position is measured just before each native share: an iPad can turn
    // while Branch is slow or while the capture runs.
    Future<String?> createLink() =>
        createShareLink(title, voteShareUrl(voteId), ogTitle: title);

    switch (mode) {
      case VoteShareMode.image:
        final link = await createLink();
        // The capture needs the screen.
        if (!context.mounted) return;
        await ShareUtils.shareToSocial(
          captureKey,
          message: message,
          hashtag: hashtag,
          downloadLink: link,
          sharePositionOriginOf: () =>
              context.mounted ? voteShareOrigin(context) : _viewCenter(),
          onStart: onStart,
          onComplete: onComplete,
        );
      case VoteShareMode.link:
        onStart?.call();
        try {
          final link = await createLink();
          await ShareUtils.shareLink(
            message: message,
            link: link,
            // A link share goes on when its screen is gone.
            sharePositionOrigin: context.mounted
                ? voteShareOrigin(context)
                : _viewCenter(),
          );
        } finally {
          onComplete?.call();
        }
    }
  } finally {
    _sharesInProgress.remove(captureKey);
  }
}
