# Variables Configuration Guide

Este documento describe todas las variables disponibles para personalizar el despliegue de la infraestructura.

## Variables Básicas

| Variable | Tipo | Default | Descripción |
|----------|------|---------|-------------|
| `location` | string | "westus2" | Región de Azure para todos los recursos |
| `resource_group` | string | "rg-appgw-migracion" | Nombre del resource group principal |
| `environment_tag` | string | "Demo" | Tag de environment para todos los recursos |
| `project_tag` | string | "AppGW-APIM-Migration" | Tag de proyecto para el resource group |

## DNS Variables

| Variable | Tipo | Default | Descripción |
|----------|------|---------|-------------|
| `public_ip_name` | string | "pip-appgw" | Nombre de la IP pública |
| `dns_zone_name` | string | "mvillarreal.com" | Nombre de la zona DNS |
| `api_record_name` | string | "api" | Nombre del registro DNS para la API |
| `dns_ttl` | number | 300 | TTL para registros DNS |

## Function App Variables

| Variable | Tipo | Default | Descripción |
|----------|------|---------|-------------|
| `hello_function_service_plan_name` | string | "plan-functions-demo" | Nombre del service plan para hello function |
| `bye_function_service_plan_name` | string | "plan-bye-functions-demo" | Nombre del service plan para bye function |
| `node_version` | string | "18" | Versión de Node.js |
| `functions_worker_runtime` | string | "node" | Runtime de las functions |
| `enable_auto_deploy` | bool | true | Habilitar auto deploy |

## API Management Variables

| Variable | Tipo | Default | Descripción |
|----------|------|---------|-------------|
| `apim_name` | string | "apim-demo-appgw" | Nombre de la instancia APIM |
| `apim_publisher_name` | string | "Demo Organization" | Nombre del publisher |
| `apim_publisher_email` | string | "admin@mvillarreal.com" | Email del publisher |
| `apim_sku_name` | string | "Developer_1" | SKU de APIM |
| `enable_bye_function` | bool | true | Habilitar bye function API |

## Monitoring Variables

| Variable | Tipo | Default | Descripción |
|----------|------|---------|-------------|
| `log_analytics_name` | string | "log-analytics-appgw" | Nombre del workspace de Log Analytics |
| `app_insights_name` | string | "appinsights-appgw" | Nombre de Application Insights |
| `monitoring_retention_days` | number | 30 | Días de retención de logs |

## File Path Variables

| Variable | Tipo | Default | Descripción |
|----------|------|---------|-------------|
| `hello_function_code_path` | string | "../hello-function" | Path al código de hello function |
| `bye_function_code_path` | string | "../bye-function" | Path al código de bye function |
| `apim_policy_xml_path` | string | "resources/apim-base-policy.xml" | Path al archivo de política APIM |

## Uso

1. Copia `terraform.tfvars.example` a `terraform.tfvars`
2. Descomenta y modifica las variables que necesites personalizar
3. Ejecuta `terraform plan` para revisar los cambios
4. Ejecuta `terraform apply` para aplicar la configuración

## Ejemplos de Configuración

### Entorno de Producción
```hcl
environment_tag = "Production"
apim_sku_name = "Standard_1"
appgw_sku_name = "WAF_v2"
appgw_sku_tier = "WAF_v2"
appgw_min_capacity = 2
appgw_max_capacity = 10
monitoring_retention_days = 90
```

### Entorno de Desarrollo
```hcl
environment_tag = "Development"
vm_size = "Standard_B1s"
apim_sku_name = "Developer_1"
enable_bye_function = false
monitoring_retention_days = 7
```

### Configuración Personalizada de Red
```hcl
vnet_address_space = ["192.168.0.0/16"]
appgw_subnet_address_prefixes = ["192.168.1.0/28"]
backend_subnet_address_prefixes = ["192.168.2.0/24"]
```
