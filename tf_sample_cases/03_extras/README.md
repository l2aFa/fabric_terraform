# 03 — Extras

A collection of **patterns and snippets** that don't fit a single end-to-end scenario. Unlike cases 01 and 02, this folder is **not meant to be applied as-is**: it contains independent examples to copy, adapt and run on demand.

There is no `terraform.tfvars(.example)` and no `variables.tf`, since each snippet is self-contained or relies on placeholders.

## What this case illustrates

Two independent topics, both useful when integrating Terraform with an existing Fabric tenant:

1. **Adopting existing resources** — see [`import_existing.tf`](import_existing.tf).
2. **Reading existing resources** — see [`retrieve_data.tf`](retrieve_data.tf).

## 1. Importing existing resources

Use case: a Fabric resource was created outside Terraform (portal, REST API, another tool) and you want Terraform to **adopt and govern it** going forward.

The snippet in [`import_existing.tf`](import_existing.tf) uses the **declarative `import` block** introduced in Terraform 1.5, which is the approach recommended over the legacy `terraform import` CLI command:

- The import intent lives in code, so it is **versionable and reviewable** in a PR.
- It is executed as part of the normal `plan`/`apply` cycle, which means **`-target` is honored** (useful here to avoid refreshing the data sources in [`retrieve_data.tf`](retrieve_data.tf)).
- It supports `for_each` for **bulk imports**.

An `import` block needs an accompanying `resource` block — that is where Terraform writes (and later reconciles) the adopted resource's state. There are two ways to provide it: either **you write it by hand** with the attributes you want to manage, or you **let Terraform generate it from the live resource** with `-generate-config-out`. This sample ships only the `import` block on purpose, to steer you toward the second option.

[`import_existing.tf`](import_existing.tf) ships two `import` blocks: a `fabric_workspace` (used as the worked example throughout this section) and a `fabric_connection` (supported as of provider `1.11.0`, with the connectivity- and credential-type constraints described in the [Caveats](#caveats) below).

> ⚠️ **Why the `resource` block is NOT in the sample.** The `import` + hand-written `resource` pattern is convenient but risky: during the first `apply`, Terraform reconciles the live resource against whatever you wrote, so any attribute left as a placeholder (e.g. `display_name = "placeholder"`) gets **pushed to Fabric and overwrites the real value**. The workflow below avoids that by generating the `resource` block from the live attributes first.

### Recommended workflow (`plan -generate-config-out`)

This path reads the real attributes from Fabric **without** mutating anything and hands you a ready-made `resource` block to curate before the first `apply`.

```bash
# 1. Edit import_existing.tf and replace the placeholder ID in the `import`
#    block with the real workspace ID. Make sure there is NO
#    `resource "fabric_workspace" "import_existing" { ... }` block yet —
#    -generate-config-out only emits configuration for resources that are not
#    already declared in code.

# 2. Ask Terraform to generate the real configuration from the live resource.
#    This only runs a plan; nothing is written to state or to Fabric.
terraform plan "-generate-config-out=generated.tf" -target="fabric_workspace.import_existing"

# 3. Review generated.tf. Move the attributes you want to manage into
#    import_existing.tf (as a new `resource "fabric_workspace" "import_existing"`
#    block), adjust any values you actually want to change, then delete
#    generated.tf.

# 4. Plan again and confirm the diff is either empty or limited to changes you
#    explicitly want. Only then apply.
terraform plan  -target="fabric_workspace.import_existing"
terraform apply -target="fabric_workspace.import_existing"

# 5. (Optional) remove the `import` block. It becomes a no-op after the first
#    successful apply, but dropping it keeps the configuration clean.
```

> ℹ️ You cannot skip `apply` and rely on `terraform state show` alone: the resource only lands in state after a successful apply. `-generate-config-out` is the supported way to discover the real attributes without applying first.

### Alternative: hand-written `resource` block (advanced)

If you already know exactly which attributes you want to manage and what values they should hold (e.g. you are scripting a bulk import with `for_each`), you can skip the generation step and write the `resource` block yourself. In that case:

1. Add a `resource "fabric_workspace" "import_existing" { ... }` block to [`import_existing.tf`](import_existing.tf) next to the `import` block, filled in with the **real values** you want the workspace to have — not placeholders.
2. Run `terraform plan -target="fabric_workspace.import_existing"` and **read it carefully**. The plan should either show just `1 to import, 0 to change` or only `~ update` lines you explicitly want to push. If it shows attributes being cleared to `null` or rewritten to a placeholder, stop and fix the `resource` block before applying.
3. `terraform apply -target="fabric_workspace.import_existing"`.

This pattern works too, but it can silently rewrite your live resource if you forget to update an attribute — always prefer the `-generate-config-out` flow above for ad-hoc imports.

This pattern is also handy as a **diagnostic tool**: generating config for (or importing) a resource is a quick way to discover the real shape of attributes that the provider documentation does not always describe in full detail (especially for nested blocks).

> 💡 The legacy imperative form `terraform import <address> <id>` still works, but it mutates the state outside the code, does not accept `-target`, and forces a full refresh of every data source in the configuration (which is precisely what would fail here against the `fabric_connections` data source — see the caveat in section 2).

### Caveats

- Most Fabric resources support import, but coverage varies by provider version. For example, `fabric_connection` import was unreliable on provider `1.9.1` and was fixed in `1.11.0` ([#729](https://github.com/microsoft/terraform-provider-fabric/issues/729)). When import is unavailable for a given resource, fall back to data sources (next section).
- Even where import works, a successful import does **not** guarantee you can fully manage the resource afterwards. Provider-specific limits can still bite: the read path may fail to decode certain shapes, the generated `resource` block may not validate against the schema, and write-only attributes can never be reconstructed from the live resource. `fabric_connection` is a good illustration of all three — the **kind of connection matters**, and two independent limits apply:
  - **Connectivity type.** Reading/importing a connection only succeeds when its `connectivity_type` is `ShareableCloud` or `VirtualNetworkGateway`. Any other type (`PersonalCloud`, `OnPremisesGateway`, `OnPremisesGatewayPersonal`, `Automatic`, …) fails with `unexpected connectivity type: unsupported connection classification type` — the same decoder gap described in section 2, reached through the import read path.
  - **Credential type.** Once the read succeeds, `-generate-config-out` emits a `resource` block that must still validate against the resource schema. The managed resource only accepts `credential_type` values of `Anonymous`, `Basic`, `Key`, `KeyPair`, `ServicePrincipal`, `SharedAccessSignature`, `Windows`, `WindowsWithoutImpersonation`, or `WorkspaceIdentity`. A connection that authenticates with `OAuth2` (organizational account) is rejected with `Invalid Attribute Value Match ... got: "OAuth2"` and **cannot be managed as a resource** — it is read-only via the data source. Additionally, because connection credentials are **write-only** (`*_wo` attributes are never returned by the API), `-generate-config-out` cannot populate them and leaves required fields such as `connection_details.creation_method` blank; you must fill those in by hand before the first `apply`.

## 2. Reading existing resources via data sources

Use case: you want to **read** Fabric metadata without managing it — typically for chaining (feed an existing connection ID into a new resource) or for **periodic audits** (access control on connections, tenant settings drift, etc.).

[`retrieve_data.tf`](retrieve_data.tf) shows five read-only data sources:

- `data "fabric_connections"` — lists all connections visible to the caller. Useful to audit access on shared service connections.
- `data "fabric_connection"` — retrieves a single connection by ID. Included as a narrower alternative when you already know the ID you care about, and as a workaround for the `fabric_connections` limitation described below.
- `data "fabric_tenant_settings"` — exposes the current tenant settings, so you can detect changes between runs.
- `data "fabric_lakehouse"` — reads a single lakehouse by ID (within its workspace), including its OneLake paths and SQL endpoint. Handy for chaining the lakehouse properties into other resources.
- `data "fabric_onelake_data_access_securities"` — lists the OneLake **data access roles** defined on a lakehouse (OneLake security). Useful for auditing fine-grained access control on the item.

After `terraform apply`, these data sources are queryable via the state file (`terraform state show data.fabric_connections.service_connections`, etc.) or as outputs if you wire them into one.

> ℹ️ The `fabric` provider in [`providers.tf`](providers.tf) is configured with `preview = true` because `fabric_connections` and similar data sources currently live behind the preview flag.

> ⚠️ **Known limitation on `fabric_connections` (observed on provider `1.11.0`).** The data source only decodes connections whose `connectivity_type` is `ShareableCloud` or `VirtualNetworkGateway`. If the tenant contains even a single connection of any other type (`PersonalCloud`, `OnPremisesGateway`, `OnPremisesGatewayPersonal`, `Automatic`, …), the read fails with `unexpected connectivity type: unsupported connection classification type` and no filter argument is available to skip it. Workarounds: query a specific connection by ID with the singular [`fabric_connection`](https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/connection) data source, or comment out the `fabric_connections` block until the provider covers the remaining connectivity types.

## How to run

Because the two snippets are independent, you will typically exercise them separately. Start by initializing the root:

```bash
cd tf_sample_cases/03_extras
terraform init
```

> ℹ️ **About the placeholder UUIDs (`00000000-0000-0000-0000-000000000000`).** Both [`import_existing.tf`](import_existing.tf) (workspace ID on the `import` block) and [`retrieve_data.tf`](retrieve_data.tf) (connection ID on `data "fabric_connection"`) ship with the all-zero UUID as a placeholder. The reason is that the `fabric` provider validates these `id` arguments against the UUID format **at config-parse time**, which runs **before** `-target` prunes the graph. A human-readable placeholder like `<workspace-id>` would therefore make every `terraform plan`/`apply` fail with `Invalid UUID String Value`, even when the targeted address has nothing to do with the offending block. The all-zero UUID is syntactically valid, so parsing succeeds; and as long as `-target` excludes the block, the provider never calls Fabric with it. Replace each placeholder with the real ID only when you actually want to exercise that specific block.

### Exercising the import snippet

```bash
# 1. Edit import_existing.tf and set the real workspace ID in the `import`
#    block. Do NOT add a `resource` block yet.

# 2. Let Terraform generate the real configuration from the live workspace
#    (no apply, no state changes):
terraform plan "-generate-config-out=generated.tf" -target="fabric_workspace.import_existing"

# 3. Review generated.tf, copy the attributes you want to manage into a new
#    `resource "fabric_workspace" "import_existing"` block in import_existing.tf,
#    delete generated.tf, and only then apply.
terraform plan  -target="fabric_workspace.import_existing"
terraform apply -target="fabric_workspace.import_existing"

# 4. Inspect the attributes now stored in state (useful to double-check the import).
terraform state show fabric_workspace.import_existing
```

> ⚠️ Always read the plan before typing `yes`. If you hand-write the `resource` block instead of generating it, any attribute you leave as a placeholder will be pushed to Fabric on the first `apply` and **overwrite the real value**. See the "Alternative" subsection above for the caveats of the hand-written path.

> 💡 Scoping the apply with `-target` is what lets you exercise the import without refreshing the data sources in `retrieve_data.tf`. Terraform only evaluates nodes reachable from the targeted address, so unrelated data sources are pruned from the graph.

### Exercising the data sources snippet

Data sources are refreshed during `plan`/`apply`. To materialize them **without touching the import snippet**, use `-target` to scope the operation to the data blocks only. The example below uses `fabric_tenant_settings`; the same pattern applies to any other data source in [`retrieve_data.tf`](retrieve_data.tf) — just swap the address (and fill in any required arguments, such as the connection ID on `fabric_connection`, before applying).

```bash
terraform apply -target="data.fabric_tenant_settings.current_tenant_settings" -auto-approve

# Inspect the retrieved values
terraform state show data.fabric_tenant_settings.current_tenant_settings
```

You can also dump the results to disk for later processing (diffing between runs, feeding another tool, archiving an audit snapshot, …):

```powershell
# Plain-text dump of a single data source
terraform state show "data.fabric_tenant_settings.current_tenant_settings" > state_output.txt

# Full state as JSON, re-serialized with deep nesting preserved (PowerShell)
terraform show -json | ConvertFrom-Json | ConvertTo-Json -Depth 20 > state_full.json
```

> 💡 `-target` is officially described as an **exceptional tool**, not a day-to-day workflow. It fits perfectly here because the goal is to exercise a single snippet in isolation, but avoid using it as a habit in real deployments.

### Cleaning up

- If you imported a workspace you no longer want Terraform to manage, run `terraform state rm fabric_workspace.import_existing` to **abandon** the adoption without destroying the workspace itself. Prefer this over `terraform destroy` unless you really want the workspace gone.
- Data sources do not create anything, so they leave no resources behind on `destroy`. Deleting the `.terraform/`, `terraform.tfstate*`, `state_output.txt` and `state_full.json` artifacts is enough to reset the folder.
