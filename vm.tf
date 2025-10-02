#module "asav" {
  #source = "gehoumi/marketplace-linux-vm/azurerm"
  #name = "${var.ASA-VM-NAME}"
  #accept_marketplace_agreement = true
  #source_image_reference = {
    #offer = "cisco-asav"
    #publisher = "cisco"
    #sku = "asav-azure-byol"
    #version = "9231.0.0"
  #}
  #boot_diagnostics = true
  #custom_data = base64encode(file("${path.module}/asa_config.tpl"))
#}

resource "local_file" "config_file" {
  content  = templatefile("${path.module}/asa_config.tftpl", {
    AZURE_PEERS = azurerm_virtual_hub.vhub.virtual_router_ips
    ASA_ASN     = var.ASA_ASN
    AZURE_ASN   = azurerm_virtual_hub.vhub.virtual_router_asn
  })
  filename = "${path.module}/asa_config.txt"
}

output "config_file" {
  value = local_file.config_file
  sensitive = true
}

resource "azurerm_public_ip" "public" {
  name = "public"
  resource_group_name = azurerm_resource_group.rg-vwan.name
  location = azurerm_resource_group.rg-vwan.location
  allocation_method = "Static"
}

resource "azurerm_network_interface" "nic" {
  name                = "nic-linux-01"
  location            = azurerm_resource_group.rg-vwan.location
  resource_group_name = azurerm_resource_group.rg-vwan.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm-snet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.public.id
  }
}

output "public" {
  value = azurerm_public_ip.public.ip_address
}

resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-linux-01"
  location            = azurerm_resource_group.rg-vwan.location
  resource_group_name = azurerm_resource_group.rg-vwan.name

  security_rule {
    name                       = "SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface_security_group_association" "nsg-assoc" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_linux_virtual_machine" "linux" {
  name                = "Linux-01"
  resource_group_name = azurerm_resource_group.rg-vwan.name
  location            = azurerm_resource_group.rg-vwan.location
  size                = "Standard_F2"
  admin_username      = "craigb"
  network_interface_ids = [
    azurerm_network_interface.nic.id,
  ]

  admin_ssh_key {
    username   = "craigb"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}