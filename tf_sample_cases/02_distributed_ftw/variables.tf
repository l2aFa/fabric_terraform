variable "capacity_id" {
  description = "ID of the Fabric capacity where the workspace will be assigned"
  type        = string
}

variable "workspace_list" {
  description = "Map with the configuration of the workspaces to create"
  type = map(object({
    workspace_name = string
    workspace_desc = string
  }))
}

variable "lakehouse_list" {
  description = "Map with the configuration of the lakehouse artifacts to create"
  type = map(object({
    artifact_name  = string
    artifact_desc  = string
    schema_enabled = bool
  }))
}

variable "warehouse_name" {
  description = "Name of the warehouse to create in gold workspace"
  type        = string
}

variable "warehouse_desc" {
  description = "Description of the warehouse to create in gold workspace"
  type        = string
}

variable "warehouse_workspace" {
  type        = string
  description = "Key value of the workspace where the warehouse will be created, as defined in workspace_list variable"
}

variable "shortcut_name" {
  description = "Name of the shortcut to create in gold bridge lakehouse"
  type        = string
}

variable "shortcut_workspace" {
  type        = string
  description = "Key value of the workspace where the source item for the shortcut is located, as defined in workspace_list variable"
}

variable "shortcut_item" {
  type        = string
  description = "Key value of the item to create the shortcut for, as defined in lakehouse_list variable"
}

variable "shortcut_path" {
  type        = string
  description = "Path where the shortcut will be created"
  default     = "Tables"
}

variable "shortcut_target_workspace" {
  type        = string
  description = "Key value of the workspace where the target item for the shortcut is located, as defined in workspace_list variable"
}

variable "shortcut_target_path" {
  type        = string
  description = "Path of the target item for the shortcut"
}

variable "shortcut_target_item" {
  type        = string
  description = "Key value of the target item for the shortcut, as defined in lakehouse_list variable"
}

variable "workspace_access_control" {
  description = "Map of Entra ID groups and their roles for each workspace layer"
  type = map(list(object({
    group_name = string
    role       = string
  })))
}

variable "spark_pool_workspace" {
  description = "Key value of the workspace where the Spark pool will be created, as defined in workspace_list variable"
  type        = string
}