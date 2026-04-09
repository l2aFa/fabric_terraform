# tf_modules/fabric_lakehouse/variables.tf

variable "lakehouse_name" {
  type        = string
  description = "Name for the lakehouse to be created"
}

variable "description" {
  type        = string
  description = "Description of the lakehouse's purpose"
  default     = "Lakehouse managed centrally by Terraform"
}

variable "workspace_id" {
  type        = string
  description = "Fabric workspace ID where the lakehouse will be created"
}