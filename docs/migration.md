# From the old RxDart template

An app that was made from the first version of this template keeps working. Move it when you want to work on it for longer, one feature after the other.

## The way

1. Make a new project with `create_project`, with the same `--org` and `--name` as the old app, so it stays the same app in the stores. Compare the ids in `build.gradle.kts` and in Xcode.
2. Copy pictures, fonts, colors and the icon. Set the brand.
3. Bring over your key: the keystore and `key.properties` go into `android/`. An old key with the password `12345678` that was in git should be replaced. Google Play calls it "Request upload key reset".
4. Move one feature after the other. Begin with one that has few connections.
5. Set `versionCode` higher than the last one in the store.

What the old app saved with `get_storage` is not read. The user logs in once more. If something else is important, read it in a `StartupStep`.

## Where things are now

| Before | Now |
|---|---|
| `networks/endpoints.dart` | address in `config/*.json`, paths next to the request |
| `networks/dio/dio.dart`, `getHttp`, `postHttp` | `apiClientProvider`: `get`, `post`, ... |
| `networks/api_acess.dart`, `xRxObj` | a provider in the `controller/` of the feature |
| `RxResponseInt`, `rx.dart` | `CachedNotifier`, `PagedNotifier` or a table |
| `RxStreamBuilder` | `AsyncView` |
| `Failure`, `ErrorMessageHandler` | `Failure`, `failure.text(l10n)` |
| `Session`, `appData`, `kKeyAccessToken` | `sessionProvider`, `SecretStore`, `KeyValueStore` |
| `all_routes.dart`, `NavigationService` | `lib/app/routes.dart`, `context.push` |
| `loading_screen.dart`, `welcome_screen.dart` | `bootstrap`, the first tab |
| `.waitingForFutureWithoutBg()` | `AppButton` by itself, or `messenger.whileLoading` |
| `customToastMessage` | `messenger.success`, `error` |
| `UIHelper.verticalSpace` | `const Gap(16)` |
| `TextFontStyle.textStyle16c202020DMSans600` | `AppText.subtitle.colored(context.colors.text)` |
| `AppColors.cXXXXXX` in pages | `context.colors.primary` |
| `CustomButton`, `CustomTextFormField`, ... | `AppButton`, `AppTextField`, ... |
| `emailValidator` and others | `Validate(l10n)` |
| `time_converter.dart`, `helper_methods.dart` | [Helpers](helpers.md) |
| `url_lunch.dart` | `Links` |
| `build_signed_apk.dart` | `build_release.dart` |

## An example

Before, two files and an entry in a list:

```dart
class GetOrdersRx extends RxResponseInt<OrdersModel> {
  Future<void> getOrders() async { ... dataFetcher.sink.add(data); }
}
```

After:

```dart
final ordersProvider = AsyncNotifierProvider<OrdersController, List<Order>>(
  OrdersController.new,
);

class OrdersController extends CachedNotifier<List<Order>> {
  @override
  String get cacheKey => 'orders';

  @override
  Future<Json> download() => ref.read(apiClientProvider).get('/orders');

  @override
  List<Order> parse(Json json) => json.getList('data', Order.fromJson);
}
```
