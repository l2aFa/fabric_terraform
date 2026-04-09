# tf_sample_cases/01_one_for_all/variables.tf

variable "workspace_name" {
  description = "Name of the main workspace to create"
  type        = string
}

variable "workspace_description" {
  description = "Description of the workspace"
  type        = string
}

variable "capacity_id" {
  description = "ID of the Fabric capacity where the workspace will be assigned"
  type        = string
}

# We declare our list of lakehouses as a map of objects, where the key is an arbitrary name and the value is an object with the variables we want to use for each lakehouse
variable "lakehouse_list" {
  description = "Map with the configuration of the lakehouse artifacts to create"
  type = map(object({
    artifact_name = string
    artifact_desc = string
  }))
}