# Contributing

Bug reports and corrections are welcome, in English or Turkish. For anything bigger than a fix, please open an issue first, so we can agree on it before you spend time on it.

**Never post real personal data**, such as someone's identity number, IBAN, phone number, plate or address. Use made up values, like the ones in the tests.

## Tell us how it went

If you tried Turkuaz in a project, [this form](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml) asks which version, platform and types you used, and what was unclear. It helps just as much to hear that everything worked. For a value that gives a wrong result, use the [form for a wrong result](https://github.com/HaydarTaha/Turkuaz/issues/new?template=wrong_result.yml).

## Make a change

1. Run `swift test`. It needs Swift 6.0 or later and nothing else.
2. Write a test that fails without your change.
3. If you change what a type accepts, update its guide in `Sources/Turkuaz/Turkuaz.docc` and add a line under "Unreleased" in [CHANGELOG.md](CHANGELOG.md).
4. Open a pull request against `main`. The tests run on macOS and Linux.

## Rules and data

Every rule and list needs a source, best of all an official one. Add it to [Data sources](Docs/DATA_SOURCES.md) with its date, and say whether it can be copied. Data without a clear licence can't go in, even if it's public.

## What stays the same

- No dependencies, no network access and no tracking.
- Existing code keeps compiling, and values that apps have saved stay readable. If a wrong rule has to be fixed, the changelog says which values are affected.
- [Versions and promises](Docs/VERSIONING.md) says which change goes into which version.
- Error messages never contain the value that was checked.
