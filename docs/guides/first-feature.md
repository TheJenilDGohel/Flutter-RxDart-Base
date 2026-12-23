---
seo_title: "Build a Flutter feature with an RxDart BLoC"
description: "Generate a profile feature with Mason, wire its route, implement a repository and model, connect AppResponseBuilder and test the state transitions."
---

# Build a first feature

This walkthrough follows the current `bloc` template, using a feature named `profile`. It is a scaffolding example, not a real backend implementation.

## 1. Scaffold

From the generated app root:

```bash
mason make bloc --feature_name profile
```

This creates the following files plus seven BLoC test cases:

```text
lib/features/profile/
  bloc/profile_bloc.dart
  repo/profile_repo.dart
  model/profile_model.dart
  widgets/profile_content_widget.dart
  profile_page.dart
test/features/profile/bloc/profile_bloc_test.dart
```

The pre-gen hook takes the app package name from `pubspec.yaml`; formatting is attempted by the post-gen hook.

## 2. Register the route

Add the constant **inside** the existing `Routes` class in `lib/utils/router/routes.dart`:

```dart
static const String profile = '/profile';
```

In `lib/utils/router/app_router.dart`, import the generated page using your actual app package name (for example `my_app`). Add the route to the existing `routes` list above the route marker:

```dart
// Add to the existing imports:
import 'package:my_app/features/profile/profile_page.dart';

// Add inside AppRouter.router's routes list:
GoRoute(
  path: Routes.profile,
  builder: (_, _) => const ProfilePage(),
),
```

Navigate from a widget that imports `package:go_router/go_router.dart` and your `Routes` registry:

```dart
context.push(Routes.profile);
```

The current harness does not include the old automatic route-wiring script. A manually wired route keeps paths inspectable and deep links consistent.

## 3. Connect a real API

The generated repository's `fetchProfile({CancelToken? cancelToken})` returns a raw map from `/profile`. That endpoint is a placeholder. Read your actual backend contract, configure the base URL, and change the repo's endpoint as needed. Parse wire values defensively in `ProfileModel.fromJson`; the generated model contains example string `id` and `name` fields.

The BLoC feeds the view through `data$`. The generated page owns `ProfileBloc`, initiates a fetch, supports pull-to-refresh and disposes the BLoC. Keep the page/content split intact.

## 4. Verify it

```bash
flutter test test/features/profile/bloc/profile_bloc_test.dart
flutter analyze --fatal-infos
```

If the harness was installed, finish with `dart scripts/agent/verify.dart`. Adapt the generated fixtures to your real contract and add tests for any new state transitions. The showcase and example feature are starting points, not a claim that your endpoint works.

Read the [BLoC brick reference](../bricks/bloc.md), [state ownership](state.md) and [networking guide](networking.md) for lifecycle details.
