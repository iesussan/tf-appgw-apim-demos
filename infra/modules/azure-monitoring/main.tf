# ---------------------------
# AZURE MONITORING MODULE
# Provides Log Analytics and Application Insights
# ---------------------------

# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "log_workspace" {
  name                = var.log_analytics_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.log_analytics_sku
  retention_in_days   = var.retention_days

  tags = var.tags
}

# Application Insights
resource "azurerm_application_insights" "app_insights" {
  name                = var.app_insights_name
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.log_workspace.id
  application_type    = var.application_type

  tags = var.tags
}

# Diagnostic Settings for Application Gateway
resource "azurerm_monitor_diagnostic_setting" "appgw_diagnostics" {
  count                      = var.enable_application_gateway_diagnostics ? 1 : 0
  name                       = var.diagnostic_setting_name
  target_resource_id         = var.application_gateway_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.log_workspace.id

  # Application Gateway Access Logs
  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }

  # Application Gateway Performance Logs
  enabled_log {
    category = "ApplicationGatewayPerformanceLog"
  }

  # Application Gateway Firewall Logs
  enabled_log {
    category = "ApplicationGatewayFirewallLog"
  }

  # Application Gateway Metrics
  metric {
    category = "AllMetrics"
  }
}
