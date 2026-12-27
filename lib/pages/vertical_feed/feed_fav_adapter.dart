import 'package:PiliPlus/pages/common/common_intro_controller.dart'
    show FavMixin;
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/triple_mixin.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:get/get.dart';

/// 竖屏 Feed 收藏夹选择适配器。
///
/// 复用项目现有的 [FavMixin] 与 `FavPanel`：
/// - `queryVideoInFolder` / `favFolderData` / `favIds` 由 FavMixin 提供；
/// - 面板“完成”调用 [actionFavVideo]，成功后将结果通过 [onFavChanged] 回传竖屏控制器；
/// - 不调用任何普通详情页控制器，也不改全局收藏夹设置。
class FeedFavAdapter extends GetxController
    with GetSingleTickerProviderStateMixin, TripleMixin, FavMixin {
  FeedFavAdapter({
    required this.onFavChanged,
    this.onRequestingChanged,
  });

  final void Function(bool faved, int countDelta) onFavChanged;
  final void Function(bool requesting)? onRequestingChanged;

  int _aid = 0;
  bool _requesting = false;

  void prepare({required int aid, required bool faved}) {
    _aid = aid;
    _requesting = false;
    hasFav.value = faved;
  }

  @override
  late final bool isLogin = Accounts.main.isLogin;

  @override
  int get copyright => 0;

  @override
  (Object, int) get getFavRidType => (_aid, 2);

  @override
  void updateFavCount(int count) {
    onFavChanged(count > 0, count);
  }

  @override
  void onPayCoin(int coin, bool coinWithLike) {}

  @override
  void actionTriple() {}

  @override
  void actionLikeVideo() {}

  @override
  Future<void> actionFavVideo({bool isQuick = false}) async {
    if (isQuick || _requesting) return;
    _requesting = true;
    onRequestingChanged?.call(true);
    try {
      await super.actionFavVideo();
    } finally {
      _requesting = false;
      onRequestingChanged?.call(false);
    }
  }
}
