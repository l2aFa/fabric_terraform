# Sample for adoption of an existing Fabric resource into Terraform state,
# using the declarative `import` block (Terraform 1.5+) instead of the legacy
# `terraform import` CLI command.
#
# The recommended workflow pairs this `import` block with
# `terraform plan -generate-config-out=...` so the `resource` block is derived
# from the live resource rather than hand-written with placeholders. See
# README.md for the step-by-step instructions.
#
# IMPORTANT: do NOT add a `resource "fabric_workspace" "import_existing" { ... }`
# block here before running `-generate-config-out` — it only emits configuration
# for resources that are not already declared in code.
#
# NOTE: the placeholder ID below is the all-zero UUID, used only to satisfy the
# provider's UUID-format validator at config-parse time (which runs before
# `-target` prunes the graph). Replace it with the real workspace ID before
# running `plan`/`apply` against this resource.
#
# References:
#   - https://developer.hashicorp.com/terraform/language/import
#   - https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/workspace#required
#   - https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/connection#nestedatt--credential_details

# See README.md for the full workflow (edit ID → generate config → curate → apply).
import {
  to = fabric_workspace.import_existing
  id = "00000000-0000-0000-0000-000000000000" # Replace with the real workspace ID before running plan
}

# Importing a connection IS supported as of provider 1.11.0 (it was unreliable on
# 1.9.1; see provider issue #729). Two caveats still apply, both covered in README.md:
#   1. connectivity_type must be `ShareableCloud` or `VirtualNetworkGateway`, otherwise
#      the read fails with "unsupported connection classification type".
#   2. The connection's credential_type must be one of the values the managed resource
#      accepts (Anonymous, Basic, Key, KeyPair, ServicePrincipal, SharedAccessSignature,
#      Windows, WindowsWithoutImpersonation, WorkspaceIdentity). OAuth2 connections are
#      read-only (use the data source) and cannot be imported/managed. Because credentials
#      are write-only, generated config also leaves required fields like
#      connection_details.creation_method blank — fill them in before the first apply.
import {
  to = fabric_connection.import_existing
  id = "00000000-0000-0000-0000-000000000000" # Replace with the real connection ID before running plan
}
