# tf_sample_cases/02_distributed_ftw/variables.tf

variable "capacity_id" {
  description = "ID of the Fabric capacity where the workspace will be assigned"
  type        = string
}

variable "workspace_list" {
  description = "Map with the configuration of the workspaces to create"
  type = map(object({
    workspace_name        = string
    workspace_desc = string
  }))
}

# We declare our list of lakehouses as a map of objects, where the key is an arbitrary name and the value is an object with the variables we want to use for each lakehouse
variable "lakehouse_list" {
  description = "Map with the configuration of the lakehouse artifacts to create"
  type = map(object({
    artifact_name = string
    artifact_desc = string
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

variable "shortcut_name" {
  description = "Name of the shortcut to create in gold bridge lakehouse"
  type        = string
}

variable "shortcut_workspace" { 
    type = string
    description = "Key value of the workspace where the source item for the shortcut is located, as defined in lakehouse_list variable"
}

variable "shortcut_path" { 
    type = string
    description = "Path where the shortcut will be created"
    default = "Tables" 
}

variable "shortcut_target_workspace" { 
    type = string
    description = "Key value of the workspace where the target item for the shortcut is located, as defined in lakehouse_list variable"
}

variable "shortcut_target_path" { 
    type = string
    description = "Path of the target item for the shortcut"
}

variable "workspace_access_control" {
  description = "Map of users and their roles for each layer"
  type = map(list(object({
    group_name = string
    role       = string
  })))
}