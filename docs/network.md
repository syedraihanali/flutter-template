# Network

## A request

```dart
final json = await ref.read(apiClientProvider).get('/orders', query: {'page': 1});
final orders = json.getList('data', Order.fromJson);
```

`get`, `post`, `put`, `patch`, `delete`, `upload` and `download` return JSON or throw a `Failure`. Everything else happens by itself:

- the address of the server, the login token, language and version of the app
- a new token when the old one expired, once for all waiting requests
- another try after a short problem, with growing pauses
- a log without passwords and tokens

Requests belong into `data/` or into a controller, never into a page.

## Settings

- The **address** is in `config/*.json`: `API_URL`.
- **How the server works** is in [lib/app/api_settings.dart](../lib/app/api_settings.dart): the path that renews the token, extra headers, time limits, how often a request is repeated.
- **The login requests** are in `lib/features/auth/data/auth_repository.dart`. `AuthTokens.find` understands the usual answers, such as `access_token`, `accessToken`, `token`, also inside `data` or `tokens`.

## Models

```sh
dart run tool/make_model.dart Product --feature shop --example answer.json
```

This writes a class from an example of the server. By hand:

```dart
factory Product.fromJson(Json json) => Product(
  id: json.requireString('id'),            // throws when it is missing
  name: json.getString('name'),            // '' when it is missing
  price: json.getInt('price'),             // also reads "12"
  soldAt: json.getDateOrNull('sold_at'),
  city: json.getString('address.city'),    // inside of another object
  tags: json.getStrings('tags'),
  state: json.getEnum('state', OrderState.values, or: OrderState.open),
);
```

These readers never crash because the server sent a number as text or forgot a field. Use `require...` only for what the object cannot exist without.

## Errors

There is one error type, `Failure`. Its `type` is for the code, `failure.text(l10n)` is for the user. A message of the server is shown when it is readable.

| Answer | Type | What happens |
|---|---|---|
| no connection | `noInternet` | tried again, saved data is shown |
| 400, 422 | `validation` | `failure.fields` has the reason for each field |
| 401 with a token | `sessionExpired` | a new token, otherwise the login page |
| 401 without | `unauthorised` | such as a wrong password |
| 409 | `conflict` | |
| 426 | `outdatedApp` | the page "Please update" |
| 429, 503 | `tooManyRequests`, `maintenance` | waits as long as the server says |

Errors of single fields go to the form: `AppTextField(error: failure.fields['email'])`.

## Files

```dart
await api.upload(
  '/me/photo',
  files: [UploadFile('photo', path)],
  onProgress: (progress) => ...,
);
```

## Requests that must not happen twice

A payment, an order: the answer can get lost, and the user taps again. Create an id with the form and send it with every try:

```dart
await api.post('/orders', data: order, idempotencyKey: id);
```

The server keeps the answer for this key and returns it again instead of creating a second order.

## What the server should do

- Answer with JSON, and with a status code that fits.
- `{"message": "..."}` for the user, `{"errors": {"email": ["..."]}}` for fields.
- Send dates as `2026-05-01T10:00:00Z` and money as whole numbers in the smallest unit.
- Accept only `https`. Phones refuse the rest.
- Keep access tokens short, 15 minutes to an hour, and give a refresh token.
