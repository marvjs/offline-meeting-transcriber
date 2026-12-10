import 'package:purchase_client/purchase_client.dart';

/// A Fake implementation of [PurchaseClient] for local development, 
/// testing, and Web support. It holds state in memory and simulates 
/// network delays without touching RevenueCat or native modules.
class FakePurchaseClient implements PurchaseClient {
  
  // Keep track of what the user currently "owns" in memory
  final List<EntitlementDTO> _activeEntitlements = [];
  
  @override
  final String? androidApiKey = 'fake_android_key';
  
  @override
  final String? iosApiKey = 'fake_ios_key';

  @override
  Future<void> initialize() async {
    // Simulate SDK initialization delay
    await Future.delayed(const Duration(milliseconds: 500));
    print('FakePurchaseClient: Initialized successfully.');
  }

  @override
  Future<void> logIn(String appUserId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    print('FakePurchaseClient: Logged in user $appUserId');
  }

  @override
  Future<void> logOut() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _activeEntitlements.clear();
    print('FakePurchaseClient: Logged out and cleared entitlements.');
  }

  @override
  Future<List<PurchasePackageDTO>> getAvailablePackages() async {
    // Simulate a network request
    await Future.delayed(const Duration(seconds: 1));
    
    // Return hardcoded mock packages
    return [
      const PurchasePackageDTO(
        productId: 'basic', // Match the strings your SubscriptionPlanX expects
        price: 4.99,
        packageType: 'subscription',
        metadata: {
          'basic_benefits': ['Ad-free experience', 'Premium Support']
        },
      ),
      const PurchasePackageDTO(
        productId: 'plus',
        price: 39.99,
        packageType: 'subscription',
        metadata: {
          'plus_benefits': ['Ad-free experience', 'Premium Support', 'Save 20%']
        },
      ),
      const PurchasePackageDTO(
        productId: 'lifetime',
        price: 99.99,
        packageType: 'lifetime',
        metadata: {
          'lifetime_benefits': ['Pay once, keep forever']
        },
      ),
    ];
  }

  @override
  Future<void> purchasePackage(String productId) async {
    // Simulate the native bottom sheet popping up and processing
    await Future.delayed(const Duration(seconds: 2));

    // PRO TIP: You can use special IDs to test your error handling UI!
    if (productId == 'cancel_test') {
      throw const PurchaseCanceledException();
    }
    if (productId == 'error_test') {
      throw const PurchaseClientException('Mock network error occurred');
    }

    // "Success" - Add it to our in-memory state
    _activeEntitlements.add(
      EntitlementDTO(
        entitlementId: productId, // Mock entitlement ID
        productId: productId,
      ),
    );
    
    print('FakePurchaseClient: Successfully purchased $productId');
  }

  @override
  Future<void> restorePurchases() async {
    await Future.delayed(const Duration(seconds: 2));
    
    // Simulate restoring a previous purchase
    _activeEntitlements.clear();
    _activeEntitlements.add(
      const EntitlementDTO(
        entitlementId: 'premium_entitlement',
        productId: 'annual',
      ),
    );
    
    print('FakePurchaseClient: Restored purchases successfully');
  }

  @override
  Future<List<EntitlementDTO>> getActiveEntitlements() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _activeEntitlements;
  }
}