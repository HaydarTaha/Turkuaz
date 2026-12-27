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
- [ ] [Law 2429](https://www.mevzuat.gov.tr/MevzuatMetin/1.5.2429.pdf) still has the same holidays. Bills in parliament want to add 21 March (Nevruz), and it could already count in 2027. Read the law on the day of the release. On 28 December 2026 it didn't have it.
- [ ] In [CHANGELOG.md](../CHANGELOG.md), "Unreleased" has become the new version and its date.
- [ ] The install line in both README files has the right version, and "from version x" notes match it.

## Release

- [ ] Create the tag and the GitHub release from `main`, with the changelog text. Never move a tag that is already out.

## Release candidates

The list above applies, with these differences:

- [ ] The tag has a hyphen and a number, such as `1.1.0-rc.1`. If something has to be fixed, the next one is `1.1.0-rc.2`.
- [ ] The install line in both README files stays at the last normal version. Add a part about trying it early that names the candidate.
- [ ] On GitHub, the release is marked as a prerelease and not as "Latest": `gh release create 1.1.0-rc.1 --prerelease --latest=false`. Check that the last normal version still is.
- [ ] A new project can install it with `exact:`, and a project with `from:` and the last normal version doesn't get it.
- [ ] Every page that names the candidate to try has the new number: both README files, [Versions and promises](VERSIONING.md#release-candidates), [Moving to a newer version](MIGRATION.md), the [FAQ](FAQ.md) and the feedback form.

Before the final version:

- [ ] Everything that people reported about the candidate has an answer. If the code has to change, make another candidate first.
- [ ] `git diff 1.1.0-rc.1 -- Sources Package.swift`, with the last candidate's number, shows only comments and guides.
- [ ] The part about trying it early is gone, and no page names the candidate as the one to try.

## After

- [ ] A new project can install the version and run an example.
- [ ] The Swift Package Index shows the version and its documentation. This can take a while.
