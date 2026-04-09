# tf_modules/fabric_workspace/variables.tf

variable "workspace_name" {
  type        = string
  description = "Name for the workspace to be created"
}

variable "description" {
  type        = string
  description = "Description of the workspace's purpose"
  default     = "Workspace managed centrally by Terraform"
}

variable "capacity_id" {
  type        = string
  description = "Fabric capacity ID where the workspace will be created. If not provided, it will be created in the default capacity."
  default     = null # Null value means it is optional
}