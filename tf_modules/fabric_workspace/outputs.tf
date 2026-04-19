output "workspace_id" {
  value       = fabric_workspace.this.id
  description = "The unique identifier of the created Fabric Workspace. Used as an input for other modules that require it"
}