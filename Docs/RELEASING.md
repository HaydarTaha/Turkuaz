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
- [ ] [Law 2429](https://www.mevzuat.gov.tr/MevzuatMetin/1.5.2429.pdf) still has the same holidays. Bills in parliament want to add 21 March (Nevruz), and it could already count in 2027. On 27 December 2026 the law didn't have it.
- [ ] In [CHANGELOG.md](../CHANGELOG.md), "Unreleased" has become the new version and its date.
- [ ] The install line in both README files has the right version, and "from version x" notes match it.

## Release

- [ ] Create the tag and the GitHub release from `main`, with the changelog text. Never move a tag that is already out.

## Release candidates

The list above applies, with these differences:

- [ ] The tag has a hyphen and a number, such as `1.0.0-rc.2`. If something has to be fixed, the next one is `1.0.0-rc.3`.
- [ ] The install line in both README files stays at the last normal version. Only the part about trying it early names the candidate.
- [ ] On GitHub, the release is marked as a prerelease and not as "Latest": `gh release create 1.0.0-rc.2 --prerelease --latest=false`. Check that the last normal version still is.
- [ ] A new project can install it with `exact:`, and a project with `from:` and the last normal version doesn't get it.
- [ ] Every page that names the candidate to try has the new number: both README files, [Versions and promises](VERSIONING.md#release-candidates), [Moving to a newer version](MIGRATION.md), the [FAQ](FAQ.md) and the feedback form.

## From the last candidate to 1.0.0

The first list applies here too. On top of that:

**Before anything else**

- [ ] The maintainer has decided on 1.0.0, and accepts the scope and the [known risks](VERSIONING.md#known-risks).
- [ ] Everything that people reported about the candidate has an answer. If the code has to change, make another candidate first.
- [ ] `git diff 1.0.0-rc.2 -- Sources Package.swift` shows only comments and guides. Use the last candidate's number.
- [ ] On the day of the release, law 2429 was read again. If it has a new holiday, the calendar needs it first, and that is a change of code.

**Turn the plan into facts**

- [ ] [CHANGELOG.md](../CHANGELOG.md): the section for 1.0.0 says what 1.0 promises, not what it will promise. The first lines of the page no longer explain the rules before 1.0.
- [ ] [Versions and promises](VERSIONING.md): the column "Now, before 1.0" is gone, and so are "a promise that starts with version 1.0.0" and "Before 1.0" at `ValidationError`. "Release candidates" says that there is none to try. The known risks have a new date.
- [ ] The comment in `ValidationError.swift` and the guide `ValidationErrors.md` no longer say that a version before 1.0 may add cases.
- [ ] [Compatibility](COMPATIBILITY.md): the part "Before 1.0" is gone, and the dates and versions are new.
- [ ] [Moving to a newer version](MIGRATION.md) has a part for 1.0.0, also for people who use a candidate. The text about versions that start with 0 still fits.
- [ ] The [FAQ](FAQ.md) and the feedback form name 1.0.0.

**Install lines**

- [ ] Both README files and [Moving to a newer version](MIGRATION.md) say `from: "1.0.0"`, and the part about trying 1.0 early is gone.
- [ ] The first lines of the release notes say that `from: "0.8.1"` doesn't get 1.0.0, and neither does `exact:` with a candidate. People have to change the line themselves. An app can only do that after every library that uses Turkuaz has done it.

**Release**

- [ ] On GitHub, 1.0.0 is a normal release and "Latest".
- [ ] A new project can install it with `from: "1.0.0"`, and one with `from: "0.8.1"` still builds with 0.8.x.

## After

- [ ] A new project can install the version and run an example.
- [ ] The Swift Package Index shows the version and its documentation. This can take a while.
