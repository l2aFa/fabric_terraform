variable "workspace_name" {
  description = "Name of the main workspace to create"
  type        = string
}

variable "workspace_description" {
  description = "Description of the workspace to create"
  type        = string
}

variable "capacity_id" {
  description = "ID of the Fabric capacity to which the workspace will be assigned"
  type        = string
}

variable "lakehouse_list" {
  description = "Map with the configuration of lakehouse artifacts to create"
  type = map(object({
    artifact_name = string
    artifact_desc = string
  }))
}