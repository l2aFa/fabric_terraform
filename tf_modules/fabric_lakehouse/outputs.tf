output "lakehouse_id" {
  value       = fabric_lakehouse.this.id
  description = "The unique identifier of the created Fabric Lakehouse. Used as an input for other modules that require it"
}