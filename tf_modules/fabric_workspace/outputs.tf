# tf_modules/fabric_workspace/outputs.tf

output "workspace_id" {
  value       = fabric_workspace.this.id
  description = "WORKSPACE_ID is the unique identifier of the Fabric Workspace created by this module. It can be used as an input for other modules that require it"
}