# Fabric Terraform

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.8%2C%3C2.0-7B42BC?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform/downloads)
[![Microsoft Fabric Provider](https://img.shields.io/badge/microsoft%2Ffabric-~%3E%201.9-0078D4?logo=microsoft&logoColor=white)](https://registry.terraform.io/providers/microsoft/fabric/latest)
[![AzureAD Provider](https://img.shields.io/badge/hashicorp%2Fazuread-~%3E%202.0-0078D4?logo=microsoftazure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azuread/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A didactic example repository showing how to provision and manage **Microsoft Fabric** resources with **Terraform**.

It is designed as an entry point for newcomers that want to clone the repo and start experimenting with the `microsoft/fabric` provider on their own tenant.

I hope you find it useful. Remember to shut down your capacity!


> ⚠️ This is **sample code for learning purposes**, not a production-ready blueprint. Remote backends, secret management, CI/CD and policy enforcement are intentionally out of scope for the moment.

---

## Table of contents

- [What to expect](#what-to-expect)
- [Repository structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Getting started](#getting-started)
- [Sample cases](#sample-cases)
- [Reusable modules](#reusable-modules)
- [Conventions](#conventions)
- [Provider versioning](#provider-versioning)
- [Known limitations](#known-limitations)
- [References](#references)

---

## What to expect

This repository is a curated set of small examples rather than a single end-to-end solution. Each sample is short on purpose so you can read it top-to-bottom, run it, and adapt it. 

Across the cases and modules you will find:

- A clear separation between **reusable child modules** (`tf_modules/`) and **executable root modules** (`tf_sample_cases/`).
- Two contrasting Fabric layouts: a **monolithic** workspace and a **distributed medallion** architecture.
- Samples that combine the `microsoft/fabric` and `hashicorp/azuread` providers to drive **workspace role assignments** from Entra ID groups.
- A worked example of **OneLake shortcuts** across workspaces, including the preview-feature handling and the schema-enabled lakehouse behavior.
- Snippets for **adopting existing Fabric resources** into Terraform state via the declarative `import` block (with `plan -generate-config-out` to discover the real attributes safely), and for **reading existing resources** through data sources (auditing connections, tenant settings, lakehouse metadata, OneLake data access roles, …).
- Idiomatic Terraform patterns sprinkled throughout the samples: `for_each`, `flatten`, `check` blocks, input validation, locals.

## Repository structure

```text
.
├── tf_modules/          # Reusable child modules (no lockfiles, no state)
│   ├── fabric_workspace/
│   ├── fabric_lakehouse/
│   ├── fabric_warehouse/
│   └── fabric_shortcut/
└── tf_sample_cases/     # Executable root modules (own their own state and lockfile)
    ├── 01_one_for_all/
    ├── 02_distributed_ftw/
    └── 03_extras/
```

The two top-level folders play different roles:

- **`tf_modules/`** — Reusable building blocks. Each module wraps a single Fabric resource with a small, opinionated interface. They declare provider version constraints but are never executed directly.
- **`tf_sample_cases/`** — Self-contained, runnable scenarios. Each case has its own `providers.tf`, `variables.tf`, `terraform.tfvars.example` (where applicable), and lockfile.

## Prerequisites

### Tooling

- **Terraform CLI** `>= 1.8, < 2.0`. Install from the [official downloads page](https://developer.hashicorp.com/terraform/install) (on Windows you can also use `winget install HashiCorp.Terraform` or `choco install terraform`). Verify with:

  ```bash
  terraform -version
  ```

  The repo ships a [`.terraform-version`](.terraform-version) file; if you use [`tfenv`](https://github.com/tfutils/tfenv) or [`tenv`](https://github.com/tofuutils/tenv) the right Terraform version will be selected automatically.

- **Azure CLI** for authenticating against your Microsoft Fabric tenant. Install from the [Microsoft Learn guide](https://learn.microsoft.com/cli/azure/install-azure-cli) (on Windows you can also use `winget install Microsoft.AzureCLI`). Verify and sign in with:

  ```bash
  az version
  az login          # opens a browser to sign in against the target tenant
  az account show
  ```

  The `microsoft/fabric` provider supports several authentication modes (Azure CLI, Service Principal, Managed Identity). The simplest for local experimentation is `az login` against the same tenant that owns the Fabric capacity. See the [provider authentication docs](https://registry.terraform.io/providers/microsoft/fabric/latest/docs#using-azure-cli-default) for the full list.

### Fabric & Entra ID

- A **Microsoft Fabric tenant** with an available **capacity** (you will need its `capacity_id`).
- For the [`02_distributed_ftw`](tf_sample_cases/02_distributed_ftw) case: existing **Entra ID groups** to be assigned to the workspaces, plus permissions to read them with the `azuread` provider.

## Getting started

The general flow for any executable case is:

```bash
cd tf_sample_cases/<case_folder>

# 1. Prepare your variables (cases 01 and 02 ship a template)
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars with your capacity_id, names, groups, etc.

# 2. Initialize providers and modules
terraform init

# 3. (Optional) format and validate before planning
terraform fmt -recursive      # run from the repo root to cover modules and cases
terraform validate            # requires terraform init in the current case

# 4. Review the plan
terraform plan

# 5. Apply
terraform apply

# 6. Tear down when finished
terraform destroy
```

> 💡 `terraform.tfvars` files are git-ignored on purpose so you can keep your tenant-specific values local. Only the `*.tfvars.example` templates are committed.

## Sample cases

| Case | Pattern | Highlights |
|------|---------|------------|
| [`01_one_for_all`](tf_sample_cases/01_one_for_all) | **Monolithic** | Single workspace hosting all lakehouses. No access control. Minimal surface to understand the basics of `for_each` and module composition. |
| [`02_distributed_ftw`](tf_sample_cases/02_distributed_ftw) | **Distributed medallion** | One workspace per medallion layer (bronze / silver / gold), one lakehouse per layer, an additional warehouse on `gold`, a OneLake **shortcut** between silver and gold, a Spark custom pool, and **workspace role assignments** driven by Entra ID groups (via the `azuread` provider). Includes input `check` blocks for fail-fast validation. |
| [`03_extras`](tf_sample_cases/03_extras) | **Patterns & snippets** | Two independent examples: adopting existing Fabric resources into Terraform state via the declarative `import` block (paired with `plan -generate-config-out` so the `resource` block is generated from the live attributes, not hand-written with placeholders; samples a `fabric_workspace` and a `fabric_connection`), and reading existing resources via **data sources** (`fabric_connections`, `fabric_connection`, `fabric_tenant_settings`, `fabric_lakehouse`, `fabric_onelake_data_access_securities`) for auditing or chaining purposes. |

### Architecture at a glance

The two main cases contrast a monolithic layout with a distributed medallion one. Click a diagram to jump to the corresponding case.

| [`01_one_for_all`](tf_sample_cases/01_one_for_all) | [`02_distributed_ftw`](tf_sample_cases/02_distributed_ftw) |
|:---:|:---:|
| [<img src="docs/diagrams/01_one_for_all_diagram.svg" alt="Case 01 architecture" width="420">](tf_sample_cases/01_one_for_all) | [<img src="docs/diagrams/02_distributed_ftw_diagram.svg" alt="Case 02 architecture" width="420">](tf_sample_cases/02_distributed_ftw) |

A couple of notes worth highlighting from the sample cases:

- The `fabric_shortcut` resource is currently in **preview**, so the `fabric` provider must be configured with `preview = true`. Both cases 02 and 03 enable it (case 03 needs it for `fabric_connections`).
- When a shortcut is created inside a **schema-enabled lakehouse**, the shortcut name acts as the **schema** under which the shortcut appears.

## Reusable modules

| Module | Wraps | Notes |
|--------|-------|-------|
| [`fabric_workspace`](tf_modules/fabric_workspace) | `fabric_workspace` | Exposes the workspace ID as an output. |
| [`fabric_lakehouse`](tf_modules/fabric_lakehouse) | `fabric_lakehouse` | Supports `schema_enabled`. Exposes the lakehouse ID. |
| [`fabric_warehouse`](tf_modules/fabric_warehouse) | `fabric_warehouse` | No `outputs.tf` — kept on purpose to illustrate that modules can omit outputs when callers do not need them. |
| [`fabric_shortcut`](tf_modules/fabric_shortcut) | `fabric_shortcut` (OneLake target) | Preview resource. The internal resource is named `onelake` instead of `this` to make the target type explicit. |

## Conventions

- **File naming.** Each root and child module follows the standard Terraform layout (`main.tf`, `variables.tf`, `outputs.tf`, `providers.tf`). Cross-cutting concerns are split into dedicated files when it adds clarity (`locals.tf`, `validations.tf`).
- **Resource naming inside modules.** The primary resource of a single-resource module is named `this`, following the common Terraform community convention. Modules deviate from it only when there is a meaningful reason (e.g. `fabric_shortcut.onelake` to make the target type explicit).
- **Variables.** Maps keyed by a logical name (e.g. `bronze`, `silver`, `gold`) are preferred over positional lists, so cross-references between workspaces, lakehouses and access-control entries stay readable.
- **Defensive inputs.** Cross-variable consistency is enforced with `check` blocks (see [`tf_sample_cases/02_distributed_ftw/validations.tf`](tf_sample_cases/02_distributed_ftw/validations.tf)) so that misconfigured `tfvars` fail fast with a clear message.

## Provider versioning

This repository uses the recommended Terraform approach for provider versioning:

- Declare the provider source and a compatible version range in `required_providers`.
- Keep provider configuration in a root-level `providers.tf` file.
- Commit the `.terraform.lock.hcl` file in each root module or executable sample.

For the Microsoft Fabric provider, the configuration uses `~> 1.9` instead of an exact pin such as `1.11.0`. With a two-segment constraint, `~> 1.9` is equivalent to `>= 1.9.0, < 2.0.0`: it allows compatible **minor and patch** upgrades within the `1.x` line while preventing an unintended jump to a new major line (`2.0`). The samples were originally locked on `1.9.1` and later moved to `1.11.0` with `terraform init -upgrade` — a minor bump the constraint permits. The `hashicorp/azuread` provider follows the same approach with `~> 2.0` (currently resolved to `2.53.1`).

The exact provider version selected for each sample is recorded in its `.terraform.lock.hcl` after running `terraform init`. This keeps executions reproducible without forcing manual updates in the Terraform code every time a patch or minor release is published; moving to a newer allowed version is an explicit `terraform init -upgrade`.

In this repository, lockfiles are committed for executable roots under `tf_sample_cases/`. Reusable child modules under `tf_modules/` declare version constraints, but they do not own lockfiles because Terraform resolves and locks providers from the root module that is being executed.

## Known limitations

> ⚠️ Notes below were observed against `microsoft/fabric` provider version `1.11.0`.

- **No remote backend.** State is kept locally to keep the samples self-contained. For any real environment you should configure a remote backend (Azure Storage, Terraform Cloud, etc.) with state locking.
- **Preview resources.** `fabric_shortcut` and some data sources require `preview = true` on the `fabric` provider. The preview surface may change between provider versions.
- **Import support is uneven.** Not every Fabric resource supports import, and coverage varies by provider version — `fabric_connection` import was unreliable on `1.9.1` and was fixed in `1.11.0` ([#729](https://github.com/microsoft/terraform-provider-fabric/issues/729)). Even where import works, the read path or the generated config can still fail for certain shapes (e.g. `OAuth2` connections are read-only). Use data sources when import is not available — see [`03_extras`](tf_sample_cases/03_extras).
- **`fabric_connections` data source is partial.** It only decodes connections with `connectivity_type` `ShareableCloud` or `VirtualNetworkGateway`; if the tenant contains any other kind (`PersonalCloud`, `OnPremisesGateway`, `OnPremisesGatewayPersonal`, `Automatic`, …) the read fails with `unsupported connection classification type`. There is no filter argument, so fall back to the singular `fabric_connection` data source by ID. See the note in [`03_extras`](tf_sample_cases/03_extras).
- **Hardcoded demonstration values.** A few attributes (e.g. the Spark custom pool sizing in case 02) are hardcoded for didactic clarity rather than parameterized.
- **Trial capacity.** The provider documentation states that trial capacities are not supported. In practice, you can still reference an existing trial capacity ID when assigning a workspace; only provisioning new resources against it is rejected.
- **Capacity costs.** Running the samples against a paid Fabric capacity incurs costs while the capacity is active. After `terraform destroy`, remember to **pause or delete the capacity itself** from the Azure portal if you no longer need it — `terraform destroy` only removes the resources managed in the state, not the underlying capacity.

## References

- [AzureAD provider on the Terraform Registry](https://registry.terraform.io/providers/hashicorp/azuread/latest)
- [Getting started with the Terraform Provider for Microsoft Fabric](https://registry.terraform.io/providers/microsoft/fabric/latest/docs/guides/getting_started)
- [Microsoft Fabric provider on the Terraform Registry](https://registry.terraform.io/providers/microsoft/fabric/latest)
- [Terraform language reference](https://developer.hashicorp.com/terraform/language)
