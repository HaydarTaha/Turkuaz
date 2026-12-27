# Compatibility

What was really checked, and how. Building isn't the same as working, so the two are kept apart. Last updated on 27 December 2026.

- **Tested:** the whole test suite ran there and passed.
- **Only built:** it compiles, but nobody ran it there.
- **Not checked:** neither.

## Platforms

| Platform | Status | How |
| --- | --- | --- |
| macOS | Tested | CI on every pull request with Xcode 26.6, and by hand on macOS 27.3 with Xcode 27.3 |
| Linux | Tested | CI on every pull request, with Swift 6.0 and 6.4 |
| iOS | Tested in a simulator | CI on every pull request, with iOS 26.5 on 27 December 2026. By hand with iOS 27.3 on the same day. |
| iPhone | Tested | By hand on an iPhone 16 Pro with iOS 27.2.1 on 27 December 2026, with version 1.0.0-rc.3 |
| iPad and other devices | Only built | Nobody has run the tests on one. |
| tvOS, watchOS, visionOS, Mac Catalyst | Only built | By hand on 27 December 2026 with Xcode 27.3, for simulators and devices |
| Android, Wasm | Only built, an old version | [Swift Package Index](https://swiftpackageindex.com/HaydarTaha/Turkuaz/builds) built 0.1.2. We haven't tried a newer version. |
| Windows | Not checked | |

## Oldest versions

`Package.swift` asks for iOS 15, macOS 12, tvOS 15, watchOS 8 and visionOS 1. The compiler checks that the code only uses what those versions have. Nobody has run it on versions that old.

## Swift versions

| Swift | Status | How |
| --- | --- | --- |
| 6.4 | Tested | macOS by hand with Xcode 27.3, Linux in CI |
| 6.3 | Tested on macOS and in an iOS simulator | CI, with the Xcode that GitHub's runner has. On 27 December 2026 that was Xcode 26.6. |
| 6.2 | Only built, an old version | Swift Package Index built 0.1.2. |
| 6.1 | Not checked | |
| 6.0 | Tested on Linux | CI. This is the oldest version `Package.swift` allows. Xcode 16 itself wasn't tried. |

Your own code can use the Swift 5 language mode. We tried that in a library.

## Projects that use it

Tried on 27 December 2026 with Xcode 27.3. The first three were new projects outside this repository that downloaded the version from GitHub. We wrote all of them ourselves.

| Project | Version | Result |
| --- | --- | --- |
| A Swift package for a command line app on macOS | 0.6.0 | Built and run |
| A library that depends on Turkuaz, in the Swift 5 language mode, and an app that uses both | 0.6.0, 0.7.0, 0.8.0, 0.8.1, 0.9.0 | Built and run. Both got the same copy of Turkuaz. |
| An Xcode project for an iOS app, the example app with the package link changed to GitHub | 0.6.0, 0.7.0, 0.8.0, 0.8.1, 0.9.0 | Built. All but 0.6.0 were also run in a simulator with iOS 27.3. |
| The example app, with the code from this repository | 0.7.0, 0.8.0, 0.8.1, 0.9.0, 0.9.1 | Built and run in a simulator with iOS 27.3 |

CocoaPods and Carthage aren't supported.

## Size and speed

Measured on 27 December 2026 on a Mac with Apple silicon, in a release build with Swift 6.4.

- Turkuaz adds about 200 KB to a small command line app. The size is the same whether you use one type or all of them.
- The first search for a district takes about a millisecond, because it builds an index. The first use of every other type took less than that.
- Checking 10,000 IBANs took 25 milliseconds.

This is one computer, so expect other numbers on your device.

## Stored values

Every type is encoded as its `rawValue`: a plain string, or the plate code for `Province`. `District` is an object with `province` and `name`, `TurkishAddress` is an object with its parts, `TurkishMoney` is a whole number of kuruş, and `TurkishDate` is text such as `2026-10-29`. Changing that would break data that apps have already saved, so it counts as a breaking change. The tests read JSON that version 0.2.1 wrote, and check that it's written the same way.

## Before 1.0

The version is still 0.x. Breaking changes are avoided, and if one is needed it goes into a new minor version with a note in the release. [Versions and promises](VERSIONING.md) has the rules and the known risks.
