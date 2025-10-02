resource "azurerm_resource_group" "rg-vwan" {
  name     = "${var.RG-VWAN}"
  location = "${var.REGION}"
}

resource "azurerm_resource_group" "rg-asav" {
  name     = "${var.RG-ASAV}"
  location = "${var.REGION}"
}

resource "azurerm_virtual_wan" "vwan" {
  name                = "${var.VWAN-NAME}"
  resource_group_name = azurerm_resource_group.rg-vwan.name
  location            = azurerm_resource_group.rg-vwan.location
}

resource "azurerm_virtual_hub" "vhub" {
 name = "${var.VHUB-NAME}" 
 resource_group_name = azurerm_resource_group.rg-vwan.name
 location = azurerm_resource_group.rg-vwan.location
 virtual_wan_id = azurerm_virtual_wan.vwan.id
 address_prefix = "${var.VHUB-PREFIX}"
}

resource "azurerm_virtual_network" "vm-vnet" {
 name = "${var.VM-VNET-NAME}" 
 address_space = ["${var.VM-VNET-CIDR}"]
 location = azurerm_virtual_hub.vhub.location
 resource_group_name = azurerm_resource_group.rg-vwan.name
}

resource "azurerm_virtual_hub_connection" "vhub-conn-vm" {
  name = "${var.VM-VNET-CONN-NAME}"
  virtual_hub_id = azurerm_virtual_hub.vhub.id
  remote_virtual_network_id = azurerm_virtual_network.vm-vnet.id
}

resource "azurerm_subnet" "vm-snet" {
  name = "${var.VM-SUBNET-NAME}"
  resource_group_name = azurerm_resource_group.rg-vwan.name
  virtual_network_name = azurerm_virtual_network.vm-vnet.name
  address_prefixes = ["${var.VM-VNET-CIDR}"]
}

resource "azurerm_virtual_network" "asa-vnet" {
 name = "${var.ASA-VNET-NAME}"
 address_space = ["${var.ASA-VNET-CIDR}"]
 location = azurerm_virtual_hub.vhub.location
 resource_group_name = azurerm_resource_group.rg-vwan.name
}

resource "azurerm_virtual_hub_connection" "vhub-conn-asa" {
  name = "${var.ASA-VNET-CONN-NAME}"
  virtual_hub_id = azurerm_virtual_hub.vhub.id
  remote_virtual_network_id = azurerm_virtual_network.asa-vnet.id
}

resource "azurerm_subnet" "subnet" {
  for_each = var.subnets
  name = each.value.name
  resource_group_name = azurerm_resource_group.rg-vwan.name
  virtual_network_name = azurerm_virtual_network.asa-vnet.name
  address_prefixes = [each.value.address_prefix]
}

resource "azurerm_route_map" "rmap-in" {
  name = "RMAP-ASAv-IN"
  virtual_hub_id = azurerm_virtual_hub.vhub.id

  rule {
    name = "rule1"
    next_step_if_matched = "Terminate"

    match_criterion {
      match_condition = "Contains"
      route_prefix    = ["192.168.0.0/16"]
    }
  }

  rule {
    name = "rule2"
    next_step_if_matched = "Terminate"

    match_criterion {
      match_condition = "Contains"
      route_prefix = ["0.0.0.0/0"]
     }
  }
}

resource "azurerm_route_map" "rmap-out" {
  name = "RMAP-ASAv-OUT"
  virtual_hub_id = azurerm_virtual_hub.vhub.id

  rule {
    name = "rule1"
    next_step_if_matched = "Terminate"

    match_criterion {
      match_condition = "Contains"
      route_prefix    = ["10.100.0.0/24"]
    }
  }

  rule {
    name = "rule2"
    next_step_if_matched = "Terminate"

    match_criterion {
      match_condition = "Contains"
      route_prefix = ["0.0.0.0/0"]
     }
  }
}

output "vwan" {
  value = azurerm_virtual_wan.vwan
}

output "hub" {
  value = azurerm_virtual_hub.vhub
}

output "vm-vnet" {
  value = azurerm_virtual_network.vm-vnet
}

output "asa-vnet" {
  value = azurerm_virtual_network.asa-vnet
}