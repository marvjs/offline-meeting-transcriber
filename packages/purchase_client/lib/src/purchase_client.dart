import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// --- Pure Dart DTOs and Exceptions ---

/// A pure Dart representation of a purchasable package.
/// This prevents the RevenueCat `Package` object from leaking into the repository.
class PurchasePackageDTO {
  const PurchasePackageDTO({
    required this.productId,
    required this.price,
    required this.packageType,
    required this.metadata,
  });

  final String productId;
  final double price;
  final String packageType; 
  final Map<String, dynamic> metadata;
}


/// A pure Dart representation of an active entitlement.
class EntitlementDTO {
  const EntitlementDTO({
    required this.entitlementId,
    required this.productId,
  });

  final String entitlementId;
  final String productId;
}
class PurchaseCanceledException implements Exception {
  const PurchaseCanceledException();
}

class PurchaseClientException implements Exception {
  const PurchaseClientException(this.message);
  final String message;

  @override
  String toString() => message;
}


/// {@template purchase_client}
/// A client that wraps the RevenueCat SDK (purchases_flutter) to handle
/// native in-app purchases, subscriptions, and receipt validation.
/// {@endtemplate}
class PurchaseClient {
  /// {@macro purchase_client}
  const PurchaseClient({
    this.androidApiKey,
    this.iosApiKey,
  });

  /// The RevenueCat Public App-Specific API Key for Android.
  final String? androidApiKey;

  /// The RevenueCat Public App-Specific API Key for iOS.
  final String? iosApiKey;

  /// Initializes the RevenueCat SDK.
  Future<void> initialize() async {
    if (kIsWeb) {
      debugPrint('PurchaseClient: RevenueCat initialization skipped on Web.');
      return;
    }

    await Purchases.setLogLevel(LogLevel.debug);

    PurchasesConfiguration? configuration;

    if (Platform.isAndroid) {
      if (androidApiKey == null || androidApiKey!.isEmpty) {
        throw ArgumentError('Android API key must be provided when running on Android.');
      }
      configuration = PurchasesConfiguration(androidApiKey!);
    } else if (Platform.isIOS) {
      if (iosApiKey == null || iosApiKey!.isEmpty) {
        throw ArgumentError('iOS API key must be provided when running on iOS.');
      }
      configuration = PurchasesConfiguration(iosApiKey!);
    }

    if (configuration != null) {
      await Purchases.configure(configuration);
    }
  }

  /// Associates the current device/purchases with your app's User ID.
  Future<void> logIn(String appUserId) async {
    if (kIsWeb) return;
    await Purchases.logIn(appUserId);
  }

  /// Logs the user out of RevenueCat (resets to an anonymous ID).
  Future<void> logOut() async {
    if (kIsWeb) return;
    await Purchases.logOut();
  }

  /// Fetches the currently active offering packages and maps them to pure DTOs.
  Future<List<PurchasePackageDTO>> getAvailablePackages() async {
    if (kIsWeb) return [];
    
    try {
      final offerings = await Purchases.getOfferings();
      final currentOffering = offerings.current;
      
      if (currentOffering == null) return [];

      final metadata = currentOffering.metadata;

      return currentOffering.availablePackages.map((pkg) {
        return PurchasePackageDTO(
          productId: pkg.storeProduct.identifier,
          price: pkg.storeProduct.price,
          packageType: pkg.packageType.name, // e.g., 'annual', 'monthly', 'lifetime'
          metadata: metadata,
        );
      }).toList();
    } catch (error) {
      throw PurchaseClientException('Failed to fetch packages: $error');
    }
  }

  /// Prompts the native App Store / Google Play bottom sheet to purchase a package.
  /// Accepts a string ID, hiding RevenueCat internals from the caller.
  Future<void> purchasePackage(String productId) async {
    if (kIsWeb) {
      throw UnsupportedError('Purchases are not supported on the web.');
    }
    
    try {
      // 1. Look up the native package using the ID
      final offerings = await Purchases.getOfferings();
      final packages = offerings.current?.availablePackages ?? [];
      
      final packageToBuy = packages.firstWhere(
        (pkg) => pkg.storeProduct.identifier == productId,
        orElse: () => throw const PurchaseClientException('Product not found in current offerings.'),
      );

      // 2. Execute the purchase
      final purchaseParams = PurchaseParams.package(packageToBuy);
      await Purchases.purchase(purchaseParams);
      
    } on PlatformException catch (e) {
      // 3. Catch native exceptions and translate them into pure Dart exceptions
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        throw const PurchaseCanceledException();
      }
      throw PurchaseClientException(e.message ?? e.toString());
    } catch (e) {
      throw PurchaseClientException(e.toString());
    }
  }

  /// Restores previous purchases attached to the user's App Store/Google Play account.
  /// Returns void instead of CustomerInfo, as the repository only cares about success/failure.
  Future<void> restorePurchases() async {
    if (kIsWeb) {
      throw UnsupportedError('Restore purchases is not supported on the web.');
    }
    
    try {
      await Purchases.restorePurchases();
    } on PlatformException catch (e) {
      throw PurchaseClientException(e.message ?? e.toString());
    } catch (e) {
      throw PurchaseClientException(e.toString());
    }
  }


/// Gets the user's active entitlements mapped to pure DTOs.
  Future<List<EntitlementDTO>> getActiveEntitlements() async {
    if (kIsWeb) return [];
    
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      
      return customerInfo.entitlements.active.values.map((entitlement) {
        return EntitlementDTO(
          entitlementId: entitlement.identifier,
          productId: entitlement.productIdentifier,
        );
      }).toList();
      
    } catch (e) {
      throw PurchaseClientException('Failed to get active entitlements: $e');
    }
  }
}