import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Picnic Portal keeps this channel alive while mounted. Hosts without the
/// drawer callback start uncovered; it does not enable the Blue feature.
final picnicPortalDrawerOpenProvider =
    NotifierProvider.autoDispose<PicnicPortalDrawerOpen, bool>(
      PicnicPortalDrawerOpen.new,
    );

class PicnicPortalDrawerOpen extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool open) => state = open;
}
