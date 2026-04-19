# Input integrity checks for sample case 02_distributed_ftw.
# These checks fail fast when workspace/lakehouse keys provided by variables
# do not exist in workspace_list/lakehouse_list, and when access-control layers
# are not defined in workspace_list.

check "warehouse_workspace_exists" {
    assert {
        condition     = contains(local.workspace_keys, var.warehouse_workspace)
        error_message = "Value '${var.warehouse_workspace}' for variable warehouse_workspace was not found in workspace_list. Valid workspace_list keys: ${local.workspace_available_values}."
    }
}

check "shortcut_workspace_exists" {
    assert {
        condition     = contains(local.workspace_keys, var.shortcut_workspace)
        error_message = "Value '${var.shortcut_workspace}' for variable shortcut_workspace was not found in workspace_list. Valid workspace_list keys: ${local.workspace_available_values}."
    }
}

check "shortcut_target_workspace_exists" {
    assert {
        condition     = contains(local.workspace_keys, var.shortcut_target_workspace)
        error_message = "Value '${var.shortcut_target_workspace}' for variable shortcut_target_workspace was not found in workspace_list. Valid workspace_list keys: ${local.workspace_available_values}."
    }
}

check "shortcut_item_exists" {
    assert {
        condition     = contains(local.lakehouse_keys, var.shortcut_item)
        error_message = "Value '${var.shortcut_item}' for variable shortcut_item was not found in lakehouse_list. Valid lakehouse_list keys: ${local.lakehouse_available_values}."
    }
}

check "shortcut_target_item_exists" {
    assert {
        condition     = contains(local.lakehouse_keys, var.shortcut_target_item)
        error_message = "Value '${var.shortcut_target_item}' for variable shortcut_target_item was not found in lakehouse_list. Valid lakehouse_list keys: ${local.lakehouse_available_values}."
    }
}

check "spark_pool_workspace_exists" {
    assert {
        condition     = contains(local.workspace_keys, var.spark_pool_workspace)
        error_message = "Value '${var.spark_pool_workspace}' for variable spark_pool_workspace was not found in workspace_list. Valid workspace_list keys: ${local.workspace_available_values}."
    }
}

check "workspace_access_control_layers_exist" {
    assert {
        condition     = length(local.workspace_access_unknown_layers) == 0
        error_message = "Unknown workspace_access_control layer keys: ${join(", ", local.workspace_access_unknown_layers)}. Valid workspace_list keys: ${local.workspace_available_values}."
    }
}