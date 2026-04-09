# We strongly recommend using the required_providers block to set the Fabric Provider source and version being usedaz
terraform {
  required_version = ">= 1.8, < 2.0"
  required_providers {
    fabric = {
      source  = "microsoft/fabric"
      version = "1.9.1"
    }
  }
}

# Configure the Microsoft Fabric Terraform Provider
provider "fabric" {
  # En entornos locales, es mejor dejar esto vacío.
  # Terraform usará automáticamente tu sesión activa de Azure CLI.
  
  # Si estuvieras en Prod, podrías configurar explícitamente las credenciales de esta manera:
  # client_id     = var.client_id
  # client_secret = var.client_secret
  # tenant_id     = var.tenant_id
}