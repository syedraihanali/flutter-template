# Decisions

Why the template is built like this, and when you should decide differently.

**Riverpod for state, without code generation.** The compiler finds missing providers, tests replace any part, and nothing depends on a `BuildContext`. The generator saves a few letters and costs build time and one more tool that can break. RxDart, which the template used before, is good for streams, but the state lived in global objects that no test could replace.

**Drift for the database.** SQL is checked when the app is built, a page follows the tables by itself, and it has tools to change and test old databases. SQLite will still be readable in twenty years. Isar and Hive are faster in some tests, but their future was uncertain more than once.

**The database first, then the server.** A page that waits for the server is slow every day and useless in a tunnel. This way the app is fast everywhere, and an app without any server is the same code.

**An own small sync instead of a service.** It works with every normal REST server, and is about 600 lines you can read. PowerSync, ElectricSQL or Firestore are good when several people work on the same data all the time, and when you accept to depend on them.

**The last change wins.** Enough for data that belongs to one user. For more see "Two devices" in [Sync](sync.md).

**Folders for features, not for kinds of files.** What changes together is together, and a feature can be deleted.

**No own layer of use cases, entities and mappers.** For most features it is three more files that only pass something on. A big feature can add them for itself.

**Modules that are copied, not packages.** Chat or a shop is different in every app. Code you own can be changed. The price is that updates of a module do not arrive by themselves, `git diff` with a new template shows them.

**One list for features, routes and tables.** Finding things by magic would save three lines and make mistakes hard to see.

**Texts and models without a generator where a small helper is enough.** `json.getString('name')` never crashes because of one wrong field. `freezed` and `json_serializable` are fine in addition, they do not disturb anything here.

**Notifications that are not exact.** Nobody notices three minutes, but the battery does, and Google checks every app that wants more.

**No animations from files.** All of them are a few hundred lines of code, follow the colors of the theme and stop when the user wants less motion.

**Portrait on phones.** Most apps look the same in both directions, and half of the work is gone. Change `orientations` in `lib/app/setup.dart`.

**Simple English in comments.** Most people who read them did not grow up with English.
