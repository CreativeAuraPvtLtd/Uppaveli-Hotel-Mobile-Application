// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pricing_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$pricingServiceHash() => r'9d9b9fd89a0ce6525be5f65046ef4fe136772833';

/// Pricing service provider
///
/// Copied from [pricingService].
@ProviderFor(pricingService)
final pricingServiceProvider = AutoDisposeProvider<PricingService>.internal(
  pricingService,
  name: r'pricingServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$pricingServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PricingServiceRef = AutoDisposeProviderRef<PricingService>;
String _$calculatePricingHash() => r'40912f070247d86c8219d7964e2a3e2eddd85efc';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Calculate pricing provider - async provider for pricing calculation
///
/// Copied from [calculatePricing].
@ProviderFor(calculatePricing)
const calculatePricingProvider = CalculatePricingFamily();

/// Calculate pricing provider - async provider for pricing calculation
///
/// Copied from [calculatePricing].
class CalculatePricingFamily extends Family<AsyncValue<PricingBreakdown>> {
  /// Calculate pricing provider - async provider for pricing calculation
  ///
  /// Copied from [calculatePricing].
  const CalculatePricingFamily();

  /// Calculate pricing provider - async provider for pricing calculation
  ///
  /// Copied from [calculatePricing].
  CalculatePricingProvider call({
    required double baseRatePerNight,
    required int nights,
    String? promoCode,
  }) {
    return CalculatePricingProvider(
      baseRatePerNight: baseRatePerNight,
      nights: nights,
      promoCode: promoCode,
    );
  }

  @override
  CalculatePricingProvider getProviderOverride(
    covariant CalculatePricingProvider provider,
  ) {
    return call(
      baseRatePerNight: provider.baseRatePerNight,
      nights: provider.nights,
      promoCode: provider.promoCode,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'calculatePricingProvider';
}

/// Calculate pricing provider - async provider for pricing calculation
///
/// Copied from [calculatePricing].
class CalculatePricingProvider
    extends AutoDisposeFutureProvider<PricingBreakdown> {
  /// Calculate pricing provider - async provider for pricing calculation
  ///
  /// Copied from [calculatePricing].
  CalculatePricingProvider({
    required double baseRatePerNight,
    required int nights,
    String? promoCode,
  }) : this._internal(
          (ref) => calculatePricing(
            ref as CalculatePricingRef,
            baseRatePerNight: baseRatePerNight,
            nights: nights,
            promoCode: promoCode,
          ),
          from: calculatePricingProvider,
          name: r'calculatePricingProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$calculatePricingHash,
          dependencies: CalculatePricingFamily._dependencies,
          allTransitiveDependencies:
              CalculatePricingFamily._allTransitiveDependencies,
          baseRatePerNight: baseRatePerNight,
          nights: nights,
          promoCode: promoCode,
        );

  CalculatePricingProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.baseRatePerNight,
    required this.nights,
    required this.promoCode,
  }) : super.internal();

  final double baseRatePerNight;
  final int nights;
  final String? promoCode;

  @override
  Override overrideWith(
    FutureOr<PricingBreakdown> Function(CalculatePricingRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CalculatePricingProvider._internal(
        (ref) => create(ref as CalculatePricingRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        baseRatePerNight: baseRatePerNight,
        nights: nights,
        promoCode: promoCode,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<PricingBreakdown> createElement() {
    return _CalculatePricingProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CalculatePricingProvider &&
        other.baseRatePerNight == baseRatePerNight &&
        other.nights == nights &&
        other.promoCode == promoCode;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, baseRatePerNight.hashCode);
    hash = _SystemHash.combine(hash, nights.hashCode);
    hash = _SystemHash.combine(hash, promoCode.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CalculatePricingRef on AutoDisposeFutureProviderRef<PricingBreakdown> {
  /// The parameter `baseRatePerNight` of this provider.
  double get baseRatePerNight;

  /// The parameter `nights` of this provider.
  int get nights;

  /// The parameter `promoCode` of this provider.
  String? get promoCode;
}

class _CalculatePricingProviderElement
    extends AutoDisposeFutureProviderElement<PricingBreakdown>
    with CalculatePricingRef {
  _CalculatePricingProviderElement(super.provider);

  @override
  double get baseRatePerNight =>
      (origin as CalculatePricingProvider).baseRatePerNight;
  @override
  int get nights => (origin as CalculatePricingProvider).nights;
  @override
  String? get promoCode => (origin as CalculatePricingProvider).promoCode;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
