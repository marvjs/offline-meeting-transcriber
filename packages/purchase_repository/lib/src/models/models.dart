import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

/// Represents a non-consumable product in the app.
/// Can be either:
/// - Auto-renewing subscription
/// - Lifetime (one-time purchase)
@JsonSerializable(explicitToJson: true)
class Subscription extends Equatable {
  const Subscription({
    required this.id,
    required this.plan,
    required this.type,
    required this.price,
    required this.benefits,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionFromJson(json);

  /// Product id from App Store / Google Play
  final String id;

  /// Plan name (basic, premium, lifetime, etc.)
  final SubscriptionPlan plan;

  /// Product type (subscription or lifetime)
  final ProductType type;

  /// Pricing information
  final ProductPrice price;

  /// Features included
  final List<String> benefits;

  Map<String, dynamic> toJson() => _$SubscriptionToJson(this);

  @override
  List<Object> get props => [id, plan, type, price, benefits];
}

/// Type of non-consumable product
enum ProductType {
  /// Auto-renewing subscription
  subscription,

  /// One-time lifetime purchase
  lifetime,
}

/// Available plans
enum SubscriptionPlan {
  none,
  basic,
  plus,
  premium,
  lifetime,
}

/// Pricing model
@JsonSerializable()
class ProductPrice extends Equatable {
  const ProductPrice({
    this.monthly,
    this.annual,
    this.oneTime,
  });

  factory ProductPrice.fromJson(Map<String, dynamic> json) =>
      _$ProductPriceFromJson(json);

  /// Monthly price (subscriptions only)
  final int? monthly;

  /// Annual price (subscriptions only)
  final int? annual;

  /// One-time price (lifetime only)
  final int? oneTime;

  Map<String, dynamic> toJson() => _$ProductPriceToJson(this);

  @override
  List<Object?> get props => [monthly, annual, oneTime];
}


/// Extension to dynamically parse SubscriptionPlans from RevenueCat identifiers.
extension SubscriptionPlanX on SubscriptionPlan {
  /// Matches a string (like a Product ID or Entitlement ID) to the enum.
  static SubscriptionPlan parse(String identifier) {
    final lowerId = identifier.toLowerCase();
    
    // Dynamically iterate over all enum values (except 'none').
    // If lowerId is 'premium_monthly_123', it matches SubscriptionPlan.premium.name ('premium')
    return SubscriptionPlan.values.firstWhere(
      (plan) => plan != SubscriptionPlan.none && lowerId.contains(plan.name.toLowerCase()),
      orElse: () => SubscriptionPlan.none,
    );
  }
}