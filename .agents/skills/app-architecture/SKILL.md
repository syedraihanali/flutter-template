---
name: app-architecture
description: Use when writing, changing, reviewing or testing any code in this Flutter app - adding a feature, screen, widget, API call, model, route, color, text style, font, image, icon, lottie animation, package or test, adding Google or Apple login, Firebase, push notifications, location, camera or photo picking, account deletion, preparing for App Store or Google Play review, or debugging a stuck loading spinner, a missing route or stream state.
---

# App Architecture

One pipeline for every feature: **Endpoint → `api.dart` → `rx.dart` → global Rx object → `RxStreamBuilder` screen → route**.

`lib/features/example/` is a small working copy of all of it (GET, POST, model, screen, test). Read it first; copy its shape.

This file is the authority for this project. It overrides `README.md`, `ARCHITECTURE_REPORT.md` and general Flutter skills that suggest go_router, mockito, http, Provider, Riverpod, Bloc or GetX.

## Where things go

```
lib/
  main.dart               startup: GetStorage.init → diSetup → Session.load → DioSingleton.create → runApp
  loading_screen.dart     first route: checks the login, picks the first screen
  welcome_screen.dart     start screen of the template, replaced by the first real screen
  common_widgets/         widgets used by 2+ features
  constants/              app_constants (storage keys), text_font_style, validator, custome_theme
  features/<feature>/
    data/rx_<verb>_<subject>/api.dart + rx.dart     one folder per API call
    model/<subject>_model.dart                      sibling of data/, not inside it
    presentation/<screen>.dart                      screens directly here, no pages/ folder
    presentation/widget/<piece>.dart                pieces used only by this feature
  gen/                    generated, never edit by hand
  helpers/                all_routes, navigation_service, session, di, ui_helpers, error_message_handler, ...
  networks/               endpoints, api_acess (Rx objects), rx_base, dio/, exception_handler/ (Failure)
test/                     mirrors lib/; test/helpers/test_helpers.dart is the harness
tool/                     architecture checker, signed build, Figma import
```

- A feature without API calls has only `presentation/`.
- Features do not import each other. Shared code moves to `common_widgets/` or `helpers/`. Navigate through routes.
- Some names are misspelled (`api_acess`, `custome_theme`, `url_lunch`, `kDefaulutPadding`, `CustomTexButton`). Use existing names exactly as they are; spell new names correctly (`fetchOrders`).

## How RxDart is used

One API call = one Rx class = one global object = one `BehaviorSubject` holding the last response.

```
screen calls  getOrdersRxObj.fetchOrders()
  → fetch(() => api.getOrdersData())      in rx.dart; the base class does the rest
      success → dataFetcher.add(data)     → returns true
      failure → toast + failed state      → returns false
RxStreamBuilder listens to dataFetcher and redraws
```

Every method in `rx.dart` is one line around one of these. They catch the errors, so write no try/catch:

| Use | For | Behaviour |
|---|---|---|
| `fetch` | data shown on a screen | only the newest call counts; a failed refresh keeps the shown data |
| `fetchMore` | the next page | appends with `merge`; ignored while one is running or a refresh came in between |
| `send` | login, create, update, delete | every call counts; a failure only shows the message |

| State of `dataFetcher` | Means | `RxStreamBuilder` shows |
|---|---|---|
| nothing yet, or `empty` after `clean()` | loading | `WaitingWidget` |
| error | the first load failed (the toast was already shown) | `NotFoundWidget`, with "Try again" when `onRetry` is set |
| data, `isEmpty` is true | no items | `emptyWidget` |
| data | success | `builder` |

- **The stream carries the data, the returned bool carries the result.** A screen that shows data listens. A button that sends data awaits the bool.
- **Rx objects are global** in `api_acess.dart` and live as long as the app. Never create one in a widget and never `dispose()` one from a screen.
- **The last value replays.** A reopened screen shows the old data while it refetches. When the old data would be wrong (details of another item, another user), call `clean()` first. `Session.logout()` cleans all of them.
- **Override only `handleSuccessWithReturn`**, and only to do more on success, such as saving the login (below).
- **Screens never** import `api.dart`, touch `dataFetcher` or catch API errors. To know if data is loaded use `rx.hasData`, not `dataFetcher.hasError`, which stays true after the first error.
- **Local UI state** (selected tab, checkbox, form text) is `setState`, not Rx.
- A stream or subscription made in a widget is created in `initState` and closed or cancelled in `dispose`. Never build a stream inside `build()`.

**Login.** Save the tokens on success. `saveFrom` finds the access and refresh token in the usual response shapes; use `Session.save(accessToken: ..., refreshToken: ...)` for an unusual one. Import `helpers/session.dart` and `networks/exception_handler/failure.dart`:

```dart
Future<bool> postLogin({required String email, required String password}) =>
    send(() => api.postLoginData({"email": email, "password": password}));

@override
Future<bool> handleSuccessWithReturn(data) async {
  if (!await Session.saveFrom(data)) {
    return handleErrorWithReturn(Failure.badData);
  }
  return super.handleSuccessWithReturn(data);
}
```

The login button then opens `Routes.firstScreen`, never the home screen itself: `loading_screen.dart` runs `performPostLoginActions()` and picks the screen.

```dart
if (success) NavigationService.navigateToUntilReplacement(Routes.firstScreen);
```

**Load more pages:**

```dart
Future<bool> fetchMoreOrders({required int page}) => fetchMore(
      () => api.getOrdersData(page: page),
      merge: (loaded, more) => {
        ...more,
        "orders": [...loaded["orders"], ...more["orders"]],
      },
    );
```

**Two sources on one screen.** Use two `RxStreamBuilder`s. Only when one widget needs both, combine them in `initState`: `Rx.combineLatest2(getOrdersRxObj.fileData, getProfileRxObj.fileData, (orders, profile) => ...)`.

## Adding an API feature

Example: list orders. Do the steps in order.

**1. Endpoint** in `lib/networks/endpoints.dart`, class `Endpoints`. Ids go in the path (`static String order(int id) => "/orders/$id";`), query values go in the second argument of `getHttp`.

```dart
static String orders() => "/orders";
```

**2. API** (HTTP only)

```dart
// lib/features/orders/data/rx_get_orders/api.dart
import 'package:dio/dio.dart';
import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';

final class GetOrdersApi {
  static final GetOrdersApi _singleton = GetOrdersApi._internal();
  GetOrdersApi._internal();
  static GetOrdersApi get instance => _singleton;

  Future<Map> getOrdersData({required int page}) async {
    final Response response =
        await getHttp(Endpoints.orders(), {"page": page});
    return response.toMap();
  }
}
```

- `toMap()` handles every 2xx answer: an empty body becomes `{}`, a list becomes `{"data": [...]}`, and `"success": false` becomes an error with the server's message. Do not check status codes.
- Also available: `postHttp`, `putHttp`, `patchHttp`, `deleteHttp(path, data)`. For an upload pass `FormData`. For upload progress, extra headers or a `cancelToken` use `requestHttp`.

**3. Rx** (state only)

```dart
// lib/features/orders/data/rx_get_orders/rx.dart
import 'package:rxdart/rxdart.dart';
import '../../../../networks/rx_base.dart';
import 'api.dart';

final class GetOrdersRx extends RxResponseInt {
  final api = GetOrdersApi.instance;

  GetOrdersRx({required super.empty, required super.dataFetcher});

  ValueStream get fileData => dataFetcher.stream;

  Future<bool> fetchOrders({int page = 1}) =>
      fetch(() => api.getOrdersData(page: page));
}
```

**4. Register** in `lib/networks/api_acess.dart`

```dart
GetOrdersRx getOrdersRxObj =
    GetOrdersRx(empty: {}, dataFetcher: BehaviorSubject<Map>());
```

**5. Model.** Nullable fields, `fromJson`/`toJson`. Give every class a unique name (`OrdersData`, not `Data`), so two models can be imported together.

```dart
// lib/features/orders/model/orders_model.dart
class OrdersResponse {
  final bool? success;
  final List<OrderModel> orders;

  OrdersResponse({this.success, this.orders = const []});

  factory OrdersResponse.fromJson(Map<String, dynamic> json) => OrdersResponse(
        success: json["success"],
        orders: json["orders"] == null
            ? []
            : List<OrderModel>.from(
                json["orders"].map((x) => OrderModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "orders": orders.map((x) => x.toJson()).toList(),
      };
}

class OrderModel {
  final int? id;
  final String? title;

  OrderModel({this.id, this.title});

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      OrderModel(id: json["id"], title: json["title"]);

  Map<String, dynamic> toJson() => {"id": id, "title": title};
}
```

**6. Screen.** `RxStreamBuilder` handles every state. Do not write a `StreamBuilder` by hand.

```dart
// lib/features/orders/presentation/orders.dart
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../../../common_widgets/custom_appbar.dart';
import '../../../common_widgets/no_data_widget.dart';
import '../../../common_widgets/rx_stream_builder.dart';
import '../../../constants/text_font_style.dart';
import '../../../helpers/ui_helpers.dart';
import '../../../networks/api_acess.dart';
import '../model/orders_model.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    getOrdersRxObj.fetchOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(titleText: "Orders", showBackArrow: true),
      body: SafeArea(
        child: RxStreamBuilder<OrdersResponse>(
          rx: getOrdersRxObj,
          parse: OrdersResponse.fromJson,
          isEmpty: (response) => response.orders.isEmpty,
          emptyWidget: const NoDataWidget(
            title: "No orders",
            subtitle: "You have no orders yet.",
          ),
          onRetry: getOrdersRxObj.fetchOrders,
          builder: (context, response) => ListView.separated(
            padding: EdgeInsets.all(16.w),
            itemCount: response.orders.length,
            separatorBuilder: (_, __) => UIHelper.verticalSpace(12.h),
            itemBuilder: (context, index) => Text(
              response.orders[index].title ?? '',
              style: TextFontStyle.textStyle14c202020DMSans600,
            ),
          ),
        ),
      ),
    );
  }
}
```

For an action (login, submit), validate the form, then await the bool behind the blocking loader:

```dart
if (!_formKey.currentState!.validate()) return;
final bool success = await postOrderRxObj
    .postOrder(title: _titleController.text)
    .waitingForFutureWithoutBg();
if (success) NavigationService.navigateToUntilReplacement(Routes.ordersScreen);
```

**7. Route** in `lib/helpers/all_routes.dart`: a constant in `Routes` **and** a `case` in `generateRoute`. A constant without a case opens "Page not found".

```dart
static const String ordersScreen = '/OrdersScreen';

case Routes.ordersScreen:
  return _screen(const OrdersScreen(), settings);
```

With arguments: `NavigationService.navigateTo(Routes.x, {'id': 1})`, then `settings.arguments as Map` in the case. `NavigationService.goBack(result)` closes a screen.

**8. Test** in `test/features/orders/orders_test.dart` (see Tests).

## Components

Look here before writing a widget. If one almost fits, add a parameter to it instead of making a copy.

| Need | Use |
|---|---|
| States of an API call | `RxStreamBuilder` |
| Button | `CustomButton` (`isOutlined`, `icon`, `isLoading`), text only `CustomTexButton`, "No account? **Sign Up**" `CustomRichTextButton` |
| Input | `CustomTextFormField` (`isPassword` adds the eye, `readOnly` + `onTap` makes a picker), `CustomDropdown<T>` |
| Search | `CustomSearchField(onSearch: ...)`, already debounced |
| Bars | `CustomAppBar`, `CustomBottomNavBar` with an `IndexedStack` |
| Question / sheet | `await showConfirmDialog(...)` returns a bool, `showCustomBottomSheet(...)` |
| Message | `customToastMessage(title, text)`; API errors already show one |
| Loading / failed / empty | `WaitingWidget` / `NotFoundWidget` / `NoDataWidget`, `NoInternetWidget` |
| Blocking loader | `future.waitingForFutureWithoutBg()` |
| Network image | `AppNetworkImage` with scaled sizes: `height: 120.h` |

Colors, borders and fonts of inputs and buttons come from `CustomTheme` and `AppColors`. Change them there, not per screen.

## UI rules

| Need | Use | Not |
|---|---|---|
| Material / Cupertino | `package:material_ui/material_ui.dart`, `package:cupertino_ui/cupertino_ui.dart` | `package:flutter/material.dart`, `package:flutter/cupertino.dart` (deprecated) |
| Sizes | `.h` height, `.w` width, `.sp` text and icons, `.r` radius, circles and squares | raw numbers |
| Gaps | `UIHelper.verticalSpace(16.h)`, `UIHelper.horizontalSpace(8.w)` | `SizedBox` with raw numbers |
| Colors | `AppColors.*` | `Colors.*` (only `transparent`, `black`, `white` are allowed), `Color(0x...)` |
| Text | `TextFontStyle.*`, `.copyWith()` for a one-off | inline `TextStyle` |
| Navigation | `NavigationService.*`, `Routes.*` | `Navigator.of(context)` |
| Form validation | `lib/constants/validator.dart` | regex inside screens |
| Links, email, phone | `urlLunch(url)`, also `mailto:` and `tel:` | `launchUrl` in screens |
| Server times | `TimeConverter` | `DateTime.parse` in screens |
| Close the keyboard | `hideKeyboard()` | `FocusScope` |

- Design size is 375×812. Type the Figma number and add the extension.
- For the brand color in text use `.copyWith(color: AppColors.allPrimaryColor)`, not a style named after its hex, so a rebrand needs one edit.
- Shared widgets are classes with `const` constructors. Feature-only pieces are `buildXxx(model)` functions in `presentation/widget/`, or private `_buildXxx()` methods when one screen uses them.
- Dispose controllers. Check `mounted` before `setState` after an `await`. Never set a controller's text in `build()`.

## Assets, colors and fonts

After any change here run `dart run build_runner build`, then use the generated name. Never write an asset path as a string. Commit `lib/gen/`.

| Type | Put it in | Use |
|---|---|---|
| Photos, logos, illustrations | `assets/images/` | `Assets.images.logo.image(height: 80.h)` |
| Small UI icons | `assets/icons/` | `Assets.icons.cart.image(width: 24.r)` |
| Animations (`.json`) | `assets/lottie/` | `Lottie.asset(Assets.lottie.success)` |
| Colors | `assets/color/colors.xml` | `AppColors.c202020` |
| Fonts | `assets/fonts/` plus `pubspec.yaml` | `TextFontStyle.*` |

- **Files:** `snake_case` names. Everything in these folders ships inside the app, so delete what is unused and keep an animation under about 200 KB. A new folder needs its own line under `flutter: assets:`. Sharper PNGs go in `2.0x/` and `3.0x/` subfolders with the same file name. SVG needs `flutter_svg`, which is not installed.
- **Colors:** `<color name="cRRGGBB">#FFRRGGBB</color>`. Role names are only for brand roles: `allPrimaryColor`, `secondaryColor`, `scaffoldColor`.
- **Text styles:** `textStyle<size>c<RRGGBB><Font><weight>`, for example `textStyle14c202020DMSans600`. Look for an existing one first.
- **Fonts:** always `fontFamily: FontFamily.dMSans` with `fontFamilyFallback: const [FontFamily.openSans]`, never a typed name. The fallback is one bundled font, for characters the main font lacks. Only Regular files are bundled, so other weights are faked by the engine. For true weights add each file with its weight:

```yaml
- family: DMSans
  fonts:
    - asset: assets/fonts/DMSans-Regular.ttf
    - asset: assets/fonts/DMSans-SemiBold.ttf
      weight: 600
```

- **Figma import:** `dart run tool/figma_import.dart --token TOKEN --url "FIGMA_LINK"` adds missing colors and text styles and keeps the existing ones (`--colors` or `--text` for one of them). Ask the user for the token and the link; never write the token into a file.

## Storage, auth and errors

- Storage is `appData` from `helpers/di.dart`, always with a `kKey...` constant from `app_constants.dart`. It is not encrypted: no tokens, passwords or card data.
- `secureData` in `di.dart` is encrypted, for secrets only. It is slower, holds only text, and may throw: treat a failed read as "not there".
- `Session` in `helpers/session.dart` is the login: `Session.isLoggedIn`, `save`, `saveFrom`, `logout`. Every request to our server sends the token by itself. Never set an `Authorization` header.
- **Expired login (401)** is handled in `networks/dio/auth_interceptor.dart`, never in screens: with a refresh token it renews the login once and repeats the request; otherwise it calls `Session.logout()`. The refresh path is `Endpoints.refreshToken()`; its request body is in `_refresh()`.
- `Session.logout()` stops running requests, deletes the tokens, cleans all Rx objects, closes every screen and opens `Routes.firstScreen`. That is `loading_screen.dart`, which picks login or home. A logout button only calls this. Anything else that is personal must be removed there too.
- `performPostLoginActions()` runs on the loading screen at startup and after login. Put only requests there that decide the first screen; the user waits for them, 10 seconds at most. Other data is loaded by its screen.
- `Failure.from(error)` turns any error into a `type` for code and a `message` for the user. Texts for status codes are only in `networks/exception_handler/failure.dart`.
- Another server for one run or build: `--dart-define=API_URL=https://...`.
- Use `log()` from `dart:developer`, not `print()`. Uncaught errors end in `reportError()` in `helpers/error_reporting.dart`, the place to connect Crashlytics.

## Packages

- State is RxDart only. Prefer what is already in `pubspec.yaml`.
- Add with `flutter pub add <name>`. Remove a package when its last import goes.
- Never keep commented-out code in `lib/`.

**Google and Apple login, notifications, location, photos:** never write these from memory, their packages and the store rules change often. Use the tested files in `recipes/` and read [recipes/README.md](recipes/README.md) first: packages, setup and store rules.

| Need | Recipe |
|---|---|
| Google and Apple login, account deletion | `recipes/social_auth.dart` |
| Push notifications (Firebase) | `recipes/notification_service.dart` |
| Location, address, distance | `recipes/location_service.dart` |
| Photo from gallery or camera | `recipes/image_service.dart` |

Rules that cause store rejections:

- Ask for a permission when the user taps the feature, never at startup, and offer another way after a "no".
- Open Settings only from a button the user taps, only the page of this app. Never `App-Prefs:` links.
- Google login on iOS needs Apple login next to it. Accounts need a "Delete account" button.
- Every permission added to `AndroidManifest.xml` or `Info.plist` must belong to a visible feature.

## Code style

- Imports: relative inside `lib/`, `package:<name in pubspec.yaml>/...` only in `test/`.
- API and Rx classes are `final class`. Use explicit types in `data/`, no `var`.
- The `sdk:` lower bound in `pubspec.yaml` sets the Dart language version. Newer syntax (primary constructors, dot shorthands) does not compile until it is raised.
- Format only the files you touched.

## Tests

`FakeApi` answers requests, so the test runs the real API, Rx and screen code. Rx objects outlive a test: `clean()` them in `setUp`.

```dart
// test/features/orders/orders_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/common_widgets/not_found_widget.dart';
import 'package:template_flutter/features/orders/presentation/orders.dart';
import 'package:template_flutter/networks/api_acess.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() async => await setUpTestDependencies());
  tearDownAll(() async => await tearDownTestDependencies());
  setUp(() => getOrdersRxObj.clean());

  testWidgets('shows the orders', (tester) async {
    FakeApi((request) => (200, {
          'success': true,
          'orders': [
            {'id': 1, 'title': 'Pizza'}
          ],
        }));
    await tester.pumpWidget(testableWidget(const OrdersScreen()));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Pizza'), findsOneWidget);
  });

  testWidgets('shows the failed state', (tester) async {
    FakeApi((request) => (500, {'message': 'Server is down'}));
    await tester.pumpWidget(testableWidget(const OrdersScreen()));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(NotFoundWidget), findsOneWidget);
  });
}
```

- `testableWidget` for anything using ScreenUtil, the theme or routes; `simpleTestableWidget` otherwise.
- `pumpAndSettle()` never finishes while a spinner or Lottie is visible. Use `pump()`.
- `find.text` misses `RichText` spans. Match with `find.byWidgetPredicate` and `toPlainText()`.
- Call `tester.ensureVisible(finder)` before tapping below the fold.
- Mock with `mocktail`.

## Before saying it is done

```bash
dart analyze --fatal-infos
flutter test
dart run tool/analyze_architecture.dart   # 0 failures and no new warnings
```
