import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:purchase_client/purchase_client.dart';
import 'package:purchase_repository/purchase_repository.dart';

// (Assuming these are defined in your domain layer)
// import 'package:your_app/domain/models/subscription.dart'; 

/// {@template purchase_failure}
/// A base failure class for the purchase repository failures.
/// {@endtemplate}
abstract class PurchaseFailure with EquatableMixin implements Exception {
  const PurchaseFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class DeliverPurchaseFailure extends PurchaseFailure {
  const DeliverPurchaseFailure(super.error);
}

class CompletePurchaseFailure extends PurchaseFailure {
  const CompletePurchaseFailure(super.error);
}

class InternalPurchaseFailure extends PurchaseFailure {
  const InternalPurchaseFailure(super.error);
}

class FetchSubscriptionsFailure extends PurchaseFailure {
  const FetchSubscriptionsFailure(super.error);
}

class QueryProductDetailsFailure extends PurchaseFailure {
  const QueryProductDetailsFailure(super.error);
}

class PurchaseBuyNonConsumableFailure extends PurchaseFailure {
  const PurchaseBuyNonConsumableFailure(super.error);
}

class RestorePurchasesFailure extends PurchaseFailure {
  const RestorePurchasesFailure(super.error);
}

/// {@template purchase_repository}
/// The `PurchaseRepository` orchestrates domain-level purchasing logic,
/// relying on [PurchaseClient] to execute the actual platform operations.
/// {@endtemplate}
class PurchaseRepository {
  /// {@macro purchase_repository}
  PurchaseRepository({required PurchaseClient purchaseClient})
    : _purchaseClient = purchaseClient;

  final PurchaseClient _purchaseClient;

  final _purchaseUpdateStreamController =
      StreamController<PurchaseUpdate>.broadcast();

  /// A stream of purchase updates.
  Stream<PurchaseUpdate> get purchaseUpdate =>
      _purchaseUpdateStreamController.stream.asBroadcastStream();

  List<Subscription>? _cachedSubscriptions;

  /// Closes streams
  void dispose() {
    _purchaseUpdateStreamController.close();
  }

  /// Fetches and caches list of subscriptions using the Client DTOs.
  Future<List<Subscription>> fetchSubscriptions() async {
    try {
      if (_cachedSubscriptions != null) {
        return _cachedSubscriptions!;
      }

      // 1. Fetch generic DTOs from the client, unaware of RevenueCat internals
      final packages = await _purchaseClient.getAvailablePackages();

      if (packages.isEmpty) {
        return [];
      }

      // 2. Map pure DTOs to your strict domain Subscription model
      _cachedSubscriptions = packages
          .map((dto) => _mapDtoToSubscription(dto))
          .toList();

      return _cachedSubscriptions!;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(FetchSubscriptionsFailure(error), stackTrace);
    }
  }

Subscription _mapDtoToSubscription(PurchasePackageDTO dto) {
    final productId = dto.productId.toLowerCase();

    // 1. Dynamically parse the plan (e.g. 'pro') using your extension
    SubscriptionPlan plan = SubscriptionPlanX.parse(productId);

    ProductType type = ProductType.subscription;
    
    // 2. Check for lifetime purely based on the Client DTO or the raw string.
    // This completely decouples it from your SubscriptionPlan enum!
    if (dto.packageType?.toLowerCase() == 'lifetime' || productId.contains('lifetime')) {
      type = ProductType.lifetime;
    }

    final priceInCents = (dto.price * 100).round();
    int? monthlyPrice;
    int? annualPrice;
    int? oneTimePrice;

    if (type == ProductType.lifetime) {
      oneTimePrice = priceInCents;
    } else if (dto.packageType?.toLowerCase() == 'annual' || productId.contains('annual')) {
      annualPrice = priceInCents;
    } else {
      monthlyPrice = priceInCents;
    }

    // Dynamically extract benefits from Metadata JSON
    List<String> benefits = [];
    final benefitKey = '${plan.name}_benefits';

    if (dto.metadata.containsKey(benefitKey) && dto.metadata[benefitKey] is List) {
      benefits = (dto.metadata[benefitKey] as List)
          .map((e) => e.toString())
          .toList();
    }

    return Subscription(
      id: dto.productId,
      plan: plan,
      type: type,
      price: ProductPrice(
        monthly: monthlyPrice,
        annual: annualPrice,
        oneTime: oneTimePrice,
      ),
      benefits: benefits,
    );
  }

  /// Allows the user to purchase a given [subscription].
  Future<void> purchase({required Subscription subscription}) async {
    try {
      // Look how clean this is! No more filtering through current offerings.
      // Just pass the ID to the client.
      await _purchaseClient.purchasePackage(subscription.id);

      _purchaseUpdateStreamController.add(
        PurchasePurchased(subscription: subscription),
      );
      _purchaseUpdateStreamController.add(
        PurchaseDelivered(subscription: subscription),
      );
      _purchaseUpdateStreamController.add(
        PurchaseCompleted(subscription: subscription),
      );
    } on PurchaseCanceledException {
      // Catch our custom client exception instead of PlatformException
      _purchaseUpdateStreamController.add(const PurchaseCanceled());
    } on PurchaseClientException catch (e, stackTrace) {
      _purchaseUpdateStreamController.addError(
        PurchaseFailed(
          failure: PurchaseBuyNonConsumableFailure(e.message),
        ),
        stackTrace,
      );
    } catch (error, stackTrace) {
      _purchaseUpdateStreamController.addError(
        PurchaseFailed(failure: InternalPurchaseFailure(error.toString())),
        stackTrace,
      );
    }
  }

  /// Restores all the previous purchases.
  Future<void> restorePurchases() async {
    try {
      await _purchaseClient.restorePurchases();
    } on PurchaseClientException catch (e, stackTrace) {
      // Catch our custom client exception instead of PlatformException
      _purchaseUpdateStreamController.addError(
        PurchaseFailed(
          failure: RestorePurchasesFailure(e.message),
        ),
        stackTrace,
      );
    } catch (error, stackTrace) {
      _purchaseUpdateStreamController.addError(
        PurchaseFailed(failure: RestorePurchasesFailure(error.toString())),
        stackTrace,
      );
    }
  }
}

/// {@template purchase_update}
/// A base class that represents a purchase update.
/// {@endtemplate}
abstract class PurchaseUpdate extends Equatable {
  const PurchaseUpdate();
}

class PurchaseDelivered extends PurchaseUpdate {
  const PurchaseDelivered({required this.subscription}) : super();
  final Subscription subscription;

  @override
  List<Object> get props => [subscription];
}

class PurchaseCompleted extends PurchaseUpdate {
  const PurchaseCompleted({required this.subscription}) : super();
  final Subscription subscription;

  @override
  List<Object> get props => [subscription];
}

class PurchasePurchased extends PurchaseUpdate {
  const PurchasePurchased({required this.subscription}) : super();
  final Subscription subscription;

  @override
  List<Object> get props => [subscription];
}

class PurchaseCanceled extends PurchaseUpdate {
  const PurchaseCanceled() : super();

  @override
  List<Object> get props => [];
}

class PurchaseFailed extends PurchaseUpdate {
  const PurchaseFailed({required this.failure}) : super();
  final PurchaseFailure failure;

  @override
  List<Object> get props => [];
}