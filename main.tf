resource "azurerm_resource_group" "resource_group" {
  name     = "vmss-sandbox-ado"
  location = "UK South"
  tags = {
    environment = "sandbox"
    project     = "sandbox"
    owner       = "Anderson"
  }
}

resource "azurerm_service_plan" "default" {
  name                = "sandbox-asp"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
  sku_name            = "B1"
  os_type             = "Windows"
}

resource "azurerm_windows_web_app" "sandbox_test" {
  name                = "adotest-sandbox-webappuks"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
  service_plan_id     = azurerm_service_plan.default.id
  site_config {
    application_stack {
      current_stack  = "dotnet"
      dotnet_version = "v4.0"
    }
  }

  app_settings = {
    # APPINSIGHTS_INSTRUMENTATIONKEY             = azurerm_application_insights.appinsight.instrumentation_key
    # APPLICATIONINSIGHTS_CONNECTION_STRING      = azurerm_application_insights.appinsight.connection_string
    # ApplicationInsightsAgent_EXTENSION_VERSION = "~3"
    WEBSITE_ENABLE_SYNC_UPDATE_SITE = "true"
    WEBSITE_RUN_FROM_PACKAGE = "1"
  }

}

resource "azurerm_windows_web_app" "sandbox_dev" {
  name                = "adodev-sandbox-webappuks"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
  service_plan_id     = azurerm_service_plan.default.id
  site_config {
    application_stack {
      current_stack  = "dotnet"
      dotnet_version = "v4.0"
    }
  }

  app_settings = {
    # APPINSIGHTS_INSTRUMENTATIONKEY             = azurerm_application_insights.appinsight.instrumentation_key
    # APPLICATIONINSIGHTS_CONNECTION_STRING      = azurerm_application_insights.appinsight.connection_string
    # ApplicationInsightsAgent_EXTENSION_VERSION = "~3"
    WEBSITE_ENABLE_SYNC_UPDATE_SITE = "true"
    WEBSITE_RUN_FROM_PACKAGE = "1"
  }

}

resource "azurerm_windows_web_app" "sandbox_sqlapp" {
  name                = "sqlapp-sandbox-webappuks"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
  service_plan_id     = azurerm_service_plan.default.id
  site_config {
    application_stack {
      current_stack  = "dotnet"
      dotnet_version = "v4.0"
    }
  }

  connection_string {
    name = "SQLConnection"
    type = "SQLAzure"
    value = "Server=tcp:${azurerm_mssql_server.sandbox.fully_qualified_domain_name},1433;Initial Catalog=example-db;Persist Security Info=False;User ID=${azurerm_mssql_server.sandbox.administrator_login};Password=${var.admin_password};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
  }

  app_settings = {
    # APPINSIGHTS_INSTRUMENTATIONKEY             = azurerm_application_insights.appinsight.instrumentation_key
    # APPLICATIONINSIGHTS_CONNECTION_STRING      = azurerm_application_insights.appinsight.connection_string
    # ApplicationInsightsAgent_EXTENSION_VERSION = "~3"
    WEBSITE_ENABLE_SYNC_UPDATE_SITE = "true"
    WEBSITE_RUN_FROM_PACKAGE = "1"
  }

}

resource "azurerm_mssql_server" "sandbox" {
  name                         = "sqlapp-sandbox-mssqlserveruks"
  resource_group_name          = azurerm_resource_group.resource_group.name
  location                     = azurerm_resource_group.resource_group.location
  version                      = "12.0"
  administrator_login          = "sandbox_user"
  administrator_login_password = var.admin_password
}

resource "azurerm_mssql_database" "sandbox" {
  name           = "example-db"
  server_id      = azurerm_mssql_server.sandbox.id
  collation      = "SQL_Latin1_General_CP1_CI_AS"
  license_type   = "LicenseIncluded"
  sku_name       = "Basic"

  tags = azurerm_resource_group.resource_group.tags

  # # prevent the possibility of accidental data loss
  # lifecycle {
  #   prevent_destroy = true
  # }
}