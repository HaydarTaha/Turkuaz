# Compatibility

What was really checked, and how. Building isn't the same as working, so the two are kept apart. Last updated on 27 December 2026.

- **Tested:** the whole test suite ran there and passed.
- **Only built:** it compiles, but nobody ran it there.
- **Not checked:** neither.

## Platforms

| Platform | Status | How |
| --- | --- | --- |
| macOS | Tested | CI on every pull request, and by hand on macOS 27.3 |
| Linux | Tested | CI on every pull request, with Swift 6.0 and 6.4 |
| iOS | Tested in a simulator | CI on every pull request, with iOS 26.5 on 27 December 2026. By hand with iOS 27.3 on the same day. |
| tvOS, watchOS, visionOS | Only built | [Swift Package Index](https://swiftpackageindex.com/HaydarTaha/Turkuaz/builds) |
| Android, Wasm | Only built | Swift Package Index |
| Windows | Not checked | |

## Oldest versions

`Package.swift` asks for iOS 15, macOS 12, tvOS 15, watchOS 8 and visionOS 1. The compiler checks that the code only uses what those versions have. Nobody has run it on versions that old.

## Swift versions

| Swift | Status | How |
| --- | --- | --- |
| 6.4 | Tested | macOS by hand with Xcode 27.3, Linux in CI |
| 6.3, 6.2 | Only built | Swift Package Index. CI on macOS tests with the Xcode that GitHub's runner has. |
| 6.1 | Not checked | |
| 6.0 | Tested on Linux | CI. This is the oldest version `Package.swift` allows. Xcode 16 itself wasn't tried. |

## Stored values

Every type is encoded as its `rawValue`: a plain string, or the plate code for `Province`. `District` is an object with `province` and `name`, `TurkishAddress` is an object with its parts, `TurkishMoney` is a whole number of kuruş, and `TurkishDate` is text such as `2026-10-29`. Changing that would break data that apps have already saved, so it counts as a breaking change. The tests read JSON that version 0.2.1 wrote, and check that it's written the same way.

## Before 1.0

The version is still 0.x. Breaking changes are avoided, and if one is needed it goes into a new minor version with a note in the release.
