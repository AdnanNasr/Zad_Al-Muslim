import 'package:flutter_svg/svg.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zad_al_muslim/core/common/providers/daily_content_provider.dart';

class TodayDuaa extends ConsumerStatefulWidget {
  const TodayDuaa({super.key});

  @override
  ConsumerState<TodayDuaa> createState() => _TodayDuaaState();
}

class _TodayDuaaState extends ConsumerState<TodayDuaa> {
  Timer? _copiedMessageTimer;
  bool _showCopiedMessage = false;
  bool _isExpanded = false;

  @override
  void dispose() {
    _copiedMessageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duaaAsync = ref.watch(dailyDuaaProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Material(
        color: colorScheme.surface,
        elevation: 0,

        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: duaaAsync.when(
            data: (duaaText) {
              return _DuaaContent(
                duaaText: duaaText,
                showCopiedMessage: _showCopiedMessage,
                isExpanded: _isExpanded,
                onToggleExpanded: () {
                  setState(() => _isExpanded = !_isExpanded);
                },
                onCopy: () => _copyDuaa(duaaText),
                onShare: () => _shareDuaa(duaaText),
              );
            },
            loading: () => const _DuaaLoading(),
            error: (_, _) {
              return _DuaaError(
                onRetry: () {
                  ref.invalidate(dailyDuaaProvider);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _copyDuaa(String duaaText) async {
    final text = '$duaaText\n\n${AppLocalizations.of(context)!.homeBrand}';

    await Clipboard.setData(ClipboardData(text: text));

    if (!mounted) return;

    _copiedMessageTimer?.cancel();

    setState(() {
      _showCopiedMessage = true;
    });

    _copiedMessageTimer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;

      setState(() {
        _showCopiedMessage = false;
      });
    });
  }

  Future<void> _shareDuaa(String duaaText) async {
    await SharePlus.instance.share(
      ShareParams(
        text: '$duaaText\n\n${AppLocalizations.of(context)!.homeBrand}',
      ),
    );
  }
}

class _DuaaContent extends StatelessWidget {
  const _DuaaContent({
    required this.duaaText,
    required this.showCopiedMessage,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.onCopy,
    required this.onShare,
  });

  final String duaaText;
  final bool showCopiedMessage;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _DuaaHeader(),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.format_quote_rounded,
                  size: 26,
                  color: colorScheme.primary.withValues(alpha: 0.65),
                ),

                const SizedBox(height: 8),

                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    duaaText,
                    textAlign: TextAlign.center,
                    maxLines: isExpanded ? null : 4,
                    overflow: isExpanded ? null : TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                      height: 1.8,
                    ),
                  ),
                ),

                ...[
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: onToggleExpanded,
                    icon: Icon(
                      isExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                    ),
                    label: Text(
                      isExpanded
                          ? AppLocalizations.of(context)!.homeShowLess
                          : AppLocalizations.of(context)!.homeShowDua,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SizeTransition(
                  sizeFactor: animation,
                  alignment: Alignment.topCenter,
                  child: child,
                ),
              );
            },
            child: showCopiedMessage
                ? const _CopiedMessage()
                : const SizedBox.shrink(key: ValueKey('hidden-copy-message')),
          ),

          if (showCopiedMessage) const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _DuaaActionButton(
                  icon: Icons.copy_rounded,
                  label: AppLocalizations.of(context)!.homeCopyDua,
                  onTap: onCopy,
                  isPrimary: true,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _DuaaActionButton(
                  icon: Icons.share_rounded,
                  label: AppLocalizations.of(context)!.homeShareDua,
                  onTap: onShare,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DuaaHeader extends StatelessWidget {
  const _DuaaHeader();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: colorScheme.tertiaryContainer.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(15),
          ),
          padding: const EdgeInsets.all(6),
          child: SvgPicture.asset(
            'assets/svgs/dua-sitting.svg',
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(colorScheme.primary, BlendMode.srcIn),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.homeDailyDua,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(context)!.homeDailyDuaHint,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CopiedMessage extends StatelessWidget {
  const _CopiedMessage() : super(key: const ValueKey('visible-copy-message'));

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 17,
            color: colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 7),
          Text(
            AppLocalizations.of(context)!.homeCopied,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _DuaaActionButton extends StatelessWidget {
  const _DuaaActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final foregroundColor = isPrimary
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;

    final backgroundColor = isPrimary
        ? colorScheme.primaryContainer
        : colorScheme.surfaceContainerLow;

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        splashColor: colorScheme.primary.withValues(alpha: 0.08),
        highlightColor: colorScheme.primary.withValues(alpha: 0.04),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isPrimary
                  ? colorScheme.primary.withValues(alpha: 0.16)
                  : colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: foregroundColor),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DuaaLoading extends StatelessWidget {
  const _DuaaLoading();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              _LoadingBox(width: 46, height: 46, borderRadius: 15),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LoadingBox(width: 90, height: 13),
                    SizedBox(height: 7),
                    _LoadingBox(width: 145, height: 9),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                _LoadingBox(width: 200, height: 12),
                SizedBox(height: 10),
                _LoadingBox(width: 230, height: 12),
                SizedBox(height: 10),
                _LoadingBox(width: 170, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox({
    required this.width,
    required this.height,
    this.borderRadius,
  });

  final double width;
  final double height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(borderRadius ?? 20),
      ),
    );
  }
}

class _DuaaError extends StatelessWidget {
  const _DuaaError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      child: Column(
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: 32,
            color: colorScheme.onSurfaceVariant,
          ),

          const SizedBox(height: 10),

          Text(
            AppLocalizations.of(context)!.homeDuaError,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),

          const SizedBox(height: 12),

          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(AppLocalizations.of(context)!.homeRetry),
          ),
        ],
      ),
    );
  }
}
