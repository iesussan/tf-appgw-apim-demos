# AZ CLI APIM FIX - Resumen de Correcciones

## Problema Identificado

Después de 3 horas de troubleshooting con Terraform sin resultados, se activó el modo diagnóstico con **az CLI** que reveló el problema raíz:

**Las operaciones APIM tenían UrlTemplate incorrecto:**
- ❌ **Configuración incorrecta**: `/hello/*` y `/bye/*` 
- ✅ **Configuración correcta**: `/hello-function` y `/bye-function`

## Diagnóstico Realizado

### 1. Verificación del servicio APIM
```bash
az apim show --name apim-demo-appgw --resource-group rg-appgw-migracion --output json
```

### 2. Listado de APIs configuradas
```bash
az apim api list --resource-group rg-appgw-migracion --service-name apim-demo-appgw --output table
```

**Resultado:**
- `functions-api` con path `functions` → URL: `https://func-hello-world-9ecfis8r.azurewebsites.net`
- `bye-functions-api` con path `bye` → URL: `https://func-bye-function-hu9l3fep.azurewebsites.net`

### 3. Identificación del problema en operaciones
```bash
az apim api operation list --resource-group rg-appgw-migracion --service-name apim-demo-appgw --api-id functions-api --output table
az apim api operation list --resource-group rg-appgw-migracion --service-name apim-demo-appgw --api-id bye-functions-api --output table
```

**Problema detectado:**
- Las operaciones tenían `UrlTemplate: /hello/*` en lugar de `/hello-function`
- Las operaciones tenían `UrlTemplate: /bye/*` en lugar de `/bye-function`
- APIM no podía hacer match entre `/functions/hello-function` y el template `/hello/*`

## Correcciones Aplicadas

### API functions-api (Hello Function)

```bash
# GET Operation
az apim api operation update \
  --resource-group rg-appgw-migracion \
  --service-name apim-demo-appgw \
  --api-id functions-api \
  --operation-id function-proxy-get \
  --url-template "/hello-function"

# POST Operation  
az apim api operation update \
  --resource-group rg-appgw-migracion \
  --service-name apim-demo-appgw \
  --api-id functions-api \
  --operation-id function-proxy-post \
  --url-template "/hello-function"

# PUT Operation
az apim api operation update \
  --resource-group rg-appgw-migracion \
  --service-name apim-demo-appgw \
  --api-id functions-api \
  --operation-id function-proxy-put \
  --url-template "/hello-function"

# DELETE Operation
az apim api operation update \
  --resource-group rg-appgw-migracion \
  --service-name apim-demo-appgw \
  --api-id functions-api \
  --operation-id function-proxy-delete \
  --url-template "/hello-function"
```

### API bye-functions-api (Bye Function)

```bash
# GET Operation
az apim api operation update \
  --resource-group rg-appgw-migracion \
  --service-name apim-demo-appgw \
  --api-id bye-functions-api \
  --operation-id bye-function-proxy-get \
  --url-template "/bye-function"

# POST Operation
az apim api operation update \
  --resource-group rg-appgw-migracion \
  --service-name apim-demo-appgw \
  --api-id bye-functions-api \
  --operation-id bye-function-proxy-post \
  --url-template "/bye-function"

# PUT Operation
az apim api operation update \
  --resource-group rg-appgw-migracion \
  --service-name apim-demo-appgw \
  --api-id bye-functions-api \
  --operation-id bye-function-proxy-put \
  --url-template "/bye-function"

# DELETE Operation
az apim api operation update \
  --resource-group rg-appgw-migracion \
  --service-name apim-demo-appgw \
  --api-id bye-functions-api \
  --operation-id bye-function-proxy-delete \
  --url-template "/bye-function"
```

## Resultado Final

### ✅ Pruebas Exitosas

**APIM Endpoints funcionando:**
```bash
# Hello Function
curl -s https://apim-demo-appgw.azure-api.net/functions/hello-function
# Respuesta: {"message":"Hello from Hello Function","timestamp":"2025-07-21T21:01:43.877Z",...}

# Bye Function  
curl -s https://apim-demo-appgw.azure-api.net/bye/bye-function
# Respuesta: {"message":"Goodbye! See you later!","timestamp":"2025-07-21T21:01:50.052Z",...}
```

**Function Apps funcionando directamente:**
```bash
curl -s https://func-hello-world-9ecfis8r.azurewebsites.net/api/hello-function
curl -s https://func-bye-function-hu9l3fep.azurewebsites.net/api/bye-function
```

## Flujo de Routing Corregido

### Antes (❌ Broken)
1. Request: `https://apim-demo-appgw.azure-api.net/functions/hello-function`
2. API `functions-api` (path: `functions`) recibe: `/hello-function`
3. **NO HAY MATCH** con operaciones `/hello/*`
4. Error 404: "Resource not found"

### Después (✅ Working)
1. Request: `https://apim-demo-appgw.azure-api.net/functions/hello-function`
2. API `functions-api` (path: `functions`) recibe: `/hello-function`
3. **MATCH EXACTO** con operación `/hello-function`
4. Política XML aplica: rewrite-uri `/api/hello-function`
5. Backend call: `https://func-hello-world-9ecfis8r.azurewebsites.net/api/hello-function`
6. Respuesta JSON exitosa

## Lecciones Aprendidas

1. **az CLI es fundamental para diagnóstico APIM**: Permite inspeccionar configuraciones que no son visibles fácilmente en Terraform
2. **Las operaciones APIM son críticas**: Un UrlTemplate incorrecto rompe completamente el routing
3. **Terraform puede ocultar problemas de configuración**: Los archivos .tf pueden parecer correctos pero generar configuraciones erróneas
4. **El modo diagnóstico es necesario**: Después de 3 horas sin avances, cambiar de estrategia fue clave

## Comandos de Verificación

Para verificar que las correcciones persisten:

```bash
# Verificar operaciones corregidas
az apim api operation list --resource-group rg-appgw-migracion --service-name apim-demo-appgw --api-id functions-api --output table
az apim api operation list --resource-group rg-appgw-migracion --service-name apim-demo-appgw --api-id bye-functions-api --output table

# Probar endpoints
curl -s https://apim-demo-appgw.azure-api.net/functions/hello-function
curl -s https://apim-demo-appgw.azure-api.net/bye/bye-function
```

---

**Estado:** ✅ RESUELTO  
**Fecha:** 2025-07-21  
**Herramienta clave:** Azure CLI diagnóstico mode  
**Tiempo total:** ~4 horas (3h Terraform + 1h az CLI fix)

## Sincronización con Terraform

Después del fix exitoso con az CLI, se actualizó Terraform para que coincida con la configuración correcta:

### Correcciones en variables.tf
```terraform
# Antes (❌ Incorrecto)
variable "function_proxy_url_template" {
  default = "/hello/*"
}
variable "bye_function_proxy_url_template" {
  default = "/bye/*"
}

# Después (✅ Corregido)  
variable "function_proxy_url_template" {
  default = "/hello-function"
}
variable "bye_function_proxy_url_template" {
  default = "/bye-function"
}
```

### Verificación de sincronización
```bash
# Terraform plan no muestra cambios en operaciones APIM
terraform plan -var-file="environments/dev.tfvars.json" -target="module.apim"
# ✅ Sin cambios en las operaciones - confirmado sincronizado
```

**Resultado:** Terraform ahora está alineado con la configuración funcional aplicada con az CLI.
