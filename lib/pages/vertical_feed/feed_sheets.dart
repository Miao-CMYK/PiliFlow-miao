import 'package:PiliPlus/common/widgets/modal_bottom_sheet_layout.dart';
import 'package:PiliPlus/models/common/video/base_quality.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/models_new/video/video_detail/page.dart';
import 'package:PiliPlus/pages/vertical_feed/controller.dart';
import 'package:PiliPlus/services/download/download_service.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 竖屏 Feed 局部弹幕设置面板：只改 [VerticalFeedController] 上的字段，
/// 并通过 [VerticalFeedController.applyLocalDanmakuOption] 作用于当前竖屏弹幕控制器。
Future<void> showFeedDanmakuSettings(
  BuildContext context,
  VerticalFeedController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          void apply(VoidCallback change) {
            change();
            controller.applyLocalDanmakuOption();
            setState(() {});
          }

          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.72,
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  const _SheetTitle(title: '弹幕设置（仅竖屏 Feed）'),
                  _SheetSlider(
                    label: '不透明度',
                    value: controller.danmakuOpacity.value,
                    min: 0.1,
                    max: 1.0,
                    onChanged: (v) {
                      controller.danmakuOpacity.value = v;
                      setState(() {});
                    },
                  ),
                  _SheetSlider(
                    label: '字号',
                    value: controller.danmakuFontScale,
                    min: 0.5,
                    max: 2.0,
                    onChanged: (v) => apply(
                      () => controller.danmakuFontScale = v,
                    ),
                  ),
                  _SheetSlider(
                    label: '显示区域',
                    value: controller.danmakuShowArea,
                    min: 0.25,
                    max: 1.0,
                    onChanged: (v) => apply(
                      () => controller.danmakuShowArea = v,
                    ),
                  ),
                  _SheetSlider(
                    label: '滚动时长（秒）',
                    value: controller.danmakuDuration,
                    min: 3,
                    max: 15,
                    display: (v) => v.toStringAsFixed(1),
                    onChanged: (v) => apply(
                      () => controller.danmakuDuration = v,
                    ),
                  ),
                  _SheetSlider(
                    label: '静止时长（秒）',
                    value: controller.danmakuStaticDuration,
                    min: 1,
                    max: 10,
                    display: (v) => v.toStringAsFixed(1),
                    onChanged: (v) => apply(
                      () => controller.danmakuStaticDuration = v,
                    ),
                  ),
                  _SheetSlider(
                    label: '行高',
                    value: controller.danmakuLineHeight,
                    min: 0.5,
                    max: 2.0,
                    onChanged: (v) => apply(
                      () => controller.danmakuLineHeight = v,
                    ),
                  ),
                  _SheetSlider(
                    label: '描边',
                    value: controller.danmakuStrokeWidth,
                    min: 0,
                    max: 5,
                    onChanged: (v) => apply(
                      () => controller.danmakuStrokeWidth = v,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('屏蔽类型', style: TextStyle(fontSize: 13)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final e in const [
                        (2, '滚动'),
                        (5, '顶部'),
                        (4, '底部'),
                        (7, '高级'),
                      ])
                        FilterChip(
                          label: Text(e.$2),
                          selected: controller.danmakuBlockTypes.contains(e.$1),
                          onSelected: (selected) => apply(() {
                            if (selected) {
                              controller.danmakuBlockTypes.add(e.$1);
                            } else {
                              controller.danmakuBlockTypes.remove(e.$1);
                            }
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// 竖屏 Feed 局部字幕样式面板：只改 [VerticalFeedController] 上的局部字段，
/// 不调用 putSubtitleSettings，不影响全局字幕设置和普通播放器。
Future<void> showFeedSubtitleSettings(
  BuildContext context,
  VerticalFeedController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          void apply(VoidCallback change) {
            change();
            controller.updateSubtitleStyle();
            setState(() {});
          }

          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.72,
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  const _SheetTitle(title: '字幕设置（仅竖屏 Feed）'),
                  _SheetSlider(
                    label: '字号',
                    value: controller.subtitleFontScale,
                    min: 0.5,
                    max: 2.0,
                    onChanged: (v) => apply(
                      () => controller.subtitleFontScale = v,
                    ),
                  ),
                  _SheetSlider(
                    label: '描边宽度',
                    value: controller.subtitleStrokeWidth,
                    min: 0,
                    max: 5,
                    onChanged: (v) => apply(
                      () => controller.subtitleStrokeWidth = v,
                    ),
                  ),
                  _SheetSlider(
                    label: '背景不透明度',
                    value: controller.subtitleBgOpacity,
                    min: 0,
                    max: 1,
                    onChanged: (v) => apply(
                      () => controller.subtitleBgOpacity = v,
                    ),
                  ),
                  _SheetSlider(
                    label: '底部边距',
                    value: controller.subtitlePaddingB.toDouble(),
                    min: 0,
                    max: 200,
                    display: (v) => v.round().toString(),
                    onChanged: (v) => apply(
                      () => controller.subtitlePaddingB = v.round(),
                    ),
                  ),
                  _SheetSlider(
                    label: '左右边距',
                    value: controller.subtitlePaddingH.toDouble(),
                    min: 0,
                    max: 100,
                    display: (v) => v.round().toString(),
                    onChanged: (v) => apply(
                      () => controller.subtitlePaddingH = v.round(),
                    ),
                  ),
                  _SheetSlider(
                    label: '字重',
                    value: controller.subtitleFontWeight.toDouble(),
                    min: 0,
                    max: 8,
                    divisions: 8,
                    display: (v) => 'w${(v.round() + 1) * 100}',
                    onChanged: (v) =>
                        apply(() => controller.subtitleFontWeight = v.round()),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// 为当前竖屏视频选择画质；只记录当前 bvid 的 qn，不改全局默认画质。
Future<void> showFeedQualitySheet(
  BuildContext context,
  VerticalFeedController controller,
) async {
  final meta = controller.currentMeta;
  if (meta == null) {
    SmartDialog.showToast('无法获取视频信息');
    return;
  }
  final currentQn = meta.qn ?? Pref.defaultVideoQa;
  final formats = meta.supportFormats;
  final options = <(int, String)>[
    if (formats != null && formats.isNotEmpty)
      for (final e in formats)
        if (e.quality != null)
          (
            e.quality!,
            e.newDesc ??
                e.displayDesc ??
                VideoQuality.fromCode(e.quality!).desc,
          )
    else
      for (final e in VideoQuality.values) (e.code, e.desc),
  ];
  final qn = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      final theme = Theme.of(context);
      return SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.72,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
            children: [
              const _SheetTitle(title: '选择画质（仅当前视频）'),
              for (final e in options)
                ListTile(
                  dense: true,
                  title: Text(e.$2),
                  trailing: e.$1 == currentQn
                      ? Icon(
                          Icons.done,
                          size: 20,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(e.$1),
                ),
            ],
          ),
        ),
      );
    },
  );
  if (qn != null && qn != currentQn) {
    await controller.switchQuality(qn);
  }
}

/// 复用 DownloadService / DownloadManager，按当前视频 bvid/cid/aid
/// 拉取视频详情并打开竖屏 Feed 自己的轻量缓存选择面板。
Future<void> showFeedDownloadSheet(
  BuildContext context,
  VerticalFeedController controller,
) async {
  final item = controller.currentItem;
  final bvid = item?.bvid;
  final cid = item?.cid;
  if (bvid == null || bvid.isEmpty || cid == null) {
    SmartDialog.showToast('无法获取视频信息');
    return;
  }
  SmartDialog.showLoading(msg: '获取视频信息');
  final detail = await controller.fetchVideoDetailForDownload();
  SmartDialog.dismiss();
  if (!context.mounted) return;
  final episodes = detail?.pages;
  if (detail == null || episodes == null || episodes.isEmpty) {
    SmartDialog.showToast('获取视频信息失败');
    return;
  }
  var index = episodes.indexWhere((e) => e.cid == cid);
  if (index < 0) index = 0;
  final downloadService = Get.find<DownloadService>();
  await downloadService.waitForInitialization;
  if (!context.mounted) return;
  final cidSet = downloadService.downloadList
      .followedBy(downloadService.waitDownloadQueue)
      .map((e) => e.cid)
      .toSet();
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(),
    builder: (context) {
      final maxChildSize =
          PlatformUtils.isMobile && !MediaQuery.isPortraitOf(context)
          ? 1.0
          : 0.7;
      final child = DraggableScrollableSheet(
        snap: true,
        expand: false,
        minChildSize: 0,
        snapSizes: [maxChildSize],
        maxChildSize: maxChildSize,
        initialChildSize: maxChildSize,
        builder: (context, scrollController) => _FeedDownloadSheet(
          detail: detail,
          episodes: episodes,
          index: index,
          cidSet: cidSet,
          scrollController: scrollController,
        ),
      );
      return ModalBottomSheetLayout.width(child: child);
    },
  );
}

/// 竖屏 Feed 轻量缓存面板：直接复用 [DownloadService.downloadVideo]/DownloadManager，
/// 不依赖普通详情页的 VideoDetailController。
class _FeedDownloadSheet extends StatefulWidget {
  const _FeedDownloadSheet({
    required this.detail,
    required this.episodes,
    required this.index,
    required this.cidSet,
    this.scrollController,
  });

  final VideoDetailData detail;
  final List<Part> episodes;
  final int index;
  final Set<int> cidSet;
  final ScrollController? scrollController;

  @override
  State<_FeedDownloadSheet> createState() => _FeedDownloadSheetState();
}

class _FeedDownloadSheetState extends State<_FeedDownloadSheet> {
  final _downloadService = Get.find<DownloadService>();
  VideoQuality _quality = VideoQuality.fromCode(Pref.defaultVideoQa);
  AudioQuality _audioQuality = AudioQuality.fromCode(Pref.defaultAudioQa);

  void _download(int i) {
    final part = widget.episodes[i];
    final cid = part.cid;
    if (cid == null || widget.cidSet.contains(cid)) return;
    _downloadService.downloadVideo(
      page: part,
      videoDetail: widget.detail,
      videoQuality: _quality,
      audioQuality: _audioQuality,
      seasonInfo: widget.detail.seasonInfo(i),
    );
    setState(() => widget.cidSet.add(cid));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                const Text(
                  '离线缓存',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                PopupMenuButton<VideoQuality>(
                  initialValue: _quality,
                  tooltip: '画质',
                  onSelected: (v) => setState(() => _quality = v),
                  itemBuilder: (context) => [
                    for (final e in VideoQuality.values)
                      PopupMenuItem(value: e, child: Text(e.desc)),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Text('画质: ${_quality.desc}'),
                  ),
                ),
                PopupMenuButton<AudioQuality>(
                  initialValue: _audioQuality,
                  tooltip: '音质',
                  onSelected: (v) => setState(() => _audioQuality = v),
                  itemBuilder: (context) => [
                    for (final e in AudioQuality.values)
                      PopupMenuItem(value: e, child: Text(e.desc)),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Text('音质: ${_audioQuality.desc}'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: widget.scrollController,
              itemCount: widget.episodes.length,
              itemBuilder: (context, i) {
                final part = widget.episodes[i];
                final cid = part.cid;
                final done = cid != null && widget.cidSet.contains(cid);
                return ListTile(
                  dense: true,
                  selected: i == widget.index,
                  title: Text(part.part ?? widget.detail.title ?? ''),
                  subtitle: Text('${part.duration ?? 0} 秒'),
                  trailing: done
                      ? Icon(
                          Icons.check_circle,
                          color: theme.colorScheme.primary,
                        )
                      : const Icon(Icons.download),
                  onTap: done ? null : () => _download(i),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Center(
        child: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _SheetSlider extends StatelessWidget {
  const _SheetSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.display,
    this.divisions,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String Function(double value)? display;
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
            Text(
              display?.call(value) ?? value.toStringAsFixed(2),
              style: TextStyle(fontSize: 12, color: theme.colorScheme.primary),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
