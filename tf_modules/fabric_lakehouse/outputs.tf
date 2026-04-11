# tf_modules/fabric_lakehouse/outputs.tf

output "lakehouse_id" {
  value       = fabric_lakehouse.this.id
  description = "LAKEHOUSE_ID is the unique identifier of the Fabric Lakehouse created by this module. It can be used as an input for other modules that require it"
}