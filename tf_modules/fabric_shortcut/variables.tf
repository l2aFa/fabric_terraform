# tf_modules/fabric_shortcut/variables.tf

variable "shortcut_name" { 
    type = string 
    description = "Name for the shortcut to be created"
}

variable "workspace_id" {
    type        = string
    description = "Fabric workspace ID where the shortcut will be created"
}

variable "item_id" { 
    type = string 
    description = "ID of the item in which the shortcut will be created"
}

variable "path" { 
    type = string
    description = "Path where the shortcut will be created"
    default = "Tables" 
}

variable "target_workspace_id" { 
    type = string
    description = "Fabric workspace ID where the target item is located"
}

variable "target_item_id" { 
    type = string
    description = "ID of the target item for the shortcut"
}

variable "target_path" { 
    type = string
    description = "Path of the target item for the shortcut"
}