# Changelog

All notable changes to this repository are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
This is a didactic sample repository, so entries track meaningful changes to the
samples, modules and documentation rather than a published, versioned artifact.

## 2026-06-24

### Added

- **`03_extras`: `fabric_connection` import sample.** Added a second `import` block
  in [`tf_sample_cases/03_extras/import_existing.tf`](tf_sample_cases/03_extras/import_existing.tf)
  that adopts an existing `fabric_connection`, alongside the existing
  `fabric_workspace` example. Includes inline notes on the connectivity-type and
  credential-type constraints (see provider issue
  [#729](https://github.com/microsoft/terraform-provider-fabric/issues/729)).
- **`03_extras`: lakehouse read data source.** Added
  `data "fabric_lakehouse"` in [`tf_sample_cases/03_extras/retrieve_data.tf`](tf_sample_cases/03_extras/retrieve_data.tf)
  to read a single lakehouse by ID (OneLake paths, SQL endpoint) for chaining or auditing.
- **`03_extras`: OneLake data access roles read.** Added
  `data "fabric_onelake_data_access_securities"` in [`tf_sample_cases/03_extras/retrieve_data.tf`](tf_sample_cases/03_extras/retrieve_data.tf)
  to list the OneLake security (data access roles) defined on a lakehouse.

### Changed

- **Fabric provider locked at `1.11.0`.** Ran `terraform init -upgrade` across all
  three sample cases; the `microsoft/fabric` provider moved from `1.9.1` to `1.11.0`
  in every `.terraform.lock.hcl` under [`tf_sample_cases/`](tf_sample_cases). The
  `~> 1.9` constraint and the `hashicorp/azuread ~> 2.0` constraint (locked at
  `2.53.1`) are unchanged.
- **Pinned Terraform CLI bumped to `1.15.6`.** Updated
  [`.terraform-version`](.terraform-version) from `1.14.8` to match the local CLI;
  still within the `>= 1.8, < 2.0` `required_version` constraint.
- **Root `README.md` documentation.**
  - Reworked the *Provider versioning* section to describe `~> 1.9` accurately
    (`>= 1.9.0, < 2.0.0` — minor and patch upgrades allowed, major blocked) and to
    reference the `1.9.1` → `1.11.0` move and the `azuread` `2.53.1` lock.
  - Updated *Known limitations* to be observed against `1.11.0`, and reframed the
    import-support note (connection import fixed in `1.11.0`; `OAuth2` connections
    remain read-only).
  - Expanded the `03_extras` description to mention the `fabric_connection` import
    sample and the new `fabric_lakehouse` / `fabric_onelake_data_access_securities`
    data sources.
- **`03_extras/README.md` documentation.** Documented the connection import sample,
  rewrote the *Caveats* section to cover connectivity-type and credential-type
  limits, and grew the data-sources list from three to five.
- **Code comments aligned to `1.11.0`.** Updated the version references in
  [`tf_sample_cases/03_extras/retrieve_data.tf`](tf_sample_cases/03_extras/retrieve_data.tf)
  and [`tf_sample_cases/03_extras/import_existing.tf`](tf_sample_cases/03_extras/import_existing.tf).

### Fixed

- **Corrected an inaccurate provider-versioning claim** in the root
  [`README.md`](README.md): `~> 1.9` was previously described as allowing only patch
  upgrades while "preventing unintended jumps to a newer minor" — the `1.9.1` →
  `1.11.0` upgrade is a minor bump that the constraint explicitly permits.
