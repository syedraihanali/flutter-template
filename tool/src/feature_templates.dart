/// The files of a new feature.
library;

import 'fields.dart';
import 'project.dart';

/// Writes the files of one feature. `items` is the name of the feature, such as
/// notes, and `item` is one of them.
abstract base class FeatureTemplate {
  FeatureTemplate(this.items, this.item, this.fields);

  final Name items;
  final Name item;
  final List<Field> fields;

  /// The content by path, from the folder of the project.
  Map<String, String> get files;
  List<String> get routes;
  Json get texts;

  /// Where the feature starts.
  String get mainRoute => 'Routes.${items.variable}';

  String get folder => 'lib/features/${items.file}';

  /// The first text, it stands for the whole record in a list.
  Field get title => fields.firstWhere(
    (field) => field.type == FieldType.text && !field.isList,
    orElse: () => stop(
      'At least one field has to be a text, such as '
      'title:text.',
    ),
  );

  String get _titleText => title.mayBeNull ? "${title.name} ?? ''" : title.name;

  String get _tab =>
      '''
  @override
  List<AppTab> get tabs => [
    AppTab(
      path: $mainRoute,
      label: (l10n) => l10n.${items.variable}Title,
      icon: Icons.circle_outlined,
      selectedIcon: Icons.circle,
      builder: (_, _) => const ${items.type}Screen(),
    ),
  ];
''';
}

/// One page and nothing else.
final class EmptyFeature extends FeatureTemplate {
  EmptyFeature(super.items, super.item, super.fields);

  @override
  List<String> get routes => [
    "static const String ${items.variable} = '/${items.file.replaceAll('_', '-')}';",
  ];

  @override
  Json get texts => {'${items.variable}Title': items.title};

  @override
  Map<String, String> get files => {
    '$folder/${items.file}_feature.dart':
        '''
import '../../app/routes.dart';
import '../../core/ui.dart';
import 'presentation/${items.file}_screen.dart';

final class ${items.type}Feature extends AppFeature {
  const ${items.type}Feature();

  @override
  String get name => '${items.file}';

$_tab}
''',
    '$folder/presentation/${items.file}_screen.dart':
        '''
import '../../../core/ui.dart';

class ${items.type}Screen extends StatelessWidget {
  const ${items.type}Screen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.${items.variable}Title)),
    body: EmptyView(title: context.l10n.${items.variable}Title),
  );
}
''',
  };
}

/// A list from the server. The last answer is shown without internet.
final class OnlineFeature extends FeatureTemplate {
  OnlineFeature(super.items, super.item, super.fields);

  ModelClass get _model =>
      ModelClass(item, [Field('id', type: FieldType.text), ...fields]);

  @override
  List<String> get routes => [
    "static const String ${items.variable} = '/${items.file.replaceAll('_', '-')}';",
    "static String ${item.variable}(String id) => '/${item.file.replaceAll('_', '-')}/\$id';",
  ];

  @override
  Json get texts => {
    '${items.variable}Title': items.title,
    '${items.variable}Empty': 'Nothing here yet',
  };

  @override
  Map<String, String> get files => {
    '$folder/${items.file}_feature.dart':
        '''
import '../../app/routes.dart';
import '../../core/ui.dart';
import 'presentation/${item.file}_screen.dart';
import 'presentation/${items.file}_screen.dart';

final class ${items.type}Feature extends AppFeature {
  const ${items.type}Feature();

  @override
  String get name => '${items.file}';

$_tab
  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.${item.variable}(':id'),
      (state) => ${item.type}Screen(id: state.pathParameters['id']!),
    ),
  ];
}
''',
    '$folder/model/${item.file}.dart': '''
import '../../../core/core.dart';

${_model.code}''',
    '$folder/controller/${items.file}_controller.dart':
        '''
import '../../../core/core.dart';
import '../../../core/data.dart' show responseCacheProvider;
import '../model/${item.file}.dart';

/// All ${items.words.join(' ')}, page by page. Pages that were loaded before are also shown without
/// internet.
final ${items.variable}Provider =
    AsyncNotifierProvider<${items.type}Controller, Paged<${item.type}>>(
      ${items.type}Controller.new,
    );

class ${items.type}Controller extends PagedNotifier<${item.type}> {
  @override
  Future<PageResult<${item.type}>> loadPage(int page, String? cursor) async {
    final json = await ref
        .read(responseCacheProvider)
        .loadOrSaved(
          '${items.file}-\$page',
          () => ref
              .read(apiClientProvider)
              .get('/${items.file}', query: {'page': page}),
        );
    return PageResult(
      json.getList('data', ${item.type}.fromJson),
      hasMore: json.getBool('has_more'),
    );
  }
}

/// One of them, also when the page was opened with a link.
final ${item.variable}Provider = FutureProvider.autoDispose
    .family<${item.type}, String>((ref, id) async {
      final json = await ref
          .watch(responseCacheProvider)
          .loadOrSaved(
            '${item.file}-\$id',
            () => ref.read(apiClientProvider).get('/${items.file}/\$id'),
          );
      return ${item.type}.fromJson(json.getMapOrNull('data') ?? json);
    });
''',
    '$folder/presentation/${items.file}_screen.dart':
        '''
import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../controller/${items.file}_controller.dart';

class ${items.type}Screen extends ConsumerWidget {
  const ${items.type}Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(${items.variable}Provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.${items.variable}Title)),
      body: PageWidth(
        child: PagedListView(
          value: ref.watch(${items.variable}Provider),
          onRefresh: controller.refresh,
          onLoadMore: controller.loadMore,
          empty: EmptyView(title: l10n.${items.variable}Empty),
          itemBuilder: (context, ${item.variable}) => AppCard(
            key: ValueKey(${item.variable}.id),
            onTap: () => context.push(Routes.${item.variable}(${item.variable}.id)),
            child: Text(${item.variable}.$_titleText, style: AppText.label),
          ),
        ),
      ),
    );
  }
}
''',
    '$folder/presentation/${item.file}_screen.dart':
        '''
import '../../../core/ui.dart';
import '../controller/${items.file}_controller.dart';

class ${item.type}Screen extends ConsumerWidget {
  const ${item.type}Screen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(),
    body: AsyncView(
      value: ref.watch(${item.variable}Provider(id)),
      onRetry: () => ref.invalidate(${item.variable}Provider(id)),
      builder: (${item.variable}) => PageWidth(
        child: ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            Text(${item.variable}.$_titleText, style: AppText.headline),
          ],
        ),
      ),
    ),
  );
}
''',
    'test/features/${items.file}_test.dart':
        '''
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/features/${items.file}/controller/${items.file}_controller.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';

void main() {
  FakeServer server() => FakeServer(
    (request) => switch (request.path) {
      '/${items.file}' => (
        200,
        {
          'data': [
            {'id': '1', '${title.key}': 'First'},
          ],
        },
      ),
      _ => (404, <String, Object>{}),
    },
  );

  test('the list is also there without internet', () async {
    final app = startedApp(server: server());
    final first = await app.container.read(${items.variable}Provider.future);
    expect(first.items.single.id, '1');

    app.server.isOffline = true;
    app.container.invalidate(${items.variable}Provider);
    final second = await app.container.read(${items.variable}Provider.future);
    expect(second.items.single.id, '1');
  });

  testWidgets('shows the list', (tester) async {
    tester.useScreen(phone);
    final app = startedApp(server: server());
    await app.open(tester, path: $mainRoute);
    await tester.runAsync(
      () => app.container.read(${items.variable}Provider.future),
    );
    await tester.wait();
    expect(find.text('First'), findsOneWidget);
    await tester.closeApp();
  });
}
''',
  };
}

/// Records of the user that live on the device and sync with the server.
final class StoredFeature extends FeatureTemplate {
  StoredFeature(super.items, super.item, super.fields);

  @override
  List<String> get routes => [
    "static const String ${items.variable} = '/${items.file.replaceAll('_', '-')}';",
    "static const String new${item.type} = '/${item.file.replaceAll('_', '-')}/new';",
    "static String ${item.variable}(String id) => '/${item.file.replaceAll('_', '-')}/\$id';",
  ];

  @override
  Json get texts => {
    '${items.variable}Title': items.title,
    '${items.variable}Empty': 'Nothing here yet',
    '${items.variable}New': 'New ${item.words.join(' ')}',
    '${items.variable}Edit': 'Edit ${item.words.join(' ')}',
    '${items.variable}Deleted': 'Deleted',
    '${items.variable}Gone': 'This is not here anymore',
    for (final field in fields) _label(field): field.title,
  };

  String _label(Field field) => '${items.variable}Field${_big(field.name)}';

  static String _big(String text) => text[0].toUpperCase() + text.substring(1);

  @override
  Map<String, String> get files => {
    '$folder/${items.file}_feature.dart': _feature,
    '$folder/data/${items.file}_table.dart': _table,
    '$folder/data/${items.file}_repository.dart': _repository,
    '$folder/data/${items.file}_sync.dart': _sync,
    '$folder/controller/${items.file}_controller.dart': _controller,
    '$folder/presentation/${items.file}_screen.dart': _listScreen,
    '$folder/presentation/${item.file}_edit_screen.dart': _editScreen,
    'test/features/${items.file}_test.dart': _test,
  };

  String get _feature =>
      '''
import '../../app/routes.dart';
import '../../core/data.dart' show SyncHandler, outboxProvider;
import '../../core/ui.dart';
import 'data/${items.file}_repository.dart';
import 'data/${items.file}_sync.dart';
import 'presentation/${item.file}_edit_screen.dart';
import 'presentation/${items.file}_screen.dart';

final class ${items.type}Feature extends AppFeature {
  const ${items.type}Feature();

  @override
  String get name => '${items.file}';

$_tab
  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.new${item.type},
      (_) => const ${item.type}EditScreen(),
      transition: AppTransition.slideUp,
    ),
    appRoute(
      Routes.${item.variable}(':id'),
      (state) => ${item.type}EditScreen(id: state.pathParameters['id']),
    ),
  ];

  @override
  List<SyncHandler> syncHandlers(Ref ref) => [
    ${items.type}Sync(
      ref.watch(apiClientProvider),
      ref.watch(outboxProvider),
      ref.watch(${items.variable}RepositoryProvider),
    ),
  ];
}
''';

  String get _table =>
      '''
import '../../../core/data.dart';

@DataClassName('${item.type}')
class ${items.type} extends Table with RecordColumns {
${fields.map((field) => field.column).join('\n')}
}
''';

  String get _repository =>
      '''
import '../../../core/data.dart';
import '${items.file}_repository.drift.dart';
import '${items.file}_table.dart';
import '${items.file}_table.drift.dart';

export '${items.file}_table.drift.dart' show ${item.type};

/// All ${items.words.join(' ')} on this device. A change is saved together with a note for the
/// sync, so nothing here waits for the server.
@DriftAccessor(tables: [${items.type}])
class ${items.type}Repository extends DatabaseAccessor<GeneratedDatabase>
    with \$${items.type}RepositoryMixin {
  ${items.type}Repository(super.attachedDatabase, this._outbox);

  /// The name of the data in the outbox and on the server.
  static const String collection = '${items.file}';

  final Outbox _outbox;

  /// The newest first.
  Stream<List<${item.type}>> watchAll() => (select(
    ${items.variable},
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();

  Future<${item.type}?> find(String id) =>
      (select(${items.variable})..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Adds a new one, or saves a changed one. The server only gets the fields
  /// that are different.
  Future<void> save(${item.type} ${item.variable}) => transaction(() async {
    final old = await find(${item.variable}.id);
    final changed = ${item.variable}.copyWith(updatedAt: utcNow());
    await into(${items.variable}).insertOnConflictUpdate(changed.toCompanion(false));
    final json = toJson(changed);
    if (old == null) {
      await _outbox.add(collection, changed.id, OutboxAction.create, json);
      return;
    }
    final before = toJson(old);
    await _outbox.add(collection, changed.id, OutboxAction.update, {
      for (final MapEntry(:key, :value) in json.entries)
        if (value != before[key]) key: value,
    });
  });

  Future<void> remove(${item.type} ${item.variable}) => transaction(() async {
    await (delete(${items.variable})..where((t) => t.id.equals(${item.variable}.id))).go();
    await _outbox.add(collection, ${item.variable}.id, OutboxAction.delete);
  });

  // For the sync

  Future<void> storeFromServer(List<Json> records) => batch(
    (batch) => batch.insertAllOnConflictUpdate(${items.variable}, [
      // `toCompanion(false)` also writes null.
      for (final json in records) fromJson(json).toCompanion(false),
    ]),
  );

  Future<void> removeFromServer(List<String> ids) =>
      (delete(${items.variable})..where((t) => t.id.isIn(ids))).go();

  /// What the server gets.
  static Json toJson(${item.type} ${item.variable}) => {
${fields.map((field) => "    '${field.key}': ${field.toJson(item.variable)},\n").join()}    'created_at': ${item.variable}.createdAt.toUtc().toIso8601String(),
    'updated_at': ${item.variable}.updatedAt.toUtc().toIso8601String(),
  };

  static ${item.type} fromJson(Json json) => ${item.type}(
    id: json.requireString('id'),
${fields.map((field) => '    ${field.name}: ${field.fromJson},\n').join()}    createdAt: json.getDate('created_at', or: utcNow()),
    updatedAt: json.getDate('updated_at', or: utcNow()),
  );
}

final ${items.variable}RepositoryProvider = Provider<${items.type}Repository>(
  (ref) =>
      ${items.type}Repository(ref.watch(databaseProvider), ref.watch(outboxProvider)),
);
''';

  String get _sync =>
      '''
import '../../../core/data.dart';
import '${items.file}_repository.dart';

/// Syncs with `/${items.file}` on the server, see docs/sync.md.
final class ${items.type}Sync extends RestSyncHandler {
  ${items.type}Sync(super.api, super.outbox, this._${items.variable});

  final ${items.type}Repository _${items.variable};

  @override
  String get collection => ${items.type}Repository.collection;

  @override
  String get path => '/${items.file}';

  @override
  Future<void> store(List<Json> records) =>
      _${items.variable}.storeFromServer(records);

  @override
  Future<void> removeAll(List<String> ids) =>
      _${items.variable}.removeFromServer(ids);
}
''';

  String get _controller =>
      '''
import '../../../core/core.dart';
import '../data/${items.file}_repository.dart';

/// It changes by itself with the database.
final ${items.variable}Provider = StreamProvider.autoDispose<List<${item.type}>>(
  (ref) => ref.watch(${items.variable}RepositoryProvider).watchAll(),
);

/// One of them, or null when it does not exist.
final ${item.variable}Provider = FutureProvider.autoDispose.family<${item.type}?, String>(
  (ref, id) => ref.watch(${items.variable}RepositoryProvider).find(id),
);

/// What the user can do. The events are for other features, such as
/// gamification.
final ${item.variable}ActionsProvider = Provider<${item.type}Actions>(${item.type}Actions.new);

final class ${item.type}Actions {
  const ${item.type}Actions(this._ref);

  final Ref _ref;

  ${items.type}Repository get _repository => _ref.read(${items.variable}RepositoryProvider);

  /// An empty one for the form. It is not saved yet.
  static ${item.type} blank() {
    final now = clock.now().toUtc();
    return ${item.type}(
      id: Id.create(),
${fields.where((field) => !field.mayBeNull).map((field) => '      ${field.name}: ${field.empty},\n').join()}      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> add(${item.type} ${item.variable}) async {
    await _repository.save(${item.variable});
    _ref.read(eventsProvider).emit('${item.file}_created', {'id': ${item.variable}.id});
  }

  Future<void> save(${item.type} ${item.variable}) => _repository.save(${item.variable});
  Future<void> remove(${item.type} ${item.variable}) => _repository.remove(${item.variable});
}
''';

  String get _listScreen =>
      '''
import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../controller/${items.file}_controller.dart';

class ${items.type}Screen extends ConsumerWidget {
  const ${items.type}Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.${items.variable}Title)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.${items.variable}New,
        onPressed: () => context.push(Routes.new${item.type}),
        child: const Icon(Icons.add_rounded),
      ),
      body: PageWidth(
        child: AsyncView(
          value: ref.watch(${items.variable}Provider),
          loading: const SkeletonList(),
          onRetry: () => ref.invalidate(${items.variable}Provider),
          isEmpty: (${items.variable}) => ${items.variable}.isEmpty,
          empty: EmptyView(title: l10n.${items.variable}Empty),
          builder: (${items.variable}) => PullToRefresh(
            onRefresh: () => ref.read(syncProvider.notifier).sync(),
            child: ListView.separated(
              // Room for the button at the bottom.
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 96.h),
              itemCount: ${items.variable}.length,
              separatorBuilder: (_, _) => const Gap(12),
              itemBuilder: (context, index) {
                final ${item.variable} = ${items.variable}[index];
                return AppCard(
                  key: ValueKey(${item.variable}.id),
                  onTap: () => context.push(Routes.${item.variable}(${item.variable}.id)),
                  child: Text(${item.variable}.$_titleText, style: AppText.label),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
''';

  String _set(Field field, String value) =>
      '_change(_${item.variable}.copyWith(${field.name}: '
      '${field.mayBeNull ? 'Value($value)' : value}))';

  String _input(Field field) {
    final value = '_${item.variable}.${field.name}';
    final label = 'l10n.${_label(field)}';
    return switch (field.type) {
      FieldType.bool =>
        '''
                SettingsSwitch(
                  icon: Icons.toggle_on_outlined,
                  title: $label,
                  value: $value${field.mayBeNull ? ' ?? false' : ''},
                  onChanged: (isOn) => ${_set(field, 'isOn')},
                ),''',
      FieldType.date =>
        '''
                SettingsTile(
                  icon: Icons.event_outlined,
                  title: $label,
                  value: $value${field.mayBeNull ? '?' : ''}.dayText(l10n),
                  onTap: () async {
                    final day = await _pickDay($value);
                    if (day == null) return;
                    ${_set(field, 'day')};
                  },
                ),''',
      FieldType.int || FieldType.double =>
        '''
                AppTextField(
                  label: $label,
                  initialValue: $value${field.mayBeNull ? "?.toString() ?? ''" : '.toString()'},
                  keyboardType: ${field.type == FieldType.double ? 'const TextInputType.numberWithOptions(decimal: true)' : 'TextInputType.number'},
                  validator: Validate(l10n).number(),
                  onChanged: (text) => ${_set(field, '${field.type.name}.tryParse(text)${field.mayBeNull ? '' : ' ?? 0'}')},
                ),''',
      _ =>
        '''
                AppTextField(
                  label: $label,
                  initialValue: $value,
${field == title ? '                  hasFocusAtStart: widget.isNew,\n' : ''}                  capitalization: TextCapitalization.sentences,
${field == title && !field.mayBeNull ? '                  validator: Validate(l10n).required,\n' : ''}                  onChanged: (text) => ${_set(field, field.mayBeNull ? 'text.trim().orNull' : 'text.trim()')},
                ),''',
    };
  }

  String get _editScreen {
    final hasValue = fields.any((field) => field.mayBeNull);
    final hasDate = fields.any((field) => field.type == FieldType.date);
    return '''
${hasValue ? "import '../../../core/data.dart' show Value;\n" : ''}import '../../../core/ui.dart';
import '../controller/${items.file}_controller.dart';
import '../data/${items.file}_repository.dart';

/// Adds one, or changes the one with [id].
class ${item.type}EditScreen extends ConsumerWidget {
  const ${item.type}EditScreen({this.id, super.key});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    if (id == null) return _Form(${item.type}Actions.blank(), isNew: true);
    return AsyncView(
      value: ref.watch(${item.variable}Provider(id)),
      loading: const Scaffold(body: LoadingView()),
      builder: (${item.variable}) => ${item.variable} == null
          ? Scaffold(
              appBar: AppBar(),
              body: EmptyView(title: context.l10n.${items.variable}Gone),
            )
          : _Form(${item.variable}, isNew: false),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.${item.variable}, {required this.isNew});

  final ${item.type} ${item.variable};
  final bool isNew;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final GlobalKey<FormState> _form = GlobalKey();

  /// Changes from the server do not touch an open form.
  late final ${item.type} _before = widget.${item.variable};
  late ${item.type} _${item.variable} = widget.${item.variable};
  bool _isSaved = false;

  void _change(${item.type} ${item.variable}) => setState(() => _${item.variable} = ${item.variable});

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final actions = ref.read(${item.variable}ActionsProvider);
    await (widget.isNew ? actions.add(_${item.variable}) : actions.save(_${item.variable}));
    _close();
  }

  Future<void> _delete() async {
    final actions = ref.read(${item.variable}ActionsProvider);
    final messenger = ref.read(messengerProvider);
    final text = context.l10n.${items.variable}Deleted;
    await actions.remove(_before);
    messenger.undo(text, () => actions.save(_before));
    _close();
  }

  void _close() {
    if (!mounted) return;
    setState(() => _isSaved = true);
    // The guard has to know first that there is nothing to lose.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.canPop() ? context.pop() : context.go('/');
    });
  }
${hasDate ? '''

  Future<DateTime?> _pickDay(DateTime? old) async {
    final day = await showDatePicker(
      context: context,
      initialDate: old?.toLocal() ?? clock.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    return day?.toUtc();
  }
''' : ''}
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LeaveGuard(
      hasChanges: _${item.variable} != _before && !_isSaved,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isNew ? l10n.${items.variable}New : l10n.${items.variable}Edit),
          actions: [
            if (!widget.isNew)
              IconButton(
                tooltip: l10n.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: _delete,
              ),
          ],
        ),
        body: PageWidth(
          child: Form(
            key: _form,
            child: ListView(
              padding: EdgeInsets.all(20.w),
              children: [
${fields.map(_input).join('\n                const Gap(16),\n')}
                const Gap(28),
                AppButton(label: l10n.save, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
''';
  }

  String get _test =>
      '''
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/data.dart' show ${title.mayBeNull ? 'Value, ' : ''}outboxProvider;
import 'package:template_flutter/core/ui.dart';
import 'package:template_flutter/features/${items.file}/controller/${items.file}_controller.dart';
import 'package:template_flutter/features/${items.file}/data/${items.file}_repository.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';

void main() {
  ${item.type} ${item.variable}(String text) =>
      ${item.type}Actions.blank().copyWith(${title.name}: ${title.mayBeNull ? 'Value(text)' : 'text'});

  test('a change is saved here and waits for the server', () async {
    final app = startedApp(server: FakeServer());
    final first = ${item.variable}('First');
    await app.read(${item.variable}ActionsProvider).add(first);
    final entry = await app.read(outboxProvider).next({'${items.file}'});
    expect(entry!.recordId, first.id);
    expect(entry.body['${title.key}'], 'First');
  });

  test('every field survives the way to the server and back', () {
    final before = ${item.variable}('First');
    final json = {'id': before.id, ...${items.type}Repository.toJson(before)};
    expect(${items.type}Repository.fromJson(json), before);
  });

  testWidgets('add one', (tester) async {
    tester.useScreen(phone);
    final app = startedApp();
    await app.open(tester, path: $mainRoute);
    await tester.tap(find.byTooltip('New ${item.words.join(' ')}'));
    await tester.wait();
    await tester.enterText(find.byType(EditableText).first, 'First');
    await tester.scrollUntilVisible(
      find.text('Save'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Save'));
    await tester.wait();
    expect(find.text('First'), findsOneWidget);
    await tester.closeApp();
  });
}
''';
}
