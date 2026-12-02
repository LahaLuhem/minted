## [1.2.1] - 2026-12-02
### Added
- `PhoneNumber.formatted`, the whole number ready to show as is: `+33 6 55 57 05 76`
- `PhoneNumber.formattedNationalNumber`, the national number without its trunk prefix

### Deprecated
- `PhoneNumber.formatNational`, use `formattedNationalNumber` instead

### Fixed
- `PhoneNumber.formatNational` leaves off the trunk prefix again, as documented

## [1.2.0] - 2026-11-23
### Changed
- Require Dart 3.14

### Fixed
- Digit-less phone input is invalid

## [1.1.0] - 2026-09-21
### Added
- Constants move to per-type namespaces, and Date gets modelled parts

### Changed
- Rename the network invalid-character failures
- Give the value types named constants, under a stated rule

## [1.0.2] - 2026-08-18
### Changed
- minted\_constraints: the primitives move out of core, plus Char / Letter / Alphanumeric

## [1.0.1] - 2026-08-17
### Changed
- README is a proper landing page now: badges, install, the type table with its standards, and a runnable taste

## [1.0.0] - 2026-08-17
### Added
- \[#60\] First release, split out of `minted` 2.x: Email and PhoneNumber

[1.2.1]: https://github.com/LahaLuhem/minted/compare/minted_contact-1.2.0...minted_contact-1.2.1
[1.2.0]: https://github.com/LahaLuhem/minted/compare/minted_contact-1.1.0...minted_contact-1.2.0
[1.1.0]: https://github.com/LahaLuhem/minted/compare/minted_contact-1.0.2...minted_contact-1.1.0
[1.0.2]: https://github.com/LahaLuhem/minted/compare/minted_contact-1.0.1...minted_contact-1.0.2
[1.0.1]: https://github.com/LahaLuhem/minted/compare/minted_contact-1.0.0...minted_contact-1.0.1
[1.0.0]: https://github.com/LahaLuhem/minted/releases/tag/minted_contact-1.0.0
