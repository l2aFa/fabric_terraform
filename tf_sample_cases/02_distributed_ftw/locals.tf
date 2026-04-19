locals {
    # List of lakehouse keys defined in lakehouse_list.
    # Used to validate shortcut source/target item references.
    lakehouse_keys = keys(var.lakehouse_list)

    # Comma-separated list of valid lakehouse keys for validation error messages.
    lakehouse_available_values = join(", ", local.lakehouse_keys)

    # List of workspace keys defined in workspace_list.
    # Used to validate warehouse, shortcut, and spark pool workspace references.
    workspace_keys = keys(var.workspace_list)

    # Comma-separated list of valid workspace keys for validation error messages.
    workspace_available_values = join(", ", local.workspace_keys)

    # Workspace layers present in workspace_access_control but missing in workspace_list.
    # Must be empty; otherwise role assignment would later fail with invalid workspace key lookups.
    workspace_access_unknown_layers = tolist(
        setsubtract(
        toset(keys(var.workspace_access_control)),
        toset(local.workspace_keys)
        )
    )
}