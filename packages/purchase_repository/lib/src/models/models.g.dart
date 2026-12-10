// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Subscription _$SubscriptionFromJson(Map<String, dynamic> json) => Subscription(
  id: json['id'] as String,
  plan: $enumDecode(_$SubscriptionPlanEnumMap, json['plan']),
  type: $enumDecode(_$ProductTypeEnumMap, json['type']),
  price: ProductPrice.fromJson(json['price'] as Map<String, dynamic>),
  benefits: (json['benefits'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$SubscriptionToJson(Subscription instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plan': _$SubscriptionPlanEnumMap[instance.plan]!,
      'type': _$ProductTypeEnumMap[instance.type]!,
      'price': instance.price.toJson(),
      'benefits': instance.benefits,
    };

const _$SubscriptionPlanEnumMap = {
  SubscriptionPlan.none: 'none',
  SubscriptionPlan.basic: 'basic',
  SubscriptionPlan.plus: 'plus',
  SubscriptionPlan.premium: 'premium',
  SubscriptionPlan.lifetime: 'lifetime',
};

const _$ProductTypeEnumMap = {
  ProductType.subscription: 'subscription',
  ProductType.lifetime: 'lifetime',
};

ProductPrice _$ProductPriceFromJson(Map<String, dynamic> json) => ProductPrice(
  monthly: (json['monthly'] as num?)?.toInt(),
  annual: (json['annual'] as num?)?.toInt(),
  oneTime: (json['oneTime'] as num?)?.toInt(),
);

Map<String, dynamic> _$ProductPriceToJson(ProductPrice instance) =>
    <String, dynamic>{
      'monthly': instance.monthly,
      'annual': instance.annual,
      'oneTime': instance.oneTime,
    };
