# Release checklist

## Before

- [ ] Every check is green on the last commit of `main`.
- [ ] `swift package diagnose-api-breaking-changes <last version>` finds nothing that the changelog doesn't mention.
- [ ] Values saved by the last version still decode. Exceptions are in the changelog.
- [ ] If a district was renamed, a value saved with the old name still opens.
- [ ] [Versions and promises](VERSIONING.md) still says the right thing, also under known risks.
- [ ] The Swift examples in the README files and guides compile.
- [ ] A separate project that uses the last version compiles with the new one.
- [ ] [Compatibility](COMPATIBILITY.md) says what was really tested, with dates.
- [ ] [Data sources](DATA_SOURCES.md) lists every new rule and list, and `Scripts/update_districts.py` finds no new changes to the districts.
- [ ] [Holidays](HOLIDAYS.md#adding-a-year) has next year, if its dates are out.
- [ ] In [CHANGELOG.md](../CHANGELOG.md), "Unreleased" has become the new version and its date.
- [ ] The install line in both README files has the right version, and "from version x" notes match it.

## Release

- [ ] Create the tag and the GitHub release from `main`, with the changelog text. Never move a tag that is already out.

## After

- [ ] A new project can install the version and run an example.
- [ ] The Swift Package Index shows the version and its documentation. This can take a while.
