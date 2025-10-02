variable "TENANT_ID" {
  type = string
}

variable "SUBSCRIPTION_ID" {
  type = string
}

variable "VWAN-NAME" {
  type = string
}

variable "VHUB-NAME" {
  type = string 
}

variable "VHUB-PREFIX" {
 type = string 
}

variable "VM-VNET-NAME" {
  type = string 
}

variable "VM-VNET-CIDR" {
  type = string
}

variable "VM-SUBNET-NAME" {
  type = string
}

variable "ASA-VNET-NAME" {
  type = string
}

variable "ASA-VNET-CIDR" {
  type = string 
}

variable "ASA-SUBNET-NAME" {
  type = string
}

variable "ASA-VNET-CONN-NAME" {
  type = string
}

variable "ASA-SUBNET-CIDR" {
  type = string
}

variable "ASA-VM-NAME" {
  type = string
}

variable "VPNGW-NAME" {
  type = string
}

variable "VM-SUBNET-CIDR" {
  type = string
}

variable "VM-VNET-CONN-NAME" {
 type = string 
}

variable "RG-VMS" {
  type = string 
}

variable "RG-VWAN" {
  type = string 
}

variable "RG-ASAV" {
  type = string 
}

variable "ASA_ASN" {
  type = number
}

variable "REGION" {
  type = string 
}

variable "subnets" {
 type = map(object({
  name = string
  address_prefix = string
  security_group = string
 })) 

 default = {
   subnet1 = {
      name = "asa-mgmt-snet"
      address_prefix = "10.100.0.0/27"
      security_group = "nsg-mgmt-snet" 
   },
    subnet2 = {
      name = "asa-outside-snet"
      address_prefix = "10.100.0.32/27",
      security_group = "nsg-outside-snet"
    },
    subnet3 = {
      name = "asa-inside-snet",
      address_prefix = "10.100.0.64/27",
      security_group = "nsg-inside-snet"
    },
    subnet4 = {
      name = "asa-dmz-snet",
      address_prefix = "10.100.0.96/27",
      security_group = "nsg-dmz-snet"
    }
 }
}