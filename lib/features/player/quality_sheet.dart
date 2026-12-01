import 'package:flutter/material.dart';

import '../../shared/app_modal.dart';

import '../../app/theme.dart';
import 'player_controller.dart';
import 'quality.dart';

void showQuality(BuildContext context, PlayerController player) {
  if (player.current == null) return;
  showAppSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => ListenableBuilder(
      key: const ValueKey('quality-sheet'),
      listenable: player,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHeader(
                  title: '音质',
                  subtitle: qualitySizeNote,
                  closeLabel: '关闭',
                ),
                if (player.changingQuality || player.resolving)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '正在尝试${AudioQuality.labelOf(player.qualityTarget)}…',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  )
                else if ((player.qualityNotice ?? player.error)
                    case final message?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: Text(
                      message,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: player.qualityFailed || player.error != null
                            ? Theme.of(context).colorScheme.error
                            : lxGreen,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              children: [
                if (player.knownQualityOptions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Text(
                      '暂无已标注音质',
                      style: TextStyle(color: lxMuted, fontSize: 13),
                    ),
                  ),
                for (final quality in _visibleQualities(player))
                  _qualityTile(player, quality),
                if (player.unverifiedQualityOptions.isNotEmpty)
                  ExpansionTile(
                    key: const ValueKey('unverified-quality-options'),
                    title: const Text(
                      '尝试其他音质',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      '可用性待确认',
                      style: TextStyle(fontSize: 11, color: lxMuted),
                    ),
                    children: [
                      for (final quality in player.unverifiedQualityOptions)
                        _qualityTile(player, quality),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Iterable<AudioQuality> _visibleQualities(PlayerController player) {
  final song = player.current;
  final options = player.knownQualityOptions;
  if (song == null || !QualityPolicy.hasSharedHiResMetadata(song)) {
    return options;
  }
  final alias = player.qualityTarget ?? player.reportedQuality;
  final hidden = alias == 'flac24bit' ? 'hires' : 'flac24bit';
  return options.where((quality) => quality.id != hidden);
}

Widget _qualityTile(PlayerController player, AudioQuality quality) {
  final detail = QualityPolicy.optionDetail(quality, player.current);
  return ListTile(
    dense: true,
    selected: player.reportedQuality == quality.id,
    title: Text(
      quality.label,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: player.reportedQuality == quality.id ? lxGreen : lxInk,
      ),
    ),
    subtitle: detail != null
        ? Text(detail, style: const TextStyle(fontSize: 11, color: lxMuted))
        : null,
    trailing: player.reportedQuality == quality.id
        ? const Icon(Icons.check_rounded, color: lxGreen, size: 20)
        : player.preferredQuality == quality.id
        ? const Text('首选', style: TextStyle(color: lxMuted, fontSize: 11))
        : null,
    enabled: !player.resolving && !player.changingQuality,
    onTap: () => player.changeQuality(quality.id),
  );
}
