// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contacts_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(contactsRepository)
final contactsRepositoryProvider = ContactsRepositoryProvider._();

final class ContactsRepositoryProvider
    extends
        $FunctionalProvider<
          ContactsRepository,
          ContactsRepository,
          ContactsRepository
        >
    with $Provider<ContactsRepository> {
  ContactsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contactsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactsRepositoryHash();

  @$internal
  @override
  $ProviderElement<ContactsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ContactsRepository create(Ref ref) {
    return contactsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContactsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContactsRepository>(value),
    );
  }
}

String _$contactsRepositoryHash() =>
    r'8e011545fc045da38eb84622a54769167226f8c8';

/// The private ledger with the contacts. It never notifies anyone.

@ProviderFor(contactMovementsRepository)
final contactMovementsRepositoryProvider =
    ContactMovementsRepositoryProvider._();

/// The private ledger with the contacts. It never notifies anyone.

final class ContactMovementsRepositoryProvider
    extends
        $FunctionalProvider<
          ContactMovementsRepository,
          ContactMovementsRepository,
          ContactMovementsRepository
        >
    with $Provider<ContactMovementsRepository> {
  /// The private ledger with the contacts. It never notifies anyone.
  ContactMovementsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contactMovementsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactMovementsRepositoryHash();

  @$internal
  @override
  $ProviderElement<ContactMovementsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ContactMovementsRepository create(Ref ref) {
    return contactMovementsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContactMovementsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContactMovementsRepository>(value),
    );
  }
}

String _$contactMovementsRepositoryHash() =>
    r'd55ca8541f5176a551662f4f1d9e75ed88df4c73';

/// Every contact of the signed-in user, the deleted ones included (their
/// old movements still show their name), by name. Empty when signed out.

@ProviderFor(contactsCatalog)
final contactsCatalogProvider = ContactsCatalogProvider._();

/// Every contact of the signed-in user, the deleted ones included (their
/// old movements still show their name), by name. Empty when signed out.

final class ContactsCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExternalContact>>,
          List<ExternalContact>,
          Stream<List<ExternalContact>>
        >
    with
        $FutureModifier<List<ExternalContact>>,
        $StreamProvider<List<ExternalContact>> {
  /// Every contact of the signed-in user, the deleted ones included (their
  /// old movements still show their name), by name. Empty when signed out.
  ContactsCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contactsCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactsCatalogHash();

  @$internal
  @override
  $StreamProviderElement<List<ExternalContact>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ExternalContact>> create(Ref ref) {
    return contactsCatalog(ref);
  }
}

String _$contactsCatalogHash() => r'6e74077dd7644640adc64b202f7e4dd90265555f';

/// The contacts of the signed-in user that are not deleted, by name.

@ProviderFor(myContacts)
final myContactsProvider = MyContactsProvider._();

/// The contacts of the signed-in user that are not deleted, by name.

final class MyContactsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExternalContact>>,
          List<ExternalContact>,
          FutureOr<List<ExternalContact>>
        >
    with
        $FutureModifier<List<ExternalContact>>,
        $FutureProvider<List<ExternalContact>> {
  /// The contacts of the signed-in user that are not deleted, by name.
  MyContactsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myContactsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myContactsHash();

  @$internal
  @override
  $FutureProviderElement<List<ExternalContact>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ExternalContact>> create(Ref ref) {
    return myContacts(ref);
  }
}

String _$myContactsHash() => r'd785cd9c4927d4c8dae4b56959701c95b4831ba0';

/// The contact [contactId] (deleted or not), or `null` when it does not
/// exist.

@ProviderFor(contactById)
final contactByIdProvider = ContactByIdFamily._();

/// The contact [contactId] (deleted or not), or `null` when it does not
/// exist.

final class ContactByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<ExternalContact?>,
          ExternalContact?,
          FutureOr<ExternalContact?>
        >
    with $FutureModifier<ExternalContact?>, $FutureProvider<ExternalContact?> {
  /// The contact [contactId] (deleted or not), or `null` when it does not
  /// exist.
  ContactByIdProvider._({
    required ContactByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'contactByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$contactByIdHash();

  @override
  String toString() {
    return r'contactByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ExternalContact?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ExternalContact?> create(Ref ref) {
    final argument = this.argument as String;
    return contactById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ContactByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$contactByIdHash() => r'e380429c69a210a6172a3797e7c36821cde9e51f';

/// The contact [contactId] (deleted or not), or `null` when it does not
/// exist.

final class ContactByIdFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ExternalContact?>, String> {
  ContactByIdFamily._()
    : super(
        retry: null,
        name: r'contactByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The contact [contactId] (deleted or not), or `null` when it does not
  /// exist.

  ContactByIdProvider call(String contactId) =>
      ContactByIdProvider._(argument: contactId, from: this);

  @override
  String toString() => r'contactByIdProvider';
}

/// How a party of a ledger or an outing looks: the profile of a user, or a
/// contact drawn like one (see [ContactParty.profileOf]). `null` while it
/// loads or when it does not exist.

@ProviderFor(partyProfile)
final partyProfileProvider = PartyProfileFamily._();

/// How a party of a ledger or an outing looks: the profile of a user, or a
/// contact drawn like one (see [ContactParty.profileOf]). `null` while it
/// loads or when it does not exist.

final class PartyProfileProvider
    extends
        $FunctionalProvider<
          AsyncValue<UserProfile?>,
          UserProfile?,
          Stream<UserProfile?>
        >
    with $FutureModifier<UserProfile?>, $StreamProvider<UserProfile?> {
  /// How a party of a ledger or an outing looks: the profile of a user, or a
  /// contact drawn like one (see [ContactParty.profileOf]). `null` while it
  /// loads or when it does not exist.
  PartyProfileProvider._({
    required PartyProfileFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'partyProfileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$partyProfileHash();

  @override
  String toString() {
    return r'partyProfileProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<UserProfile?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<UserProfile?> create(Ref ref) {
    final argument = this.argument as String;
    return partyProfile(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PartyProfileProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$partyProfileHash() => r'419c0e9b6e8f29846b0096a1d3b46b6e7dea3b5f';

/// How a party of a ledger or an outing looks: the profile of a user, or a
/// contact drawn like one (see [ContactParty.profileOf]). `null` while it
/// loads or when it does not exist.

final class PartyProfileFamily extends $Family
    with $FunctionalFamilyOverride<Stream<UserProfile?>, String> {
  PartyProfileFamily._()
    : super(
        retry: null,
        name: r'partyProfileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// How a party of a ledger or an outing looks: the profile of a user, or a
  /// contact drawn like one (see [ContactParty.profileOf]). `null` while it
  /// loads or when it does not exist.

  PartyProfileProvider call(String id) =>
      PartyProfileProvider._(argument: id, from: this);

  @override
  String toString() => r'partyProfileProvider';
}

/// Live **active** movements of the signed-in user with their contacts.
///
/// Not retried on error: Firestore already reconnects by itself, and the
/// screens offer "Reintentar".

@ProviderFor(contactMovements)
final contactMovementsProvider = ContactMovementsProvider._();

/// Live **active** movements of the signed-in user with their contacts.
///
/// Not retried on error: Firestore already reconnects by itself, and the
/// screens offer "Reintentar".

final class ContactMovementsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LedgerMovement>>,
          List<LedgerMovement>,
          Stream<List<LedgerMovement>>
        >
    with
        $FutureModifier<List<LedgerMovement>>,
        $StreamProvider<List<LedgerMovement>> {
  /// Live **active** movements of the signed-in user with their contacts.
  ///
  /// Not retried on error: Firestore already reconnects by itself, and the
  /// screens offer "Reintentar".
  ContactMovementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'contactMovementsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactMovementsHash();

  @$internal
  @override
  $StreamProviderElement<List<LedgerMovement>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LedgerMovement>> create(Ref ref) {
    return contactMovements(ref);
  }
}

String _$contactMovementsHash() => r'84a53624c7672c61c2cc5c2b26b5b88fbca63218';

/// The contacts ledger as one more "group" of the balances code: its
/// members are the contacts that are not deleted.

@ProviderFor(contactsLedgerInput)
final contactsLedgerInputProvider = ContactsLedgerInputProvider._();

/// The contacts ledger as one more "group" of the balances code: its
/// members are the contacts that are not deleted.

final class ContactsLedgerInputProvider
    extends
        $FunctionalProvider<
          AsyncValue<GroupLedgerInput>,
          GroupLedgerInput,
          FutureOr<GroupLedgerInput>
        >
    with $FutureModifier<GroupLedgerInput>, $FutureProvider<GroupLedgerInput> {
  /// The contacts ledger as one more "group" of the balances code: its
  /// members are the contacts that are not deleted.
  ContactsLedgerInputProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'contactsLedgerInputProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactsLedgerInputHash();

  @$internal
  @override
  $FutureProviderElement<GroupLedgerInput> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GroupLedgerInput> create(Ref ref) {
    return contactsLedgerInput(ref);
  }
}

String _$contactsLedgerInputHash() =>
    r'67ffb41b0ca9af627759383110d90b01c426e693';

/// "Saldos › Externos": what the user's contacts owe them and what they owe
/// their contacts.

@ProviderFor(contactsOverview)
final contactsOverviewProvider = ContactsOverviewProvider._();

/// "Saldos › Externos": what the user's contacts owe them and what they owe
/// their contacts.

final class ContactsOverviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<BalancesOverview>,
          BalancesOverview,
          FutureOr<BalancesOverview>
        >
    with $FutureModifier<BalancesOverview>, $FutureProvider<BalancesOverview> {
  /// "Saldos › Externos": what the user's contacts owe them and what they owe
  /// their contacts.
  ContactsOverviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'contactsOverviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactsOverviewHash();

  @$internal
  @override
  $FutureProviderElement<BalancesOverview> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BalancesOverview> create(Ref ref) {
    return contactsOverview(ref);
  }
}

String _$contactsOverviewHash() => r'7d6d2b7a8f40e4f870f950b779bd1ed54ca6449c';
