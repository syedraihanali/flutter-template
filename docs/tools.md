# Tools

All of them are plain Dart. `--help` shows the options.

| `dart run tool/...` | |
|---|---|
| `create_project.dart` | makes a new project from the template |
| `make_feature.dart <names>` | writes a feature: `stored`, `online` or `empty` |
| `make_model.dart <Name>` | writes a class for data of the server, also from an example answer |
| `add_module.dart <name>` | adds push messages, maps, calls and more |
| `remove_feature.dart <name>` | deletes a feature with its table, routes, texts and tests |
| `generate.dart` | database code, texts, names of images. `--watch` does it all the time |
| `check.dart` | everything before a commit. `--fix` repairs what it can |
| `analyze_architecture.dart` | only the rules of [Architecture](architecture.md) |
| `figma_import.dart --url <link>` | colors of a Figma page |
| `build_release.dart` | the signed app for the stores |
| `update_core.dart --from <template>` | brings a newer version of the template into a project |

## Examples

```sh
dart run tool/make_feature.dart customers --fields "name:text,phone:text?,visits:int,isActive:bool"
dart run tool/make_feature.dart articles --kind online --fields "title:text,image:text?"
dart run tool/make_model.dart Weather --example answer.json
dart run tool/build_release.dart --apk
```

Types of fields: `text`, `int`, `double`, `bool`, `date`. A `?` means "may be missing", `[]` a list (only for data of the server).

## On GitHub

`.github/workflows/check.yml` runs `check.dart` for every push and pull request.
