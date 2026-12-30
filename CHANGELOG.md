## 3.4.3

- `formatPercent`:
  - Keeps the exponent of very small and very large values **(output change)**: `formatPercent(1.2e-7)` is `1.2e-7%`
    (it was `1.2e%`), `formatPercent(1.5e22)` is `1.5e+22%` (it was `1.5e%`) and `formatPercent(1e-7)` is `1e-7%` (it
    was `0%`). The decimals before the exponent are cut to `precision`: `formatPercent(1.23456789e-7)` is `1.23e-7%`.
  - New named parameter `preserveExponent` (default `true`). With `false` these values are written in plain decimal
    notation: `1.2e-7` is `0.00%` (`0.00000012%` with `precision: 8`) and `1.5e22` is `15000000000000000000000%`.
  - `precision: 0` with a value over 64 bits shows its integer part (the VM showed `9223372036854775807%`).

## 3.4.2

Fixes the 28 behaviours the 3.4.1 tests pinned as "possibly a bug". Changes of visible output are marked
**(output change)**.

- `Geolocation`:
  - `formatLatitude`/`formatLongitude` (and `formatGeolocation`/`toString`) **(output change)**: latitude uses `N`/`S`
    and longitude `E`/`W` (they were swapped), and a negative value is shown without the minus sign
    (`formatLatitude(-10)` is `10°S`, it was `-10°W`). The output now parses back with `fromCoords`.
  - `parseLatitudeOrLongitudeValue` (and `fromCoords`): a plain number parses fully (`'123'` was `12`), `,` is a
    decimal separator (`'10,5N'` is `10.5`, it threw), `+` is a sign, and an invalid value returns `null`
    (`'=10.5N'` threw a `FormatException`; trailing garbage was ignored): the whole trimmed value must match
    `geolocationFormat`, whose cardinal is now optional (it required a trailing word char). `fromCoords` also
    accepts `, ` and `;` between the values (`'10.5N, 20.3E'`, `'-23,5;-46,6'`).
- `MimeType.parse`:
  - `mp3`, `audio/mp3` and `audio/mpeg` return `audio/mpeg` (= `MimeType.mp3`); they returned the non-standard
    `audio/mp3` **(output change)**. `byExtension('mp3')` too.
  - The `jpeg`/`jpg` and `text`/`txt` aliases keep the charset (`'image/jpeg; charset=utf-8'` dropped it)
    **(output change)**.
  - A MIME type without a type before the `/` (`'/foo'`) is invalid: returns the `defaultMimeType` or `null` (it
    returned `application//foo`).
- `Dimension.subtract(other, [maximumDifferences])` **(output change)**: returns the minimum of the width/height
  differences by default and the maximum with `maximumDifferences = true`, as documented (min and max were swapped).
  The signature is unchanged (`maximumDifferences` is still positional).
- `getPathWithoutFileName('file.txt')`: returns `''` (no directory part) **(output change)**; it returned the file
  name.
- JSON:
  - `isEncodedJSONNumber` (and `isEncodedJSON`/`isEncodedJSONPrimitive`): only valid JSON numbers are accepted
    **(output change)**: `NaN`, `Infinity`, `0x1F`, `+1`, `.5`, `1.` and `01` return `false` (they returned `true`).
  - `parseJSON`: a blank string of any length returns `def` (a blank string of 100+ chars threw a
    `FormatException`).
  - `toEncodableJSONMap`: a `Map<String, dynamic>`/`Map<String, Object>` with homogeneous values returns a typed copy
    (`Map<String, int>`, `Map<String, double>`, `Map<String, num>`, `Map<String, bool>`, `Map<String, String>`);
    it returned a `Map<dynamic, dynamic>` (**type change**: adding a value of another type to the result now throws). Mixed `int`/`double` values (maps and lists) are now detected as `num`
    (that branch was dead).
- `deepCopy`:
  - Typed maps (`Map<String, int>`, `<String, Object>{}`, ...) keep their types and no longer throw a `TypeError`
    (they were rebuilt as `Map<dynamic, dynamic>` and then cast). This also fixes `Parameter*.copy()` with typed
    maps. Limit: Dart can't create a map with another map's type arguments, so the copy reproduces keys of type
    `String`, `int`, `Object` or `dynamic` and values of the common JSON-like types; a map with other types is
    copied with a wider type when that satisfies the requested type, otherwise the original instance is returned
    (shared, not copied) instead of throwing. Nested in a typed list, such a map is kept as is.
  - A typed-data list (`Uint8List`, ...) is copied with its class (it threw a `TypeError` for a `Uint8List` `T`).
  - `deepCopyList` accepts `null` elements (it threw).
- `CachedComputation`:
  - Keys are compared deeply (with a collision-resistant deep hash), so `List`/`Map` inputs hit the cache (with
    the default key generator a `List` input was never found and the cache grew on every call).
  - `null` results are cached (they were recomputed every time).
- `Parameter`/`Parameters2`/`Parameters3`/`Parameters4`: `==` is symmetric and consistent with `hashCode`:
  parameters of different arities are never equal (`Parameter(1) == Parameters2(1, 2)` was `true`, the reverse
  `false`).
- `isListOfListValuesAllEquals` without `eqValueIndex`: compares every value of every sub-list, as documented (it
  always returned `false`, and threw a `StateError` when all the sub-lists were empty).
- `EventStream.listenOneShot`: honours `singletonIdentifier`/`singletonIdentifyByInstance` like `listen` (they were
  ignored) **(behaviour change)**: while a listener with the same identifier is registered, it returns `null` and
  doesn't register a new one. The singleton is released after the one shot.
- `ListenerWrapper.cancel`: also unregisters its singleton subscription (also through an `EventStreamDelegator`),
  so a new listener with the same identifier can be registered (the identifier stayed bound to a cancelled
  subscription).
- `EventStreamDelegator.listen` while buffering: returns a single subscription, bound to the one registered on
  flush (events are delivered once; `pause`/`resume`/`cancel`/handlers act on it, including calls made before the
  flush). It was a lazy proxy that called `listen` again on first use (duplicated events; `cancel` didn't cancel
  the flushed listener). Cancelling it before the flush drops the buffered listener; `clearUnflushed` drops them
  too.
- `AsyncValue.from`: a function declared with another return type (`dynamic`, `Object`, `FutureOr<T>`) or a
  `Future<dynamic>` holding a `T` works (that branch always threw a `TypeError`); a result that isn't a `T`
  completes the `future` with the `TypeError` (see `error`) instead of throwing from the constructor.
- `ResourceContentCache.contains`: a pure check (it inserted the resource when absent, so it was always `true`).
- `ResourceContentCache.get`: content transferred into a cached instance marks it as loaded (`isLoaded`,
  `getContentIfLoaded`).
- `ContextualResource.compareContext`: compares the contexts (it returned `-1` for any non-null context).
- `ContextualResourceResolver.resolve`: returns the exact match or the next greater context, and the greatest option
  for a context greater than all (it threw a `RangeError`, even for an exact match without a `contextComparator`).
  With a `contextComparator`, options are sorted with it and `null` contexts no longer throw.
- `DualWeakMap.purge`: also drops the reverse entry of a live value whose key was collected.
- `RegExpDialect.withParameters`: the copy keeps the compilation errors (`hasErrors`, `errorWords`, and the
  `StateError` from `getWordPattern`); it reported none and failed with a raw `FormatException`.
- `LazyWeakReferenceManager`: any positive `weakenDelay` is kept (a 1 ms delay became the 1 s default); zero or
  negative uses the default.
- `LoadController`: generated ids are sequential (they skipped a number), and `load()` no longer prints the
  controller (debug leftover).
- Tests: every pinning test now asserts the fixed behaviour, with regression tests.

## 3.4.1

- `Math.ceil`, `Math.floor`, `Math.round`: fixed negative non-integer values (they truncated toward zero:
  `ceil(-2.3)` was `-1`, `floor(-2.3)` was `-2`, `round(-2.7)` was `-2`). Ties still round toward positive infinity.
- `parsePercent`: honour the `def` parameter (it was ignored).
- `maxInIterable`: fixed iterables with only negative values (it returned `0`).
- `TreeReferenceMap.getParentValue`: forward `includePurgedEntries` to `getParentKey`.
- `FlatHashMap`:
  - Fixed keys with a negative (or wider than 32-bit) `hashCode`, such as negative `int` keys: they could not be
    found, replaced or removed, and re-putting them added duplicates.
  - `containsValue(null)` returns `false` (it was `true`, even for an empty map).
- `WeakKeyMap`/`DualWeakMap` (and the lazy variants): overwriting a key now replaces the stored entry, so
  `keys`/`values`/`entries`/`containsValue` see the new value and the dual map drops the previous value's reverse
  mapping. The overwritten key moves to the end of the iteration order.
- `decodeQueryString`: split each pair on the first `=` only (`'a=b=c'` decoded to `{'a': 'b'}`).
- `Parameters2`/`Parameters3`/`Parameters4`: `hashCode` now includes all fields (the extra fields cancelled out).
- `MimeType.parse('xhtml')` (and `application/xhtml+xml`): returns `application/xhtml+xml` with its charset
  (it returned `application/xhtml`, so `isXHTML` was `false`).
- `MimeType.fileExtension` for `video/mpeg`: `mpg` (it was `mp3g`).
- `EventStreamDelegator.listenOneShot`: `cancelOnError` defaults to `false` (it threw a `TypeError` when omitted,
  including when flushing a buffered call).
- `ResourceContent.fromURI(null, content)`: creates a content-only instance (it created a `Resource('null')`).
- `ResourceContentCache`: content-only `ResourceContent` instances can be cached (it threw a `TypeError`).
- Tests:
  - New unit tests for math, regexp, uri, loader, data, json, utils, string, collections, events, resources,
    weak maps, lazy weak references, `FlatHashMap` and `ExpandoWithFinalizer`.
  - New integration tests (JSON → paging → collections, events, resources from real temp files).
  - Coverage: 71% -> 99%.

## 3.4.0

- `AsyncValue`:
  - Fixed the `onError` handler of `Future.then` returning `void`: a non-nullable `T` now fails with the
    original error (it was replaced by an `ArgumentError`); a nullable `T` still completes with `null`.
  - Fixed a null-check error when a nullable future completed with `null`.
  - Fixed `dispose` (it always threw, reassigning a `late final` field).
- `MapDelegate.update`: pass `ifAbsent` to the delegated map (it was ignored).
- `MapProperties.parseValue`: parse a list of doubles as `List<double>` (it was parsed as bools).
- `findKeyPathValue`: honour `keyDelimiter` (it always split by `/`).
- `listContainsType`: fixed a `TypeError` with typed lists.
- `deepCopy`: typed lists (e.g. `List<int>`) keep their type (it threw a `TypeError`).
- `parseNumsFromInlineList`, `parseDoublesFromInlineList`, `parseBoolsFromInlineList`,
  `parseDateTimeFromInlineList`: fixed a `TypeError` (invalid casts) when parsing lists and strings.
- `getDateTimeStartOf`/`getDateTimeEndOf` with `Unit.quarters`: return the real quarter start/end
  (January quarter started in the previous December, and the end was the end of the quarter's first month).
- `dateFormat_YYYY_MM_dd_HH`: use `delimiter` between month and day too.
- `ColossusPaging.matches`/`SpringBootPaging.matches`: return `false` for non-`Map` values (they threw),
  so `JSONPaging.from` works with any value.
- `SpringBootPaging.pagingRequestURL`: fixed an `UnsupportedError` (modifying unmodifiable query parameters).
- `InteractionCompleter.interact`: `noTriggering` is now typed `bool?`.
- `WeakKeyMap`: `autoPurge` uses an initializing formal (same public parameter name).
- Fixed new lints (`strict_top_level_inference`, `unnecessary_underscores`, `prefer_initializing_formals`).
- `dart format` with the new (tall) style.
- Tests:
  - `swiss_knife_flat_hash_map.dart` renamed to `swiss_knife_flat_hash_map_test.dart` (it was not being run).
  - New tests for paging, events, date and collections (coverage: 44% -> 71%).
- GitHub Actions: `actions/checkout@v7`, `codecov/codecov-action@v7`.

- sdk: ^3.13.0

- intl: ^0.20.3
- resource_portable: ^3.1.4

- lints: ^6.1.0
- test: ^1.33.0
- dependency_validator: ^5.1.0
- coverage: ^1.16.0

## 3.3.14

- `TreeReferenceMap`:
  - Replaced `_purged` field type from `DualLazyWeakMap` to `Map<K, _PurgedValue<V>>`.
  - Updated purged entries handling to store `(value, time)` records instead of `MapEntry<DateTime, V>`.
  - Improved purged entries timeout checking and scheduling with delayed future.
  
- `LazyWeakReference`:
  - Added `strongIfWeak({bool keepWeakRef = true})` method to promote a weak reference to strong if possible.

- `weak_map.dart`:
  - Modified `_Entry` equality to support comparison with raw keys using identity.
  - Updated `_EntryKey` equality to use identity comparison and consistent hash code checks.
  - Changed `_EntryLazyRef` and `_EntryLazyRefValue` to use `strongIfWeak()` for key and value retrieval.
  - Made `_keyLazyRefManager` and `_valueLazyRefManager` non-nullable in `LazyWeakKeyMap` and `DualLazyWeakMap`.
  - Simplified `_createEntry` methods in `LazyWeakKeyMap` and `DualLazyWeakMap` to always create lazy weak entries with non-null managers.
  - Improved docs for `WeakKeyMap`, `DualWeakMap`.
    - Added doc to `LazyWeakKeyMap`, `DualLazyWeakMap`

## 3.3.13

- `TreeReferenceMap`:
  - Replaced `_purged` field type from `DualWeakMap` to `DualLazyWeakMap`.
  - Use global `LazyWeakReferenceManagerByType` to create `DualLazyWeakMap` instances for purged entries.

- `ExpandoWithFinalizer`:
  - Refactored to extend generic `WithFinalizer` base class.
  - Introduced strongly typed `FinalizerValueWrapper` abstraction and concrete implementations:
    - `SimpleFinalizerWrapper`, `SimpleFinalizerWrapperDebug`
    - `ExpandoValueWrapper`, `ExpandoValueWrapperDebug`
  - Added `AttachOnlyFinalizer` class for write-only finalizer usage.
  - Added `debug` mode to retain weak references to keys for inspection.
  - Improved finalizer attach/detach logic and wrapper management.

- `lazy_weak_reference.dart`:
  - Added `GenericReference` interface for strong/weak reference abstraction.
  - Added `LazyWeakReferenceManagerByType` singleton managing per-type `LazyWeakReferenceManager` instances.
  - Added `toString` and `compareTo` improvements to `LazyWeakReference`.
  - Added `LazyWeakReferenceManagerByType` class for centralized management.
  - Added `toString` override to `LazyWeakReferenceManager`.

- `weak_map.dart`:
  - Refactored internal entry classes to support lazy weak references:
    - Added `_EntryLazyRef`, `_EntryLazyRef1`, `_EntryLazyRef2`, `_EntryLazyRefValue`.
  - `WeakKeyMap`: include _autoPurge in isAutoPurgeRequired and centralize auto-purge check.
  - Added `LazyWeakKeyMap` subclass using lazy weak references for keys.
  - Added `DualLazyWeakMap` subclass using lazy weak references for keys and values.
  - Added factory constructors `WeakKeyMap.configured` and `DualWeakMap.configured` to create lazy weak reference variants.
  - Added `removeWhereKey` extension method on `Map` and `WeakKeyMap`.
  - Updated purge logic to use `removeWhereKey`.
  - Updated `DualWeakMap` to optionally use lazy weak references for keys and values.

- `resource.dart`:
  - Changed `ResourceContentCache` to use private `_onLoadEventStream` instead of public `onLoad` field.
  - Updated `ResourceContent` to lazily initialize `_onLoadEventStream` and use it internally.
  - Changed event notification to use `_onLoadEventStream?.add` instead of `onLoad.add`.

## 3.3.12

- `LazyWeakReference`:
  - Added intrusive doubly-linked list fields `_prev` and `_next` for internal queue management.
  - Simplified `target` and `targetIfStrong` getters using null-coalescing.

- `LazyWeakReferenceManager`:
  - Replaced `SplayTreeSet` with an intrusive doubly-linked aging queue (`_head`, `_tail`) for strong references.
  - Added `_pushBack` and `_remove` methods for O(1) insertion and removal in the aging queue.
  - Updated `_handleNewStrongRef` and `_handleAccessStrongRef` to use the intrusive queue.
  - Updated `_handleNewWeakRef` and `_handleDisposedRef` to remove references from the queue using `_remove`.
  - Refactored `_weakenStrongRefs` to process references from the queue head and schedule next weakening based on precise delay.
  - Improved queue management to avoid allocations and maintain ordering by last strong access time.

### Performance Improvements

* Replaced the internal `SplayTreeSet` used for aging strong references with an **intrusive doubly-linked aging queue**.
* Benchmark (300k operations, steady set ≈20k items):

| Structure               | Avg Time   |
|-------------------------| ---------- |
| Intrusive aging queue   | **~22 ms** |
| Queue                   | ~35 ms     |
| WeakRef queue           | ~60 ms     |
| SplayTreeSet (previous) | ~205 ms    |

* **Impact:**

  * ~9× faster than the previous `SplayTreeSet` implementation
  * ~35% faster than `Queue`
  * Lower GC pressure and allocation overhead
  * Constant-time weaken cycles with stable latency under high churn

## 3.3.11

- GitHub Actions workflow (`.github/workflows/dart.yml`):
  - Updated `actions/checkout` from v2 to v6.
  - Split test jobs into separate `test_vm` and `test_chrome` jobs for VM and Chrome platforms respectively.
  - Updated `codecov/codecov-action` from v1 to v5.
  - Added `dart pub publish --dry-run` step to the main build job.

- `LazyWeakReference`:
  - Implemented `Comparable<LazyWeakReference>` with a strict total order based on `_unixTimeMs` and unique `id`.
  - Added `id` field as a unique sequence identifier assigned by the manager.
  - Exposed `unixTimeMs` getter.
  - Removed direct `_unixTimeMs` updates from `strong()` method; now managed by `LazyWeakReferenceManager`.
  - Updated constructors to accept `id` and defer `_unixTimeMs` assignment to manager.

- `LazyWeakReferenceManager`:
  - Added `_refIdCount` to assign unique `id`s to references.
  - Changed internal strong reference queue from `Queue` to `SplayTreeSet` ordered by `LazyWeakReference.compareTo`.
  - Updated `_handleNewStrongRef` and `_handleAccessStrongRef` to update `_unixTimeMs` and maintain ordering in `_strongRefs`.
  - Updated `_handleNewWeakRef` and `_handleDisposedRef` to remove references from `_strongRefs`.
  - Updated `_weakenStrongRefs` to process references from `_strongRefs` in order, removing the oldest eligible references first.
  - Improved scheduling logic to debounce weakening with precise timing based on reference age.

## 3.3.10

- Added `LazyWeakReference<T>`:
  - Holds a reference that starts strong and automatically degrades to weak after a delay.
  - Provides `target`, `targetIfStrong`, `isStrong`, `isWeak`, `isAlive`, `isLost`, `isDisposed` properties.
  - Supports promotion to strong via `strong()` and weakening via `weak()`.
  - Manages lifecycle with a `LazyWeakReferenceManager`.
  - Implements disposal and elapsed time tracking.

- Added `LazyWeakReferenceManager<T>`:
  - Controls automatic weakening of strong references after a configurable delay.
  - Supports batching with configurable batch size and interval to avoid blocking.
  - Manages queues of strong references and schedules weakening tasks.
  - Provides `strong()` and `weak()` factory methods to create managed references.

- Updated `lib/swiss_knife.dart`:
  - Exported `src/lazy_weak_reference.dart`.

## 3.3.9

- `TreeReferenceMap`:
  - Rollback: avoid `WeakReference` issues with WASM on Android/Chrome:
    - Replaced internal `_map` from `WeakKeyMap<K, V>` to standard `Map<K, V>`.
    - Updated all `_map` method calls from `containsKeyNoPurge` to standard `containsKey`.
    - Adjusted `put`, `get`, `addAll`, `containsKey`, and `containsValue` methods to work with the new `_map` type.
    - Removed usage of weak key map features and related purging logic tied to it.

## 3.3.8

- Added new `DualMap<K, V>` class in `lib/src/dual_map.dart`:
  - Bidirectional map maintaining two internal maps for O(1) lookup in both directions.
  - Supports insertion, removal, clear, and lookup by key or value.
  - Implements `MapBase<K, V>` interface.
  - Methods:
    - `put(K key, V value)`: associates value with key, replacing existing mappings.
    - `get(Object? key)`: returns value for key.
    - `getKeyFromValue(V value)`: returns key for value.
    - `putIfAbsent(K key, V Function() ifAbsent)`: inserts if key absent.
    - `putValueIfAbsent(K key, V value)`: inserts value if key absent, returns bool.
    - `remove(Object? key)`: removes key and reverse mapping.
    - `clear()`: clears all mappings.
  - Properties:
    - `keys`, `values`, `entries` provide iterable views.

- Updated `lib/swiss_knife.dart`:
  - Exported new `src/dual_map.dart`.

## 3.3.7

- `WeakKeyMap`:
  - `putValueIfAbsent`: updated to call `_onPutEntry` and increment `_unpurgedCount` when a new entry is inserted.

## 3.3.6

- `TreeReferenceMap`:
  - `getParentKey`: fixed handling of purged entries by using `_map.containsKeyNoPurge` and nullable `_purged`.
  - `containsKey`: changed to use `_map.containsKeyNoPurge` to avoid purging during lookup.

- New `ExpandoWithFinalizer`.

- `WeakKeyMap` and `DualWeakMap`:
  - Added `containsKeyNoPurge` and `containsValueNoPurge` methods to check presence without purging collected entries.
  - Added `getNoPurge` method to get value without purging.
  - Added `putValueIfAbsent` method to insert a value only if absent.
  - Improved equality and hashCode implementations in `_EntryKey` for consistent behavior.
  - Updated `containsValue` in `DualWeakMap` to properly check presence with purging logic.

- `swiss_knife.dart`:
  - Exported `ExpandoWithFinalizer` from the public API.

## 3.3.5

- `EventStream`:
  - Changed `_controller` field to nullable `_controllerObj` and lazily initialized it.
  - Changed `_stream` field to nullable `_streamObj` and lazily initialized it as a broadcast stream.
  - Updated `add` and `addError` methods to check `isUsed` (based on `_streamObj` presence) before adding events.
  - Updated `close`, `isClosed`, and `isPaused` to handle nullable `_controllerObj`.
  - Added `isUsed` getter to indicate if the stream has been used (initialized).

- New `FlatHashMap`:
  - Flat, index-based hash map with contiguous storage, free-list reuse, and
    adaptive unsigned chain pointers for reduced memory and improved cache locality.

- `pubspec.yaml`:
  - Updated `dependency_validator` version from `^5.0.3` to `^5.0.4`.

## 3.3.4

- Added `WeakKeyMap` and `DualWeakMap` classes in `weak_map.dart`:
  - Implemented weakly-referenced keys map with auto-purge support.
  - Added dual weak map with weakly-referenced keys and values.
  - Added `SwappedDualWeakMap` view for key-value swapped access.
  - Improved internal entry handling with `_EntryRef` classes.
  - Added iterable and iterator implementations for weak maps.

- Updated `TreeReferenceMap` in `collections.dart`:
  - Replaced internal map with `WeakKeyMap` for weak key references.
  - Added `autoPurgeThreshold` field and logic to control auto-purge frequency.
  - Added `onPurgedEntries` callback for purged entries notification.
  - Changed purged entries storage to use `DualWeakMap`.
  - Improved purge logic to batch purged entries and notify via callback.
  - Optimized auto-purge to trigger only after threshold of unpurged operations.
  - Added `keysReversed` getter returning reversed keys list.
  - Improved cache expiration and purged entries revalidation logic.

- Updated `EventStream` in `events.dart`:
  - Changed `_listenSignatures` from non-nullable to nullable `Set`.
  - Added null checks and lazy initialization for `_listenSignatures`.
  - Improved singleton subscription management to handle null safely.

- Updated `swiss_knife.dart`:
  - Exported new `weak_map.dart`.

- Updated `pubspec.yaml`:
  - Bumped `test` dependency to ^1.29.0.
  - Bumped `dependency_validator` to ^5.0.3.

## 3.3.3

- `TreeReferenceMap`:
  - `getSubValues`: added parameter `traverseSubValues`.

## 3.3.2

- `TreeReferenceMap`:
  - Optimize `getSubValuesImpl` and `_walkTreeImpl` to avoid self-recursion and use a stack-based algorithm.

## 3.3.1

- `MimeType`:
  - Fix parsing for `XML`: change result from `text/xml` to `application/xml` (oficial).

- test: ^1.26.2
- dependency_validator: ^5.0.2
- collection: ^1.19.1
- coverage: ^1.15.0

## 3.3.0

- sdk: '>=3.6.0 <4.0.0'

- intl: ^0.20.2
- resource_portable: ^3.1.2

- lints: ^5.1.1
- test: ^1.25.15
- collection: ^1.19.0

## 3.2.3

- Optimize `toFlatListOfStrings`.
- Added `trimListOfStrings`.

- sdk: '>=3.4.0 <4.0.0'

- lints: ^4.0.0
- test: ^1.25.14
- dependency_validator: ^4.1.2
- coverage: ^1.11.1

## 3.2.2

- `MimeType`:
- Added `isYAML`, `isFont`, `isPDF`, `isDart`, `isOctetStream`,
- Added `isZip`, `isGZip`, `isBZip2`, `isXZ`, `isCompressed`.
- Added `isTar`, `isTarGZip`, `isTarBZip2`, `isTarXZ`, `isTarCompressed`.

## 3.2.1

- `MimeType`:
  - Added `applicationOctetStream` and `bytes`.

- test: ^1.25.8
- coverage: ^1.9.0

## 3.2.0

- sdk: '>=3.3.0 <4.0.0'

- intl: ^0.19.0
- lints: ^3.0.0
- test: ^1.25.2
- dependency_validator: ^3.2.3
- collection: ^1.18.0
- coverage: ^1.7.2

## 3.1.6

- MimeType: fix charset for `text/html` type.

- sdk: '>=2.18.0 <4.0.0'
- intl: ^0.18.1
- resource_portable: ^3.1.0

## 3.1.5

- `MimeType`:
  - `parse`: optimize and update recognized types.
  - `byExtension`: add more extensions.
- Added `getCharsetEncoding`.

## 3.1.4

- `EventStream`:
  - `listen`: new parameter `overwriteSingletonSubscription`.
  - `cancelSingletonSubscription`: now ensures that the previous
     subscription is removed from internal handler. 
- coverage: ^1.6.3 

## 3.1.3

- Code adjustments for `lints: ^2.0.1`.
- intl: ^0.18.0
- resource_portable: ^3.0.1
- lints: ^2.0.1
- test: ^1.22.1

## 3.1.2

- `DataURLBase64`:
  - Added constructor `DataURLBase64.from`.
  - Improved Null Safety code.
- Fix typo.
- test: ^1.17.12
- dependency_validator: ^3.2.2
- collection: ^1.17.0
- coverage: ^1.6.1

## 3.1.1

- `parseBool`:
 - Improve possible valid values.

## 3.1.0

- Migrate to `lints`:
  - NOTE: some constants were renamed to lowercase camel case.
- Improved GitHub CI.
- Added browser tests.
- lints: ^1.0.1
- coverage: ^1.0.4

## 3.0.8

- Fixed `ResourceContent` load with errors.
- Test coverage.
- Added FOSSA Status.

## 3.0.7

- Added `Math.clamp`.
- Fixed `formatDecimal` for scientific notation.

## 3.0.6

- Added `UniqueCaller` and `parseIntList`.
- Null safety migration adjustments. 

## 3.0.5

- Null safety migration adjustments. 

## 3.0.4

- `collections`: improve Null Safety usage. 

## 3.0.3

- Null safety migration adjustments.

## 3.0.2

- Null safety migration adjustments.

## 3.0.1

- Null safety migration adjustments.

## 3.0.0

- Dart 2.12.0:
  - Sound null safety compatibility.
  - Update CI dart commands.
  - sdk: '>=2.12.0 <3.0.0'
- intl: ^0.17.0
- resource_portable: ^3.0.0
- collection: ^1.15.0
- pedantic: ^1.11.0
- test: ^1.16.5

## 2.5.26

- Optimize: `parseInt`, `parseDouble` and `parseNum`.
- Fix: `listNotMatchesAll` and `listMatchesAny` when leading with lists with `null` elements. 
- Dart 2.12.0+ compliant: `dartfmt` and `dartanalyzer`.

## 2.5.25

- `TreeReferenceMap`: ensure that `root` is not null.
- `EventStream`: Added `listenOneShot`.

## 2.5.24

- `TreeReferenceMap`:
  - fix `getParentKey`.

## 2.5.23

- Added `TreeReferenceMap`: an alternative to Weak References (nonexistent in Dart).

## 2.5.22

- `MimeType.byExtension`: Added parameter `defaultAsApplication`.

## 2.5.21

- `MimeType`: Added `htmlTag` and `isAudio`.
- Added `unquoteString`.

## 2.5.20
 
- Added `ObjectCache`.
- Added `Dimension`.
- Added `ContextualResource` and `ContextualResourceResolver`:
  - Resolves a resource based into a context, like screen dimension.
- Added: `parseFromInlineProperties` and `dateFormat_YYYY_MM`.
- `EventStream`:
  - Added `eventValidator`.
- `Math`: 
  - `minMax`, `maxInList` and `minInList`: added optional `comparator` parameter.

## 2.5.19

- `MimeType`: Added `isCharsetUTF16`, `isText`, `isXML`, `isXHTML`, `isFormURLEncoded`, `isStringType`.
- `dateFormat_YY*`: added optional parameter `delimiter`.
- `InteractionCompleter`: Added field `triggerDelayLimit`.
- `Math`:
  - Added collection methods: `subtract`, `multiply` and `divide`.

## 2.5.18

- Improve API Documentation.

## 2.5.17

- Added `resolveURL`, similar to `resolveUri`.
- Added `replaceStringMarks`.
- `buildStringPattern` using `replaceStringMarks` and now returns empty string for null parameters.
- Added `EventStreamDelegator`, to point to instances of `EventStream` not instantiated yet.  
- Added `ListenerWrapper`, to handle `StreamSubscription` related to a listener and useful to create one shot listeners.

## 2.5.16

- New `AsyncValue`: to handle values that comes from `Future`.
- Added `isEncodedJSON`, `isEncodedJSONList` and `isEncodedJSONMap`: to check if a `String` is an encoded JSON.
- ADded `isDigit`, `isAlphaNumeric`, `isDigitString`, `isAlphaNumericString`.
- Added `listMatchesAny`, `isListValuesIdentical`, `listContainsAll`, `ensureNotEmptyString`, `deepCatchesValues`.
- `MimeType.fileExtension`: support for `svg`, `xhtml`, `mpeg`, `mp3`, `ico`.
- Changed method signature: `getUriRootURL`, `getUriBaseHostAndPort`, `resolveUri`.

## 2.5.15

- Added: `isEmptyString`, `isNotEmptyString`, `isListEntriesAllOfType`.
- Added `deepCopyMap`.
- `deepCopy`: added parameter `copier`.
- `NNField`: Added `resolver`.
- `MimeType`: added SVG support.
- `InteractionCompleter`:
  - `interact`: Added parameters `interactionParameters` and `ignoreConsecutiveEqualsParameters`.
  - Added `dispose`.
- `encodeJSON`: Added parameter `toEncodable`.
- Added: `toEncodableJSON`.
- `parseInt`, `parseDouble` and `parseNum` now returns default value (`def`) in case of parsing error.
- isDouble now can parse `.00` pattern.
- Fix: `dataSizeFormat`.

## 2.5.14

- `MimeType`: Added new types.
- Added constructor `MimeType.byExtension`.
- `MimeType`: Fixed parsing of `gif`.
- `EventStream`: Added `cancelAllSingletonSubscriptions`, `cancelSingletonSubscription`, `getSingletonSubscription`.
- Added `listenStreamWithInteractionCompleter`.
- pedantic: ^1.9.2

## 2.5.13

- `removeUriQueryString`: avoid blank fragment in the URL.

## 2.5.12

- Added `isPositiveNumber`, `isNegativeNumber`.
- Added `MimeType.APPLICATION_ZIP`.
- Added `maxInIterable`, `minInIterable`.
- Added `deepReplaceValues`, `deepReplaceListValues`, `deepReplaceMapValues`.
- Added `parseComparable`, `removeEmptyEntries`, `sortMapEntries`, `sortMapEntriesByValue`, `sortMapEntriesByKey`.

## 2.5.11

- Added `NNField`.
- Added `clipNumber`.
- `parseBool`: if value is a num: true = v > 0
- More tests.

## 2.5.10

- Fix typo.

## 2.5.9

- `MimeType`: Added `charset`.
- Added: `parseJSON`, `isBlankString`, `isBlankStringInRange`, `isEqualsSet`, `isEqualsIterable`.
- Added: `asTreeOfKeyString`, `parseMapEntry`, `groupIterableBy`, `sumIterable`, `averageIterable`.
- Added: `parseJSON`, `encodeJSON`.
- Removed `splitRegExp`. `split` now accepts `Pattern` (`String` and `RegExp`).
- Optimized `isBlankCodeUnit`.

## 2.5.8

- Added string helpers: `isBlankChar`, `isBlankCodeUnit`, `hasBlankChar`, `hasBlankCharInRange`.
- IO: `catFile`, `catFileBytes`, `saveFile`, `saveFileBytes`.
- `InteractionCompleter`: `cancel`
- `MimeType``: equals and hashcode.
- Added: `isEqualsList`, `isEqualsMap`.

## 2.5.7

- Added: `isInUnixEpochRange`
- New event handler: `InteractionCompleter`.

## 2.5.6

- dartfmt
- test_coverage: ^0.4.2

## 2.5.5

- Change `isEmptyValue` to is `isEmptyObject`.
- Added `isNotEmptyObject`.

## 2.5.4

- Fix `MimeType.parse` when parameter `mimeType` is empty and `defaultMimeType` is null.
- Fix `DataURLBase64.asDataURLString`
- dartfmt.

## 2.5.3 

- fix buildStringPattern() extraParameters issue.

## 2.5.2

- Math.mean() returns 0 on empty lists.
- dartfmt.
- Add badges to README.md

## 2.5.1

- Math.sum()
- More API Documentation.

## 2.5.0

- dartfmt.

## 2.4.2

- Added API Documentation.
- dataSizeFormat() now accepts decimalBase and binaryBase parameters.
- Pair.swapAB().
- Scale and ScaleNum.
- getPathWithoutFileName(...).
- MimeType: added alias and file extension for gzip.
- (FIX) LoadController: _idCounter to private.
- (FIX) EventStream.listenAsFuture(): ensure that completer is called only once.

## 2.4.1

- isIPAddress()
- parseDateTime() accepts `int`: parsing with `DateTime.fromMillisecondsSinceEpoch(v)`.
- parseDuration()
- enum Unit: getUnitByIndex(), getUnitByName(), parseUnit(), getUnitAsMilliseconds(), getMillisecondsAsUnit()
- getDateTimeWeekDayByName(), getDateTimeStartOf(), getDateTimeEndOf()

## 2.4.0

- date.dart:
  - parseDateTime(...), parseDateTimeFromInlineList(...)
  - formatTimeMillis() change form to be ISO compliant.
  - DateTimeWeekDay: getDateTimeWeekDay(), getDateTimeWeekDay_from_ISO_8601_index().
  - getDateTimeDayStart(), getDateTimeDayEnd(), getDateTimeYesterday(), getDateTimeLastNDays(), getDateTimeThisWeek().
  - getDateTimeLastWeek(), getDateTimeThisMonth(), getDateTimeLastMonth(), getDateTimePreviousMonth(), getDateTimeWeekStart(), getDateTimeWeekEnd().
  - DateRangeType: getDateTimeRange(rangeType, ...)
- uri.dart:
  - getUriBase(), getUriRoot(), getUriBaseScheme(), getUriBaseHost(), getUriBasePort(),
  - getUriBaseHostAndPort(suppressPort80), getUriBaseURL(), buildUri(), resolveUri(), removeUriFragment().
  - removeUriQueryString(), isUriBaseLocalhost(), isUriBaseIP(), isIPv4Address(), getPathFileName().
- utils.dart: toCamelCase()
- math.dart: 
- events.dart: EventStream.isUsed: non used EventStream won't broadcast events (add() and addError() suppressed for optimization).
- data.dart:
  - MimeType
  - Base64: encodeArrayBuffer(), decodeAsArrayBuffer()
  - DataURLBase64: parsePayloadAsBase64(), parsePayloadAsArrayBuffer(), parsePayloadAsString(), DataURLBase64.mimeType.
- collections.dart:
  - Pair<T>
  - MapProperties: getPropertyAsDateTime(), findPropertyAsDateTime(), getPropertyAsDateTimeList(), findPropertyAsDateTimeList(), getPropertyAsStringMap(), findPropertyAsStringMap().
  - sortMapEntries()
  - toFlatListOfStrings()
  - isListOfNum(), isListOfType<T>(...), isListOfTypes<A,V>(...), listContainsType<T>(...)
  - parseListOf(...), parseListOfList(...)
  - isMapOfStringKeysAndListValues(), isMapOfStringKeysAndNumValues().
  - isEmptyValue(val).
- loader.dart: LoadController

## 2.3.10

- MapDelegate ; MapProperties
- isEmail()
- ResourceContent.isLoadedWithError

## 2.3.9

- deepCopy()
- buildStringPattern(), isHttpURL(), getPathExtension(), isAllEquals()
- findKeyPathValue(), parseFromInlineMap()
- ResourceContent, ResourceContentCache (moved from intl_messages)
- fix default value of parseNum().
- remove swiss_knife_browser.dart: moved to package 'dom_tools'.
- resource_portable: ^2.1.7

## 2.3.8

- Accepts dynamic value as input: parseStringFromInlineList, parseIntsFromInlineList, parseNumsFromInlineList, parseDoublesFromInlineList, parseBoolsFromInlineList
- New: isInt, isIntList, isNum, isNumList, isDouble, isDoubleList, isBool, isBoolList

## 2.3.7

- regExpReplaceAll(): allow ${1} marks (previously was only $1).
- fix regExpReplaceAll() when group match is optional.
- regExpDialect()
- isEqualsAsString()
- swiss_knife_vm.dart: catFile(), saveFile()

## 2.3.6

- regExpHasMatch
- regExpReplaceAll

## 2.3.5

- Fix return of parseIntsFromInlineList().
- Added default value for parseXXFromInlineList().

## 2.3.4

- deepHashCode

## 2.3.3

- splitRegExp().
- Tests: split() and splitRegExp() (limits: Java compliant).

## 2.3.2

- isEqualsDeep() ; parseFromInlineList() ;
- parseString() ; parseStringFromInlineList() ;
- parseBool() ; parseNumsFromInlineList() ; parseIntsFromInlineList() ; parseBoolsFromInlineList() ;

## 2.3.1

- Clean code.

## 2.3.0

- More tests.
- Math.min/max/ceil/floor/round/mean/standardDeviation
- parseNum(), parseInt(), parseDouble(), parsePercent(), getEntryIgnoreCase(), putIgnoreCase().
- dataSizeFormat()
- Base64 and DataURLBase64.

## 2.2.1

- Organize code in different dart files.
- Code analysis.
- Upgrade dependencies:
    - intl: ^0.16.1
    - remove "enum_to_string".

## 2.2.0

- Remove locales to package intl_messages.
- Remove rest_client to package mercury_client.

## 2.1.2

- Add LocalesManager.onDefineLocale and LocalesManager.onDefineLocaleGlobal 

## 2.1.1

- Small fixes.

## 2.1.0

- Added Authorization and Credential/Token handling to REST Client.

## 2.0.0

- Update to Dart 2.0.1 and small fixes. Now able to import only utils (swiss_knife_utils.dart)

## 1.0.1

- Fix swiss_knife_browser.dart exports.

## 1.0.0

- Added events example.
- Initial version, created by Stagehand

