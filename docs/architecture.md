# Architecture

Three layers. Dependencies point toward `domain`.

## Layers

| Layer            | Contains                                                      | May import                                                                                                                                                   |
|------------------|---------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `domain`         | models, repository interfaces, use cases, exceptions          | Dart SDK, pure Dart packages (`equatable`, `collection`, `meta`, `clock`, `file`), a shared package's pure entry point (e.g. `package:gift_box/domain.dart`) |
| `infrastructure` | repository implementations, DTOs                              | `domain`, any package or plugin (not `ui`)                                                                                                                   |
| `ui`             | cubits, blocs, pages, widgets, router, utils, resources, i18n | `domain`, Flutter and UI packages, `file` (types from `domain`), `injector.dart` (only in `main.dart` and `BlocProvider.create`) |

`injector.dart` is the only file that knows all layers.

```
lib/
  domain/
    exceptions/        <area>_exception.dart
    models/            <model>.dart
    repositories/      <concept>_repository.dart
    use_cases/         <verb>_<noun>_use_case.dart
    utils/             pure Dart helpers and extensions
  infrastructure/
    dtos/              <model>_dto.dart; <type>_extension.dart converts a model to a plugin type
    repositories/      <technology>_<concept>_repository.dart
  ui/
    blocs/<name>/      <name>_cubit.dart (+ part <name>_state.dart)
                       <name>_bloc.dart (+ part <name>_event.dart, <name>_state.dart)
    blocs/             <preference>.dart for UI preference types
    i18n/              <locale>.i18n.yaml + generated slang translations
    pages/<name>/      <name>_page.dart, page-specific widgets
    resources/         build-time constants: assets, config, sizes, theme
    router/
    utils/             UI helpers and extensions
    widgets/           reusable widgets
    widgets/<feature>/ a feature's widgets shared by several pages
  injector.dart
  main.dart
```

Files are named after their main class in `snake_case`. A `Custom` prefix that only avoids a clash with a Flutter class
is left out of the file name (`CustomDialog` in `dialog.dart`). `utils/` holds stateless helpers and extensions;
feature logic belongs in its building block.

## Where code goes

| Task                                        | Place                                      |
|---------------------------------------------|--------------------------------------------|
| Database, files, NFC, platform, logging     | Repository                                 |
| Rows or JSON to model                       | DTO                                        |
| Business rule, sorting, validation          | Domain model or `domain/utils`             |
| Cubit action or stream (exceptions below)   | Use case                                   |
| Data shared between cubits                  | Repository `Stream`, observed via use case |
| Loading, success, failure state             | Cubit or bloc                              |
| Text, color, icon, size, formatting         | UI                                         |
| Navigation, dialog, snackbar                | UI (`BlocListener`)                        |
| Flutter caches (`imageCache`)               | UI (`BlocListener`)                        |
| Vibration (`HapticFeedback`)                | UI                                         |

## Building blocks

**Repository:** Interface named after the domain concept (`<Concept>Repository`), implementation prefixed with its
technology (`<Technology><Concept>Repository`). If the technology name already ends with the concept, don't repeat it
(`JustAudioRepository`). Converts DTOs to models, logs failures, and translates every technical exception to an
`AppException`. Streams emit the current value on listen. Repositories depend only on `LoggerRepository`; use cases
combine them.

**DTO:** Suffix `Dto`, `Equatable`. Fields plus `fromJson` and `toDomain`; `toJson` and `fromDomain` only when a write
goes through the DTO. `fromJson` validates with pattern matching and throws `FormatException`.

**Model:** Business data and rules, `Equatable`. Knows no JSON or rows.

**Use case:** Every cubit action and every stream a cubit observes goes through a use case, except UI preferences,
pure UI timing (e.g. a carousel) and calls on a handle a use case created (e.g. `AudioPlayback`). One action per class
with a single `call()`. Depends on repository interfaces and injected pure-Dart services like `Clock` or `Random`. Use
cases, cubits and blocs are plain `class`es so tests can mock them.

**Cubit / bloc:** Cubit by default. Bloc when events need a transformer (`droppable`, `restartable`, debounce), e.g. NFC
streams. Receives use cases via constructor. Exposes only state: public methods are actions that emit states and return
no data. Emits sealed states and catches `AppException` subtypes. A cubit whose state cannot fail, like the app version,
may emit a plain value. Text, navigation and `BuildContext` stay in the UI. Cubits communicate only through repository
streams. UI preferences (theme, language) use `HydratedCubit` directly, without use case or repository; they override
`storagePrefix` with a fixed string, because `--obfuscate` renames types. Their types live in `ui/blocs/` (e.g.
`LanguageOption`), or come from Flutter (e.g. `ThemeMode`).

**UI:** Provide each cubit with `BlocProvider(create: (_) => Injector.instance<XCubit>())` at the lowest widget that
covers all its readers: the page when the page listens to it or several widgets read it, otherwise the widget that uses
it. Widget tests register a mock cubit in `Injector` or wrap the widget in `BlocProvider.value`. Widgets render with
`BlocBuilder` and an exhaustive `switch` over the sealed state. One-off actions use `BlocListener`.

## Errors

- Exceptions extend `AppException` (abstract base, `Equatable`), one file per area.
- Repositories catch the technology's exception and `FormatException`, log, then call
  `Error.throwWithStackTrace(const XException(), stackTrace)`.
- Expected cases get their own exception, e.g. `UserNotFoundException`.
- Bugs (`Error` subclasses) propagate to the handlers in `main.dart` (`PlatformDispatcher.instance.onError`,
  `FlutterError.onError`), which log them.

## Dependency injection

get_it, registered in `injector.dart` and read only there, in `main.dart` and in `BlocProvider.create`. Every other
class receives its dependencies via constructor. Repositories are lazy singletons, or async singletons awaited with
`allReady()` when they need initialization. Use cases, cubits and blocs are factories. Cubits without dependencies (UI
preferences) are created directly in `BlocProvider.create`. Short-lived form and dialog state stays in the widget
(`FormField`, `StatefulWidget`). Runtime parameters (e.g. an id) are passed to a method, not the constructor.

## Example

```dart
// domain/use_cases/watch_user_use_case.dart
class const WatchUserUseCase(final UserRepository _userRepository) {
  Stream<User> call(int id) => _userRepository.watchUser(id);
}

// ui/blocs/user/user_cubit.dart
class UserCubit(final WatchUserUseCase _watchUser) extends Cubit<UserState> {
  this : super(const UserLoadInProgress());

  StreamSubscription<User>? _subscription;

  Future<void> watch(int id) async {
    await _subscription?.cancel();
    _subscription = _watchUser(id).listen(
      (user) => emit(UserLoadOnSuccess(user)),
      onError: (Object error, StackTrace stackTrace) {
        emit(const UserLoadOnFailure());
        if (error is! AppException) Error.throwWithStackTrace(error, stackTrace);
      },
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

// infrastructure/repositories/sqlite_user_repository.dart
final class const SqliteUserRepository(
  final SqliteDatabase _db,
  final LoggerRepository _loggerRepository,
) implements UserRepository {
  @override
  Future<User> loadUser(int id) async {
    try {
      final row = await _db.getOptional('SELECT id, name, birthday FROM users WHERE id = ?', [id]);
      if (row == null) throw const UserNotFoundException();

      return UserDto.fromJson(row).toDomain();
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to load user.', e, stackTrace);
    } on FormatException catch (e, stackTrace) {
      _fail('Failed to load user.', e, stackTrace);
    }
  }

  Never _fail(String message, Exception e, StackTrace stackTrace) {
    _loggerRepository.logError(message, error: e, stackTrace: stackTrace);
    Error.throwWithStackTrace(const UserStorageException(), stackTrace);
  }
}

// infrastructure/dtos/user_dto.dart
factory UserDto.fromJson(Map<String, dynamic> json) => switch (json) {
  {'id': final int id, 'name': final String name, 'birthday': final String birthday} =>
    UserDto(id: id, name: name, birthday: DateTime.parse(birthday)),
  _ => throw const FormatException('Invalid json structure for UserDto.'),
};
```

## Tests

Each layer is tested in isolation: use cases with mocked repositories, cubits with mocked use cases, widgets with mock
cubits.

- Assert the result of calls that return data; `verify` only calls that return nothing. Use `verifyInOrder` when the
  order is the behavior.
- Use `verifyNever` when the test name claims a call is skipped, or when the call is stubbed and would otherwise pass
  unnoticed. Skip `verifyZeroInteractions` and `verifyNoMoreInteractions`; they fail on harmless calls.
- Reset mocks shared across tests in `tearDown`, or create them in `setUp`. Give a stub that several tests repeat a
  `whenX()` helper returning `When<...>`.
- Restore global state in `tearDown` or `tearDownAll` to prevent tests from affecting one another.
- Choose inputs so only the rule under test gives the expected result, and test limits on both sides.

Existing code may differ. New and changed code follows this document.
