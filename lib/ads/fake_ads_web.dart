import 'package:google_mobile_ads/google_mobile_ads.dart';

// ==========================================
// 1. FAKE INTERSTITIAL AD CLASS
// ==========================================
class FakeInterstitialAd implements InterstitialAd {
  @override
  final String adUnitId = 'fake-interstitial-id';

  @override
  ResponseInfo? responseInfo;

  @override
  OnPaidEventCallback? onPaidEvent;

  @override
  final AdRequest request = const AdRequest();

  @override
  final InterstitialAdLoadCallback adLoadCallback = InterstitialAdLoadCallback(
    onAdLoaded: (_) {},
    onAdFailedToLoad: (_) {},
  );

  @override
  FullScreenContentCallback<InterstitialAd>? fullScreenContentCallback;

  @override
  AppEventListener? appEventListener;

  @override
  Future<void> dispose() async {
    print('🔧 [WEB] Fake Interstitial Ad Disposed');
  }

  @override
  Future<void> setImmersiveMode(bool immersiveModeEnabled) async {}

  @override
  Future<void> show() async {
    print('🔧 [WEB] Fake Interstitial Ad Shown');
    await Future.delayed(const Duration(seconds: 1)); 
    print('🔧 [WEB] Fake Interstitial Ad Closed');
    
    // Trigger the flow to continue
    fullScreenContentCallback?.onAdDismissedFullScreenContent?.call(this);
  }
}

// ==========================================
// 2. FAKE REWARDED AD CLASS
// ==========================================
class FakeRewardedAd implements RewardedAd {
  @override
  final String adUnitId = 'fake-rewarded-id';

  @override
  ResponseInfo? responseInfo;

  @override
  OnPaidEventCallback? onPaidEvent;

  @override
  final AdRequest? request = const AdRequest();

  @override
  final AdManagerAdRequest? adManagerRequest = null;

  @override
  final RewardedAdLoadCallback rewardedAdLoadCallback = RewardedAdLoadCallback(
    onAdLoaded: (_) {},
    onAdFailedToLoad: (_) {},
  );

  @override
  FullScreenContentCallback<RewardedAd>? fullScreenContentCallback;

  @override
  ServerSideVerificationOptions? serverSideVerificationOptions;

  @override
  OnUserEarnedRewardCallback? onUserEarnedRewardCallback;

  @override
  Future<void> setServerSideOptions(ServerSideVerificationOptions options) async {}

  @override
  Future<void> dispose() async {
    print('🔧 [WEB] Fake Rewarded Ad Disposed');
  }

  @override
  Future<void> setImmersiveMode(bool immersiveModeEnabled) async {}

  @override
  Future<void> show({required OnUserEarnedRewardCallback onUserEarnedReward}) async {
    print('🔧 [WEB] Fake Rewarded Ad Shown');
    await Future.delayed(const Duration(seconds: 2)); 
    
    print('🔧 [WEB] Granting Reward...');
    onUserEarnedReward(this, RewardItem(10, 'coins'));
    onUserEarnedRewardCallback?.call(this, RewardItem(10, 'coins'));
    
    print('🔧 [WEB] Fake Rewarded Ad Closed');
    fullScreenContentCallback?.onAdDismissedFullScreenContent?.call(this);
  }
}

// ==========================================
// 3. FAKE LOADERS (These are the functions)
// ==========================================
Future<void> fakeInterstitialAdLoader({
  required String adUnitId,
  required InterstitialAdLoadCallback adLoadCallback,
  required AdRequest request,
}) async {
  print('🔧 [WEB] Loading Fake Interstitial...');
  await Future.delayed(const Duration(milliseconds: 500)); 
  // Because the class is declared right above, this works perfectly now:
  adLoadCallback.onAdLoaded(FakeInterstitialAd());
}

Future<void> fakeRewardedAdLoader({
  required String adUnitId,
  required RewardedAdLoadCallback rewardedAdLoadCallback,
  required AdRequest request,
}) async {
  print('🔧 [WEB] Loading Fake Rewarded Ad...');
  await Future.delayed(const Duration(milliseconds: 500)); 
  // Same here:
  rewardedAdLoadCallback.onAdLoaded(FakeRewardedAd());
}