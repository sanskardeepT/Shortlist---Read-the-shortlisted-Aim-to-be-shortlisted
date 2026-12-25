import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ad_config.dart';

class AdsService {
  static bool _initialized = false;

  static Future<void> initWithConsent() async {
    if (_initialized) return;
    try {
      final params = ConsentRequestParameters();
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          await MobileAds.instance.initialize();
          _initialized = true;
        },
        (_) async {
          await MobileAds.instance.initialize();
          _initialized = true;
        },
      );
    } catch (_) {}
  }

  static Future<void> showPostSessionInterstitialOncePerDay(
    SharedPreferences prefs,
  ) async {
    final today = DateTime.now().toIso8601String().slice(0, 10);
    if (prefs.getString('last_interstitial_date') == today) return;

    try {
      await InterstitialAd.load(
        adUnitId: AdConfig.interstitialUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) async {
            await prefs.setString('last_interstitial_date', today);
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (a) => a.dispose(),
              onAdFailedToShowFullScreenContent: (a, _) => a.dispose(),
            );
            ad.show();
          },
          onAdFailedToLoad: (_) {},
        ),
      );
    } catch (_) {}
  }
}

extension on String {
  String slice(int start, int end) => substring(start, end.clamp(0, length));
}

class FeedBannerAd extends StatefulWidget {
  const FeedBannerAd({super.key});

  @override
  State<FeedBannerAd> createState() => _FeedBannerAdState();
}

class _FeedBannerAdState extends State<FeedBannerAd> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _banner = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _banner == null) return const SizedBox.shrink();
    return Container(
      alignment: Alignment.center,
      width: _banner!.size.width.toDouble(),
      height: _banner!.size.height.toDouble(),
      child: AdWidget(ad: _banner!),
    );
  }
}
