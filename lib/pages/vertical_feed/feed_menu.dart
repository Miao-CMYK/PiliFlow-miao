import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';

/// 竖屏 Feed 播放设置面板中可排序的功能项。
enum VerticalFeedMenuItem {
  danmakuSettings('danmakuSettings', '弹幕设置'),
  offlineCache('offlineCache', '离线缓存'),
  note('note', '查看笔记'),
  sleepTimer('sleepTimer', '定时关闭'),
  quality('quality', '选择画质'),
  subtitleSettings('subtitleSettings', '字幕设置'),
  loadSubtitle('loadSubtitle', '加载字幕'),
  dislike('dislike', '点踩');

  const VerticalFeedMenuItem(this.key, this.label);

  final String key;
  final String label;

  static VerticalFeedMenuItem? fromKey(Object? value) {
    if (value is! String) return null;
    for (final item in values) {
      if (item.key == value) return item;
    }
    return null;
  }
}

/// 默认顺序（弹幕设置、离线缓存、查看笔记、定时关闭、选择画质、字幕设置、加载字幕、点踩）。
const List<VerticalFeedMenuItem> defaultVerticalFeedMenuOrder = [
  VerticalFeedMenuItem.danmakuSettings,
  VerticalFeedMenuItem.offlineCache,
  VerticalFeedMenuItem.note,
  VerticalFeedMenuItem.sleepTimer,
  VerticalFeedMenuItem.quality,
  VerticalFeedMenuItem.subtitleSettings,
  VerticalFeedMenuItem.loadSubtitle,
  VerticalFeedMenuItem.dislike,
];

/// 去重并补全缺失项，保证旧数据/缺失项都能回退到完整默认顺序。
List<VerticalFeedMenuItem> normalizeVerticalFeedMenuOrder(
  Iterable<VerticalFeedMenuItem> order,
) {
  final result = <VerticalFeedMenuItem>[];
  for (final item in order) {
    if (!result.contains(item)) result.add(item);
  }
  for (final item in defaultVerticalFeedMenuOrder) {
    if (!result.contains(item)) result.add(item);
  }
  return result;
}

List<VerticalFeedMenuItem> loadVerticalFeedMenuOrder() {
  try {
    final raw = GStorage.setting.get(SettingBoxKey.verticalFeedMenuOrder);
    if (raw is List) {
      return normalizeVerticalFeedMenuOrder(
        raw.map(VerticalFeedMenuItem.fromKey).whereType<VerticalFeedMenuItem>(),
      );
    }
  } catch (_) {}
  return List<VerticalFeedMenuItem>.of(defaultVerticalFeedMenuOrder);
}

void saveVerticalFeedMenuOrder(List<VerticalFeedMenuItem> order) {
  final normalized = normalizeVerticalFeedMenuOrder(order);
  GStorage.setting.put(
    SettingBoxKey.verticalFeedMenuOrder,
    normalized.map((e) => e.key).toList(),
  );
}

void resetVerticalFeedMenuOrder() {
  try {
    GStorage.setting.delete(SettingBoxKey.verticalFeedMenuOrder);
  } catch (_) {}
}
