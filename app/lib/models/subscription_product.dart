/// Subscription product model for representing available subscription products.
///
/// This model represents a subscription product available for purchase from
/// the app store (Google Play or App Store).
library;

/// Class representing a subscription product available for purchase.
class SubscriptionProduct {
  /// Product ID from app store
  final String id;

  /// Display title
  final String title;

  /// Product description
  final String description;

  /// Formatted price string (e.g., "$9.99/month")
  final String price;

  /// ISO 4217 currency code (e.g., "USD", "EUR")
  final String currencyCode;

  /// Introductory offer price (optional)
  final String? introductoryPrice;

  /// Introductory offer period (optional)
  final String? introductoryPricePeriod;

  /// Creates a new SubscriptionProduct instance.
  SubscriptionProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currencyCode,
    this.introductoryPrice,
    this.introductoryPricePeriod,
  });

  /// Creates a SubscriptionProduct from a ProductDetails object.
  ///
  /// This factory constructor is used to convert from the in_app_purchase
  /// package's ProductDetails to our SubscriptionProduct model.
  factory SubscriptionProduct.fromProductDetails(dynamic productDetails) {
    // Handle both in_app_purchase v2 and v3 API
    final id = productDetails.id;
    final title = productDetails.title;
    final description = productDetails.description;
    final price = productDetails.price;
    final currencyCode = productDetails.currencyCode;
    final introductoryPrice = productDetails.introductoryPrice;
    final introductoryPricePeriod = productDetails.introductoryPricePeriod;

    return SubscriptionProduct(
      id: id,
      title: title,
      description: description,
      price: price,
      currencyCode: currencyCode,
      introductoryPrice: introductoryPrice,
      introductoryPricePeriod: introductoryPricePeriod,
    );
  }

  /// Creates a SubscriptionProduct from a JSON map.
  factory SubscriptionProduct.fromJson(Map<String, dynamic> json) =>
      SubscriptionProduct(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        price: json['price'] as String,
        currencyCode: json['currencyCode'] as String,
        introductoryPrice: json['introductoryPrice'] as String?,
        introductoryPricePeriod: json['introductoryPricePeriod'] as String?,
      );

  /// Converts this SubscriptionProduct to a JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'currencyCode': currencyCode,
    'introductoryPrice': introductoryPrice,
    'introductoryPricePeriod': introductoryPricePeriod,
  };

  /// Returns true if this product has an introductory offer.
  bool get hasIntroductoryOffer => introductoryPrice != null;

  /// Creates a copy of this SubscriptionProduct with optional field updates.
  SubscriptionProduct copyWith({
    String? id,
    String? title,
    String? description,
    String? price,
    String? currencyCode,
    String? introductoryPrice,
    String? introductoryPricePeriod,
  }) => SubscriptionProduct(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    price: price ?? this.price,
    currencyCode: currencyCode ?? this.currencyCode,
    introductoryPrice: introductoryPrice ?? this.introductoryPrice,
    introductoryPricePeriod:
        introductoryPricePeriod ?? this.introductoryPricePeriod,
  );

  @override
  String toString() =>
      'SubscriptionProduct(id: $id, title: $title, price: $price, '
      'currencyCode: $currencyCode, introductoryPrice: $introductoryPrice)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SubscriptionProduct &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.price == price &&
        other.currencyCode == currencyCode &&
        other.introductoryPrice == introductoryPrice &&
        other.introductoryPricePeriod == introductoryPricePeriod;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      description.hashCode ^
      price.hashCode ^
      currencyCode.hashCode ^
      introductoryPrice.hashCode ^
      introductoryPricePeriod.hashCode;
}
