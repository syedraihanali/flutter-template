# Animations

Everything here is drawn by Flutter, without a package, and stands still when the user wants less motion.

| Widget | For |
|---|---|
| `Entrance(index: i, child: ...)` | something appears: fades and slides in, items of a list one after the other |
| `FadeSwitch(child: ...)` | one content replaces another. Give each its own `key` |
| `ExpandArea(isOpen: ..., child: ...)` | details open and close |
| `PressScale(onTap: ..., child: ...)` | a card or picture reacts to the finger |
| `Shake(trigger: attempts, child: ...)` | a wrong code |
| `CountUp(value: 120, from: 0)` | a number that counts |
| `ProgressRing`, `ProgressBar` | progress |
| `Skeleton`, `SkeletonList` | gray shapes while something loads |
| `Pulse`, `RippleRings`, `TypingDots` | live, ringing, typing |
| `LoopBuilder` | your own endless animation |
| `Confetti()` | a reward, in a `Stack` above the page |

See them all under **Settings > Showcase**.

## One rhythm

Take times and curves from `Motion`, so the app moves in one rhythm:

```dart
AnimatedContainer(duration: Motion.medium, curve: Motion.enter, ...)
```

`fast` for what reacts to a finger, `medium` for what appears or moves, `slow` for celebrations.

`Haptics.tick()` when a value changes, `tap()` when something was done, `success()` and `error()` for the result.

## Pages

`appRoute(..., transition: AppTransition.slideUp)`, see [Pages](routing.md). Leave `platform` for normal pages, so "swipe back" works as people know it.

A picture that flies to the next page: `Hero(tag: 'product-$id', child: ...)` on both.

## Rules that keep it fast and pleasant

- Animate because it explains something: where a page came from, that a tap worked. Not because it looks nice.
- Under 300 ms for everything the user waits for.
- In your own animation ask `context.prefersLessMotion` and then skip it.
- `Transform` and `Opacity` widgets with an animation (`FadeTransition`, `ScaleTransition`) are cheap. Changing sizes in a long list is not.

## Lottie and Rive

Not included, because most apps do not need them. For animations from a designer: `flutter pub add lottie`, files into `assets/lottie/`, and add the folder to `pubspec.yaml`.
