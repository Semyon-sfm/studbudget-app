// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_limit_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$budgetLimitNotifierHash() =>
    r'd586688559c966884c0e89a46a9d715c951a638f';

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

abstract class _$BudgetLimitNotifier
    extends BuildlessAutoDisposeAsyncNotifier<List<BudgetLimit>> {
  late final int budgetId;

  FutureOr<List<BudgetLimit>> build(int budgetId);
}

/// See also [BudgetLimitNotifier].
@ProviderFor(BudgetLimitNotifier)
const budgetLimitNotifierProvider = BudgetLimitNotifierFamily();

/// See also [BudgetLimitNotifier].
class BudgetLimitNotifierFamily extends Family<AsyncValue<List<BudgetLimit>>> {
  /// See also [BudgetLimitNotifier].
  const BudgetLimitNotifierFamily();

  /// See also [BudgetLimitNotifier].
  BudgetLimitNotifierProvider call(int budgetId) {
    return BudgetLimitNotifierProvider(budgetId);
  }

  @override
  BudgetLimitNotifierProvider getProviderOverride(
    covariant BudgetLimitNotifierProvider provider,
  ) {
    return call(provider.budgetId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'budgetLimitNotifierProvider';
}

/// See also [BudgetLimitNotifier].
class BudgetLimitNotifierProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          BudgetLimitNotifier,
          List<BudgetLimit>
        > {
  /// See also [BudgetLimitNotifier].
  BudgetLimitNotifierProvider(int budgetId)
    : this._internal(
        () => BudgetLimitNotifier()..budgetId = budgetId,
        from: budgetLimitNotifierProvider,
        name: r'budgetLimitNotifierProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$budgetLimitNotifierHash,
        dependencies: BudgetLimitNotifierFamily._dependencies,
        allTransitiveDependencies:
            BudgetLimitNotifierFamily._allTransitiveDependencies,
        budgetId: budgetId,
      );

  BudgetLimitNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.budgetId,
  }) : super.internal();

  final int budgetId;

  @override
  FutureOr<List<BudgetLimit>> runNotifierBuild(
    covariant BudgetLimitNotifier notifier,
  ) {
    return notifier.build(budgetId);
  }

  @override
  Override overrideWith(BudgetLimitNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: BudgetLimitNotifierProvider._internal(
        () => create()..budgetId = budgetId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        budgetId: budgetId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<
    BudgetLimitNotifier,
    List<BudgetLimit>
  >
  createElement() {
    return _BudgetLimitNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BudgetLimitNotifierProvider && other.budgetId == budgetId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, budgetId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BudgetLimitNotifierRef
    on AutoDisposeAsyncNotifierProviderRef<List<BudgetLimit>> {
  /// The parameter `budgetId` of this provider.
  int get budgetId;
}

class _BudgetLimitNotifierProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          BudgetLimitNotifier,
          List<BudgetLimit>
        >
    with BudgetLimitNotifierRef {
  _BudgetLimitNotifierProviderElement(super.provider);

  @override
  int get budgetId => (origin as BudgetLimitNotifierProvider).budgetId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
