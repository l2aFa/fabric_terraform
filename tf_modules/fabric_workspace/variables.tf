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
  description = "Fabric capacity ID to which the workspace will be assigned. If not provided, it will be assigned to the default capacity."
  default     = null # Null value means it is optional
}