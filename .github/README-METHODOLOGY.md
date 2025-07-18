# 🔄 Metodología: Azure CLI → Terraform

Esta guía documenta el proceso sistemático para diagnosticar, prototipar con Azure CLI y luego sincronizar con Terraform, basado en la implementación exitosa de Application Gateway + APIM + Azure Functions.

## 📋 Tabla de Contenidos

1. [Filosofía](#filosofía)
2. [Fase 1: Diagnóstico y Estado Actual](#fase-1-diagnóstico-y-estado-actual)
3. [Fase 2: Prototipado con Azure CLI](#fase-2-prototipado-con-azure-cli)
4. [Fase 3: Sincronización con Terraform](#fase-3-sincronización-con-terraform)
5. [Fase 4: Validación Final](#fase-4-validación-final)
6. [Plantillas de Comandos](#plantillas-de-comandos)
7. [Lecciones Aprendidas](#lecciones-aprendidas)

---

## Filosofía

> **"Primero que funcione, luego que sea reproducible"**

### Principios Clave:
- ✅ **Iteración Rápida**: Azure CLI para prototipado ágil
- ✅ **Estado Real**: Siempre verificar qué existe en Azure
- ✅ **Terraform como Fuente de Verdad**: Sincronizar estado al final
- ✅ **Validación Continua**: Probar cada cambio inmediatamente
- ✅ **Documentación en Tiempo Real**: Registrar comandos y resultados

---

## Fase 1: Diagnóstico y Estado Actual

### 1.1 Inventario de Recursos Existentes

```bash
# Listar recursos en el grupo
az resource list --resource-group <resource-group> --output table

# Obtener configuraciones específicas
az apim api list --service-name <apim-name> --resource-group <rg> --query "[].{Name:name, Path:path, ServiceUrl:serviceUrl}" --output table

az network application-gateway show --name <appgw-name> --resource-group <rg> --query '{name:name, operationalState:operationalState}'
```

### 1.2 Validar Estado de Terraform

```bash
# Verificar sincronización
terraform plan

# Identificar recursos drift
terraform state list
terraform state show <resource-name>
```

### 1.3 Probar Funcionalidad Actual

```bash
# Probar endpoints existentes
curl -v "https://existing-endpoint.com/test"
curl -s "https://existing-endpoint.com/api" | jq .

# Documentar qué funciona y qué no
echo "✅ Working: endpoint A"
echo "❌ Broken: endpoint B"
```

---

## Fase 2: Prototipado con Azure CLI

### 2.1 Crear Recursos de Prueba

**Patrón para APIs en APIM:**

```bash
# 1. Crear API
az apim api create \
  --service-name <apim-name> \
  --resource-group <rg> \
  --api-id <new-api-id> \
  --display-name "<Display Name>" \
  --path "<api-path>" \
  --protocols https \
  --description "<description>" \
  --subscription-required false \
  --service-url "<backend-url>"

# 2. Crear operación (usar REST API para wildcard)
cat > operation.json << EOF
{
  "properties": {
    "displayName": "Proxy Operation",
    "method": "*",
    "urlTemplate": "/{*path}",
    "description": "Wildcard operation",
    "templateParameters": [
      {
        "name": "path",
        "description": "Captura cualquier path",
        "type": "string",
        "required": false
      }
    ]
  }
}
EOF

az rest --method PUT \
  --url "/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.ApiManagement/service/<apim>/apis/<api-id>/operations/<op-id>?api-version=2021-08-01" \
  --body @operation.json

# 3. Aplicar política
cat > policy.json << EOF
{
  "properties": {
    "value": "<policies>...</policies>",
    "format": "xml"
  }
}
EOF

az rest --method PUT \
  --url "/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.ApiManagement/service/<apim>/apis/<api-id>/operations/<op-id>/policies/policy?api-version=2021-08-01" \
  --body @policy.json
```

### 2.2 Validar Cada Cambio

```bash
# Probar inmediatamente después de cada cambio
curl -s "https://apim-endpoint.azure-api.net/new-path" | jq .

# Verificar headers de debug si aplica
curl -v "https://endpoint.com" 2>&1 | grep -E "(X-|HTTP/)"

# Documentar resultado
echo "✅ Change working: new API responds HTTP 200"
```

### 2.3 Iterar Hasta Funcionar

```bash
# Si algo falla, diagnosticar:
az apim api operation list --service-name <apim> --resource-group <rg> --api-id <api-id>

# Revisar logs si es necesario
az monitor activity-log list --resource-group <rg> --max-events 10

# Ajustar y volver a probar
az rest --method PUT ... # corregir configuración
```

---

## Fase 3: Sincronización con Terraform

### 3.1 Remover Recursos Legacy del Estado

```bash
# Solo si hay conflictos con recursos existentes
terraform state rm azurerm_api_management_api.old_api
terraform state rm azurerm_api_management_api_operation.old_operation
```

### 3.2 Importar Recursos Funcionando

```bash
# Importar nuevos recursos al estado de Terraform
terraform import azurerm_api_management_api.new_api "/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.ApiManagement/service/<apim>/apis/<api-id>"

terraform import azurerm_api_management_api_operation.new_operation "/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.ApiManagement/service/<apim>/apis/<api-id>/operations/<op-id>"

terraform import azurerm_api_management_api_operation_policy.new_policy "/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.ApiManagement/service/<apim>/apis/<api-id>/operations/<op-id>"
```

### 3.3 Actualizar Configuración Terraform

```hcl
# Actualizar main.tf para reflejar la configuración que funciona
resource "azurerm_api_management_api" "new_api" {
  name                = "working-api-id"
  # ... resto de configuración que coincide con Azure
}
```

### 3.4 Verificar Sincronización

```bash
# Plan debe mostrar mínimos cambios
terraform plan

# Resultado esperado:
# Plan: 0 to add, X to change, 0 to destroy
# (donde X son solo ajustes menores)
```

---

## Fase 4: Validación Final

### 4.1 Pruebas Funcionales Completas

```bash
# Probar todas las rutas
echo "=== Testing all paths ==="
curl -s "http://gateway-ip/path1" | jq .message
curl -s "http://dns-name/path1" | jq .message  
curl -s "https://direct-apim/path1" | jq .message

# Probar métodos HTTP
curl -s -X GET "http://endpoint/test"
curl -s -X POST -H "Content-Length: 0" "http://endpoint/test"
```

### 4.2 Verificar Arquitectura Completa

```bash
# Documentar flujo completo funcionando
echo "✅ Client → DNS → AppGW → APIM → Functions → Response"
echo "✅ All components responding correctly"
```

---

## Plantillas de Comandos

### Diagnóstico Rápido

```bash
# Template para revisar estado actual
RESOURCE_GROUP="your-rg"
APIM_NAME="your-apim"

# 1. Listar APIs
az apim api list --service-name $APIM_NAME --resource-group $RESOURCE_GROUP --output table

# 2. Listar operaciones de una API
az apim api operation list --service-name $APIM_NAME --resource-group $RESOURCE_GROUP --api-id <api-id> --output table

# 3. Ver backends
az rest --method GET --url "/subscriptions/<sub-id>/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.ApiManagement/service/$APIM_NAME/backends?api-version=2021-08-01"

# 4. Probar endpoint
curl -s "https://$APIM_NAME.azure-api.net/<path>" | jq .
```

### Creación de Recursos APIM

```bash
# Template para crear API + Operación + Política
API_ID="new-api"
OPERATION_ID="proxy-operation"

# 1. Crear API
az apim api create \
  --service-name $APIM_NAME \
  --resource-group $RESOURCE_GROUP \
  --api-id $API_ID \
  --display-name "New API" \
  --path "newapi" \
  --protocols https \
  --service-url "https://backend.com"

# 2. Crear operación wildcard
az rest --method PUT \
  --url "/subscriptions/<sub-id>/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.ApiManagement/service/$APIM_NAME/apis/$API_ID/operations/$OPERATION_ID?api-version=2021-08-01" \
  --body @operation-template.json

# 3. Aplicar política  
az rest --method PUT \
  --url "/subscriptions/<sub-id>/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.ApiManagement/service/$APIM_NAME/apis/$API_ID/operations/$OPERATION_ID/policies/policy?api-version=2021-08-01" \
  --body @policy-template.json
```

### Application Gateway Rules

```bash
# Template para añadir reglas de routing
az network application-gateway url-path-map rule create \
  --gateway-name <appgw-name> \
  --resource-group $RESOURCE_GROUP \
  --path-map-name path-map \
  --name <new-rule-name> \
  --paths "/<new-path>" "/<new-path>/*" \
  --address-pool <target-backend-pool> \
  --http-settings <target-http-settings>
```

---

## Lecciones Aprendidas

### ✅ Qué Funcionó Bien

1. **Azure CLI para Iteración Rápida**: 
   - Permite probar configuraciones sin afectar Terraform
   - Feedback inmediato sobre errores de configuración
   - REST API para funcionalidades avanzadas (wildcard operations)

2. **Validación Paso a Paso**:
   - Probar cada componente individualmente
   - Usar `curl` para validación inmediata
   - Headers de debug para troubleshooting

3. **Importación de Recursos**:
   - `terraform import` para sincronizar estado
   - Remover recursos conflictivos primero
   - Verificar con `terraform plan`

### ⚠️ Desafíos y Soluciones

1. **Wildcard Operations en APIM**:
   - **Problema**: Azure CLI no soporta `/{*path}` directamente
   - **Solución**: Usar `az rest` con plantillas JSON

2. **Template Parameters**:
   - **Problema**: Parámetros requeridos causan validación
   - **Solución**: Definir parámetros en JSON, usar `required: false`

3. **Políticas XML**:
   - **Problema**: Escape de caracteres en JSON
   - **Solución**: Archivos externos + `file()` en Terraform

4. **Sincronización de Estado**:
   - **Problema**: Terraform quiere recrear recursos existentes
   - **Solución**: Import antes de apply, remover conflictos

### 🎯 Mejores Prácticas

1. **Siempre empezar con diagnóstico completo**
2. **Un cambio a la vez en Azure CLI**
3. **Validar inmediatamente cada cambio**
4. **Documentar comandos exitosos**
5. **Importar a Terraform solo cuando funcione**
6. **Mantener archivos de plantillas (JSON/XML)**
7. **Verificar terraform plan antes de apply**

---

## 🚀 Flujo de Trabajo Recomendado

```bash
# 1. DIAGNÓSTICO
terraform plan                           # Ver drift
az resource list --resource-group <rg>   # Inventario actual
curl -v "https://endpoint.com"           # Probar funcionalidad

# 2. PROTOTIPO (Azure CLI)
# Crear/modificar recursos con az cli
# Probar inmediatamente con curl
# Iterar hasta que funcione

# 3. SINCRONIZACIÓN  
terraform state rm <conflicting-resources>
terraform import <working-resources>
# Actualizar main.tf

# 4. VALIDACIÓN
terraform plan                           # Verificar sincronización
curl -s "https://endpoint.com" | jq .   # Probar funcionalidad final
```

---

*📝 Metodología desarrollada durante la implementación de Application Gateway + APIM + Azure Functions*
*🔄 Última actualización: Julio 2025*
