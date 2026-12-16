## [Unreleased]

## [0.3.3] - 2025-12-16

### Added

- `Kubik::ClearBlankFriendlyIdSlug`, included automatically with `Kubik::Publishable`, so blank ActiveAdmin slug params do not violate unique indexes before FriendlyId generates a slug.

## [0.3.2] - 2026-11-04

### Added

- `Kubik::HtmlValidator` facade with optional Validator.nu (`Kubik::VnuValidator`) when `VNU_JAR_PATH` or `VNU_VALIDATOR_URL` is configured; falls back to HTML lint.
- HTML quality configuration: `html_validator_enabled`, JAR path, remote URL, and Java command overrides.

### Changed

- HTML quality admin panel layout and status copy; per-model enablement via checkable concern.
- Background jobs batch and retry behaviour for post-publish checks.

## [0.3.1] - 2026-10-01

- HTML validations update; quality checks after publish.

## [0.3.0]

- HTML quality checks and admin panel (initial release).
