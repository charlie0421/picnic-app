import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/providers/blue_check_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/ui/presentation_tokens.dart';
import 'package:picnic_lib/ui/style.dart';

const _blueCheckAccent = Color(0xFF175EB3);

class BlueCheckBadge extends ConsumerWidget {
  const BlueCheckBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(blueCheckProvider);
    final profileId = ref.watch(userInfoProvider).value?.id;
    if (controller == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final status = controller.status;
        if (profileId == null ||
            controller.ownerId != profileId ||
            status?.enabled != true ||
            status?.phoneVerified != true) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Tooltip(
            message: AppLocalizations.of(context).blue_check_verified,
            child: Icon(
              Icons.verified,
              key: const Key('blue-check-badge'),
              color: _blueCheckAccent,
              size: 24,
              semanticLabel: AppLocalizations.of(context).blue_check_verified,
            ),
          ),
        );
      },
    );
  }
}

class BlueCheckSection extends ConsumerStatefulWidget {
  const BlueCheckSection({
    super.key,
    this.onOpen,
    this.initiallyExpanded = false,
  });

  final VoidCallback? onOpen;
  final bool initiallyExpanded;

  @override
  ConsumerState<BlueCheckSection> createState() => _BlueCheckSectionState();
}

class _BlueCheckSectionState extends ConsumerState<BlueCheckSection>
    with WidgetsBindingObserver {
  late bool _expanded = widget.initiallyExpanded;
  BlueCheckController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // SMS notification shade and control center can be inactive without
    // backgrounding. Preserve the form until hidden, paused, or detached.
    if (state == AppLifecycleState.inactive) return;
    _controller?.setActive(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _controller = ref.watch(blueCheckProvider);
    final controller = _controller;
    final profileId = ref.watch(userInfoProvider).value?.id;
    if (controller == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final status = controller.status;
        if (profileId == null || controller.ownerId != profileId) {
          return const SizedBox.shrink();
        }
        final l = AppLocalizations.of(context);
        if (status?.enabled != true) {
          if (!controller.canRecoverStatus) return const SizedBox.shrink();
          if (controller.statusLoading) return const LinearProgressIndicator();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.blue_check_error_unavailable),
              OutlinedButton(
                key: const Key('blue-status-retry'),
                onPressed: controller.refresh,
                child: Text(l.common_retry_label),
              ),
            ],
          );
        }
        final verified = status!.phoneVerified;
        final needsProfile = !status.hasBirthDate || !status.hasRewardGender;
        final hasSupportedRegion = status.supportedRegions.isNotEmpty;
        final canOpen = verified
            ? needsProfile
            : hasSupportedRegion ||
                  controller.hasRequest ||
                  controller.failure != null;
        final expanded = _expanded && canOpen && widget.onOpen == null;
        final actionLabel = !canOpen
            ? null
            : expanded
            ? l.label_button_close
            : verified
            ? l.blue_check_enter_profile
            : l.blue_check_start_verification;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BlueCheckStatusCard(
                phoneStatus: verified
                    ? l.blue_check_phone_complete
                    : l.blue_check_phone_incomplete,
                bonusStatus: status.purchaseEligible
                    ? l.blue_check_bonus_eligible
                    : verified && needsProfile
                    ? l.blue_check_bonus_setup_needed
                    : l.blue_check_bonus_ineligible,
                phoneNotice:
                    !verified && !hasSupportedRegion && !controller.hasRequest
                    ? l.blue_check_error_disabled
                    : null,
                actionLabel: actionLabel,
                actionIcon: widget.onOpen != null
                    ? Icons.chevron_right
                    : expanded
                    ? Icons.expand_less
                    : Icons.expand_more,
                onPressed: !canOpen || controller.busy
                    ? null
                    : widget.onOpen ??
                          () => setState(() => _expanded = !_expanded),
              ),
              if (expanded) ...[
                const SizedBox(height: 12),
                _BlueCheckForm(
                  key: ValueKey(controller.inputRevision),
                  controller: controller,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _BlueCheckStatusCard extends StatelessWidget {
  const _BlueCheckStatusCard({
    required this.phoneStatus,
    required this.bonusStatus,
    required this.phoneNotice,
    required this.actionLabel,
    required this.actionIcon,
    required this.onPressed,
  });

  final String phoneStatus;
  final String bonusStatus;
  final String? phoneNotice;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final radius = BorderRadius.circular(16);
    return Material(
      color: const Color(0xFFF3F8FF),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: Color(0xFFCEDFF6)),
      ),
      child: InkWell(
        key: const Key('blue-check-entry'),
        borderRadius: radius,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 22,
                    color: _blueCheckAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.blue_check_title,
                      style: PicnicUi.text(size: 16, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _statusRow(l.blue_check_phone_status, phoneStatus),
              const SizedBox(height: 4),
              _statusRow(l.blue_check_bonus_status, bonusStatus),
              if (phoneNotice case final notice?) ...[
                const SizedBox(height: 8),
                Text(
                  notice,
                  style: PicnicUi.text(color: PicnicUi.secondaryText),
                ),
              ],
              if (actionLabel case final label?) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: PicnicUi.text(
                          weight: FontWeight.w700,
                          color: onPressed == null
                              ? PicnicUi.secondaryText
                              : _blueCheckAccent,
                        ),
                      ),
                    ),
                    Icon(actionIcon, size: 20, color: _blueCheckAccent),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusRow(String label, String value) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 12,
    runSpacing: 2,
    children: [
      Text(label, style: PicnicUi.text(color: PicnicUi.secondaryText)),
      Text(value, style: PicnicUi.text(weight: FontWeight.w700)),
    ],
  );
}

class _BlueCheckForm extends StatefulWidget {
  const _BlueCheckForm({super.key, required this.controller});
  final BlueCheckController controller;

  @override
  State<_BlueCheckForm> createState() => _BlueCheckFormState();
}

class _BlueCheckFormState extends State<_BlueCheckForm> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  DateTime? _birthDate;
  String? _gender;
  String? _region;
  BlueCheckController get c => widget.controller;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final revision = c.inputRevision;
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: AppColors.primary500),
        ),
        child: child!,
      ),
    );
    if (mounted && revision == c.inputRevision && !c.busy && picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final status = c.status!;
    final regions = status.supportedRegions;
    final hasSupportedRegion = regions.isNotEmpty;
    if (!regions.contains(_region)) _region = regions.firstOrNull;
    final controls = <Widget>[];
    if (status.phoneVerified) {
      if (!status.hasBirthDate || !status.hasRewardGender) {
        controls.add(
          Text(
            l.blue_check_benefit_setup,
            key: const Key('blue-benefit-setup'),
          ),
        );
        if (!status.hasBirthDate) {
          controls.add(
            OutlinedButton(
              key: const Key('blue-birth-date'),
              onPressed: c.busy ? null : _pickDate,
              child: Text(
                _birthDate == null
                    ? l.goonghap_birthday
                    : DateFormat.yMMMd(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(_birthDate!),
              ),
            ),
          );
        }
        if (!status.hasRewardGender) {
          controls.add(
            DropdownButtonFormField<String>(
              key: const Key('blue-gender'),
              initialValue: _gender,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.goonghap_gender),
              items: [
                DropdownMenuItem(
                  value: 'male',
                  child: Text(l.goonghap_gender_male),
                ),
                DropdownMenuItem(
                  value: 'female',
                  child: Text(l.goonghap_gender_female),
                ),
              ],
              onChanged: c.busy
                  ? null
                  : (value) => setState(() => _gender = value),
            ),
          );
        }
        controls.add(
          FilledButton(
            key: const Key('blue-benefit-save'),
            onPressed: c.busy
                ? null
                : () => c.saveBenefits(birthDate: _birthDate, gender: _gender),
            child: Text(l.blue_check_save),
          ),
        );
      }
    } else {
      controls.add(Text(l.blue_check_privacy));
      if (hasSupportedRegion || c.hasRequest) {
        if (hasSupportedRegion && (!c.hasRequest || (c.busy && c.pending))) {
          controls.add(
            DropdownButtonFormField<String>(
              key: const Key('blue-region'),
              initialValue: _region,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.blue_check_region),
              items: regions
                  .map(
                    (region) =>
                        DropdownMenuItem(value: region, child: Text(region)),
                  )
                  .toList(),
              onChanged: c.busy
                  ? null
                  : (value) => setState(() => _region = value),
            ),
          );
          controls.add(
            TextFormField(
              key: const Key('blue-phone'),
              controller: _phone,
              enabled: !c.busy,
              keyboardType: TextInputType.phone,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(labelText: l.blue_check_phone),
            ),
          );
        }
        if (!c.hasRequest) {
          controls.add(
            FilledButton(
              key: const Key('blue-send'),
              onPressed: c.busy
                  ? null
                  : () => c.send(phone: _phone.text, region: _region!),
              child: Text(l.blue_check_send),
            ),
          );
        } else if (c.expired || c.phoneInUse) {
          controls.add(
            OutlinedButton(
              key: const Key('blue-restart'),
              onPressed: c.canRestart ? c.restart : null,
              child: Text(
                c.phoneInUse
                    ? l.blue_check_change_number
                    : l.blue_check_restart,
              ),
            ),
          );
        } else if (c.pending) {
          controls.add(
            OutlinedButton(
              key: const Key('blue-retry'),
              onPressed: hasSupportedRegion && c.canRetry ? c.retry : null,
              child: Text(l.common_retry_label),
            ),
          );
          controls.add(
            OutlinedButton(
              key: const Key('blue-restart'),
              onPressed: c.canRestart ? c.restart : null,
              child: Text(l.blue_check_restart),
            ),
          );
        } else if (c.hasChallenge) {
          controls.add(
            TextFormField(
              key: const Key('blue-code'),
              controller: _code,
              enabled: !c.busy,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(labelText: l.blue_check_code),
            ),
          );
          controls.add(Text(l.blue_check_expires(c.expiresSeconds)));
          controls.add(
            FilledButton(
              key: const Key('blue-confirm'),
              onPressed: c.busy
                  ? null
                  : () {
                      final code = _code.text;
                      _code.clear();
                      c.confirm(code);
                    },
              child: Text(l.blue_check_confirm),
            ),
          );
          controls.add(
            OutlinedButton(
              key: const Key('blue-resend'),
              onPressed: hasSupportedRegion && c.canRestart
                  ? () {
                      _code.clear();
                      c.resend();
                    }
                  : null,
              child: Text(l.blue_check_resend),
            ),
          );
          controls.add(
            TextButton(
              key: const Key('blue-restart'),
              onPressed: c.canRestart ? c.restart : null,
              child: Text(l.blue_check_restart),
            ),
          );
        }
        if (c.resendSeconds > 0) {
          controls.add(Text(l.blue_check_wait(c.resendSeconds)));
        }
      }
    }
    if (c.failure != null) {
      controls.add(
        Semantics(
          liveRegion: true,
          child: Text(
            _message(l, c.failure!),
            style: TextStyle(color: AppColors.statusError),
          ),
        ),
      );
    }
    if (c.busy) controls.add(const LinearProgressIndicator());
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: controls
            .map(
              (child) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: child,
              ),
            )
            .toList(),
      ),
    );
  }

  String _message(AppLocalizations l, BlueCheckFailure failure) =>
      switch (failure) {
        BlueCheckFailure.invalidInput => l.blue_check_error_input,
        BlueCheckFailure.unsupportedRegion => l.blue_check_error_region,
        BlueCheckFailure.clientIpUnavailable => l.blue_check_error_network,
        BlueCheckFailure.disabled => l.blue_check_error_disabled,
        BlueCheckFailure.requestConflict => l.blue_check_error_conflict,
        BlueCheckFailure.pending => l.blue_check_error_pending,
        BlueCheckFailure.expired => l.blue_check_error_expired,
        BlueCheckFailure.incorrectCode => l.blue_check_error_code,
        BlueCheckFailure.limited => l.blue_check_error_limited,
        BlueCheckFailure.phoneInUse => l.blue_check_error_phone_in_use,
        BlueCheckFailure.unavailable => l.blue_check_error_unavailable,
      };
}
