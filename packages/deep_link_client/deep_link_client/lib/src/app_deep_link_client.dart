import 'package:app_links/app_links.dart';
import 'package:deep_link_client/deep_link_client.dart';

/// {@template app_deep_link_client}
/// Implementation of [DeepLinkClient] using the `app_links` package.
/// Works on all native platforms and captures the current URL on Flutter Web.
/// {@endtemplate}
class AppDeepLinkClient implements DeepLinkClient {
  /// {@macro app_links_deep_link_client}
  AppDeepLinkClient({AppLinks? appLinks}) : _appLinks = appLinks ?? AppLinks();

  final AppLinks _appLinks;

  @override
  Future<Uri?> getInitialLink() async {
    try {
      return await _appLinks.getInitialLink();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(FetchInitialLinkFailure(error), stackTrace);
    }
  }

  @override
  Stream<Uri> get deepLinkStream {
    try {
      return _appLinks.uriLinkStream.handleError((error, stackTrace) {
        Error.throwWithStackTrace(DeepLinkStreamFailure(error), stackTrace);
      });
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(DeepLinkStreamFailure(error), stackTrace);
    }
  }
}