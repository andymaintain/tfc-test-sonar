# resource "azurerm_virtual_network" "sandbox" {
#   name                = "vnet-s-ado"
#   resource_group_name = azurerm_resource_group.resource_group.name
#   location            = azurerm_resource_group.resource_group.location
#   address_space       = ["10.0.0.0/24"]
# }

# resource "azurerm_subnet" "sandbox" {
#   name                 = "snet-s-general-ado"
#   resource_group_name  = azurerm_resource_group.resource_group.name
#   virtual_network_name = azurerm_virtual_network.sandbox.name
#   address_prefixes     = ["10.0.0.0/26"]
# }

# resource "azurerm_windows_virtual_machine_scale_set" "sandbox" {
#   name                 = "vmss-s-ado"
#   computer_name_prefix = "sandbox"
#   location             = azurerm_resource_group.resource_group.location
#   resource_group_name  = azurerm_resource_group.resource_group.name
#   tags                 = azurerm_resource_group.resource_group.tags
#   priority             = "Regular"
#   sku                  = "Standard_D2s_v3"
#   instances            = 1
#   identity {
#     type = "SystemAssigned"
#   }

#   #disable_password_authentication = true
#   admin_username             = "sandbox_user"
#   admin_password             = var.admin_password
#   overprovision              = false
#   encryption_at_host_enabled = true
#   single_placement_group     = false

#   source_image_reference {
#     publisher = "microsoftvisualstudio"
#     offer     = "visualstudio2022"
#     sku       = "vs-2022-ent-latest-ws2022"
#     version   = "latest"
#   }
  
#   os_disk {
#     storage_account_type = "StandardSSD_LRS"
#     caching              = "ReadWrite"
#   }
#   network_interface {
#     name    = azurerm_resource_group.resource_group.name
#     primary = true
#     ip_configuration {
#       name      = "internal"
#       primary   = true
#       subnet_id = azurerm_subnet.sandbox.id
#     }
#   }
#   boot_diagnostics {
#     storage_account_uri = null #Passing a null value will utilize a Managed Storage Account to store Boot Diagnostics.
#   }
#   lifecycle {
#     ignore_changes = [
#       instances,
#       extension,
#       tags["__AzureDevOpsElasticPool"],
#       tags["__AzureDevOpsElasticPoolTimeStamp"]
#     ]
#   }
# }


# data "template_file" "tf" {
#   template = file("install.ps1")
# }

# resource "azurerm_virtual_machine_scale_set_extension" "tfc_sandbox" {
#   name                         = "install-software"
#   virtual_machine_scale_set_id = azurerm_windows_virtual_machine_scale_set.sandbox.id
#   publisher                    = "Microsoft.Compute"
#   type                         = "CustomScriptExtension"
#   type_handler_version         = "1.9"

#   protected_settings = <<SETTINGS
#   {
#     "commandToExecute": "powershell -command \"[System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String('${base64encode(data.template_file.tf.rendered)}')) | Out-File -filepath install.ps1\" && powershell -ExecutionPolicy Unrestricted -File install.ps1"
#   }
#   SETTINGS  
# }


# # resource "azurerm_virtual_machine_scale_set_extension" "tfc_sandbox" {
# #   name                 = "install-software"
# #   virtual_machine_scale_set_id = azurerm_windows_virtual_machine_scale_set.sandbox.id
# #   publisher                  = "Microsoft.Powershell"
# #   type                       = "DSC"
# #   type_handler_version       = "2.73"
# #   auto_upgrade_minor_version = true 
# #   protected_settings = <<SETTINGS
# #   {
# #     "commandToExecute": "powershell.exe -command \"[System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String('${local.scriptRendered}')) | Out-File -filepath ${local.script}\" && powershell -ExecutionPolicy Unrestricted -File ${local.script}"
# #   }
# #   SETTINGS  
# # }

# # locals {
# #   script     = "install.ps1"
# #   scriptRendered = filebase64("${path.module}/${local.script}")
# #   # use templatefile() to parse script parameters
# #   ifTemplateFile = base64encode(templatefile("${path.module}/${local.script}", {}))
# #   # commandToExecute = jsonencode({
# #   #   commandToExecute = "powershell -command \"[System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String('${local.scriptRendered}')) | Out-File -filepath ${local.script}\" && powershell -ExecutionPolicy Unrestricted -File ${local.script}"
# #   # })
# # }