# DIAGNOSTIC APPGW-APIM INTEGRATION - PASO A PASO

## 🎯 Objetivo
Configurar Application Gateway para que redirija:
- `http://4.155.134.96/api/hello` → `https://apim-demo-appgw.azure-api.net/functions/hello-function`  
- `http://4.155.134.96/api/bye` → `https://apim-demo-appgw.azure-api.net/bye/bye-function`

## ✅ Estado Actual Verificado

### APIM Funcionando ✅
```bash
curl "https://apim-demo-appgw.azure-api.net/functions/hello-function"
# ✅ {"message":"Hello from Hello Function","timestamp":"2025-07-21T21:40:20.423Z"}

curl "https://apim-demo-appgw.azure-api.net/bye/bye-function"  
# ✅ {"message":"Goodbye! See you later!","timestamp":"2025-07-21T21:40:26.063Z"}
```

### Application Gateway Configurado ✅
- **IP Pública**: `4.155.134.96`
- **Backend Pool APIM**: `backend-pool-apim` → `apim-demo-appgw.azure-api.net`
- **HTTP Settings APIM**: `http-settings-apim` → HTTPS:443 con hostname correcto
- **Backend Health**: ✅ APIM backend está "Healthy"

## 🔧 Configuración Aplicada

### 1. Rewrite Rule Set Creado
```bash
az network application-gateway rewrite-rule set create \
  --gateway-name appgw-demo \
  --resource-group rg-appgw-migracion \
  --name api-rewrite-rules
```

### 2. Reglas de Reescritura Configuradas
```bash
# Regla para /api/hello → /functions/hello-function
az network application-gateway rewrite-rule create \
  --name hello-rewrite \
  --sequence 100 \
  --modified-path "/functions/hello-function" \
  --condition "^/api/hello.*"

# Regla para /api/bye → /bye/bye-function  
az network application-gateway rewrite-rule create \
  --name bye-rewrite \
  --sequence 200 \
  --modified-path "/bye/bye-function" \
  --condition "^/api/bye.*"
```

### 3. Path Rules Actualizados
```bash
# Path rule específico para /api/hello*
az network application-gateway url-path-map rule create \
  --name api-hello-path \
  --paths "/api/hello*" \
  --address-pool backend-pool-apim \
  --http-settings http-settings-apim \
  --rewrite-rule-set api-rewrite-rules

# Path rule específico para /api/bye*
az network application-gateway url-path-map rule create \
  --name api-bye-path \
  --paths "/api/bye*" \
  --address-pool backend-pool-apim \
  --http-settings http-settings-apim \
  --rewrite-rule-set api-rewrite-rules
```

## ❌ Problema Identificado

**Issue**: Los requests siguen llegando al **default backend** (nginx) en lugar del APIM backend.

**Root Cause**: 
1. El path matching de Application Gateway es muy estricto
2. Los path patterns `/api/hello*` pueden no estar matcheando correctamente
3. El default backend del URL path map está apuntando a `backend-pool-vm1` (nginx)

## 🚀 Próximos Pasos - Solución Final

### Opción 1: Configurar APIM para manejar /api/* rutas directamente
- Crear operations en APIM para `/api/hello` y `/api/bye`
- Eliminar rewrite rules complejas
- Usar path rules simples

### Opción 2: Simplificar Application Gateway  
- Cambiar default backend a APIM
- Usar path rules más simples
- Ajustar rewrite rules

### Opción 3: Debug Path Matching
- Habilitar logging detallado en Application Gateway
- Verificar qué path rules están siendo activados

## 📊 Estado de Componentes

| Componente | Estado | Observaciones |
|------------|--------|---------------|
| APIM Direct | ✅ Funcionando | `/functions/hello-function` y `/bye/bye-function` |
| APIM Backend Pool | ✅ Healthy | Connectivity OK |
| HTTP Settings | ✅ OK | HTTPS:443 con hostname |
| Rewrite Rules | ⚠️ Configuradas | Aplicadas pero no ejecutándose |
| Path Rules | ❌ Problema | No está matcheando correctamente |
| Default Backend | ❌ Incorrecto | Apuntando a nginx en lugar de APIM |

---

**Próxima acción**: Implementar Opción 1 - Configurar APIM para manejar `/api/*` rutas directamente para simplificar la solución.
