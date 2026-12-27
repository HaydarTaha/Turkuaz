# Security

## Report a problem

Please don't open a public issue. Use [GitHub's private form](https://github.com/HaydarTaha/Turkuaz/security/advisories/new) instead. Only the maintainer can see it. You can write in English or Turkish.

Never include real personal data, such as someone's identity number or IBAN. A made up value is enough.

Things worth reporting privately:

- A value that crashes or freezes an app, especially one that can come from a server or a form.
- A whole identity number, tax number, IBAN or phone number showing up in an error message, or when a `TCKN`, `VKN`, `TurkishIBAN` or `PhoneNumber` is printed.

A valid value that is rejected, or an invalid one that is accepted, can be a normal issue.

## Supported versions

Fixes go into a new version, and only the latest version gets them.

## What a valid value means

It is well formed, and nothing more. Turkuaz can't tell whether a person, company, account or vehicle exists, so don't use it to prove who someone is.
