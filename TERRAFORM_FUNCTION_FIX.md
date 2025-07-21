# TERRAFORM FUNCTION APP FIX - Evitar Deployment Manual

## Problema Original

Cada vez que Terraform actualizaba las Function Apps, eliminaba configuraciones críticas:
- ❌ `WEBSITE_RUN_FROM_PACKAGE` se perdía
- ❌ `WEBSITE_MOUNT_ENABLED` se eliminaba  
- ❌ Configuraciones de autenticación se reseteaban
- ❌ **Resultado**: Functions Apps dejaban de funcionar hasta ejecutar `./deploy.sh` manualmente

## Solución Implementada

### 1. Configuración Robusta de App Settings

**Antes** (❌ Configuración básica):
```terraform
app_settings = merge(
  {
    "FUNCTIONS_WORKER_RUNTIME" = var.functions_worker_runtime
    "WEBSITE_NODE_DEFAULT_VERSION" = var.website_node_default_version
    "FUNCTIONS_EXTENSION_VERSION" = var.functions_extension_version
  },
  var.additional_app_settings
)
```

**Después** (✅ Configuración completa):
```terraform
app_settings = merge(
  {
    "FUNCTIONS_WORKER_RUNTIME" = var.functions_worker_runtime
    "WEBSITE_NODE_DEFAULT_VERSION" = var.website_node_default_version
    "FUNCTIONS_EXTENSION_VERSION" = var.functions_extension_version
    # Configuración crítica para deployment via zip package
    "WEBSITE_RUN_FROM_PACKAGE" = "1"
    "WEBSITE_MOUNT_ENABLED" = "1"
  },
  var.additional_app_settings
)
```

### 2. Lifecycle Rules para Protección

```terraform
# Ignore changes to deployment-related settings to prevent terraform from breaking deployments
lifecycle {
  ignore_changes = [
    app_settings["WEBSITE_RUN_FROM_PACKAGE"],
    app_settings["WEBSITE_MOUNT_ENABLED"],
    # Ignore authentication settings that Azure may modify
    ftp_publish_basic_authentication_enabled,
    webdeploy_publish_basic_authentication_enabled
  ]
}
```

### 3. Auto-Deploy Mejorado

**Antes** (❌ Solo func tools):
```bash
if [ "${var.enable_auto_deploy}" = "true" ]; then
  echo "🚀 Desplegando código de Azure Function..."
  cd ${var.function_code_path}
  npm install
  sleep 30
  func azure functionapp publish ${self.name} --javascript
fi
```

**Después** (✅ Prioriza deploy.sh + fallback):
```bash
if [ "${var.enable_auto_deploy}" = "true" ] && [ -f "${var.function_code_path}/deploy.sh" ]; then
  echo "🚀 Desplegando código usando deploy.sh..."
  cd ${var.function_code_path}
  chmod +x deploy.sh
  sleep 45
  ./deploy.sh ${self.name}
  echo "✅ Deployment completado para ${self.name}"
elif [ "${var.enable_auto_deploy}" = "true" ]; then
  echo "🚀 Desplegando código usando func tools..."
  # fallback a func tools
fi
```

## Archivos Modificados

### 1. Módulo Hello Function
- ✅ `infra/modules/azure-function-app/main.tf`

### 2. Módulo Bye Function  
- ✅ `infra/modules/azure-bye-function-app/main.tf`

### 3. Configuración de Desarrollo
- ✅ `infra/environments/dev.tfvars.json`
  - Habilitado: `"enable_auto_deploy": true`

## Resultado Final

### ✅ Terraform Plan Exitoso
Ambas Function Apps muestran configuración correcta:

```bash
# function_app (hello)
+ app_settings = {
    + "FUNCTIONS_EXTENSION_VERSION"  = "~4"
    + "FUNCTIONS_WORKER_RUNTIME"     = "node"
    + "WEBSITE_MOUNT_ENABLED"        = "1"
    + "WEBSITE_NODE_DEFAULT_VERSION" = "~18"
    + "WEBSITE_RUN_FROM_PACKAGE"     = "1"
  }

# bye_function_app (bye)
+ app_settings = {
    + "FUNCTIONS_EXTENSION_VERSION"  = "~4"
    + "FUNCTIONS_WORKER_RUNTIME"     = "node"
    + "WEBSITE_MOUNT_ENABLED"        = "1"
    + "WEBSITE_NODE_DEFAULT_VERSION" = "~18"
    + "WEBSITE_RUN_FROM_PACKAGE"     = "1"
  }
```

### ✅ Protección Implementada

1. **App Settings Críticos**: Se configuran desde Terraform y se protegen con `lifecycle.ignore_changes`
2. **Auto-Deploy Habilitado**: Function Apps se despliegan automáticamente al crear
3. **Deploy Scripts Priorizados**: Usa `deploy.sh` si existe, fallback a func tools
4. **Authentication Settings**: Protegidos para evitar resets

## Beneficios

✅ **Eliminación de deployments manuales**: No más `./deploy.sh` después de `terraform apply`  
✅ **Configuración robusta**: Settings críticos protegidos contra modificaciones accidentales  
✅ **Auto-deploy inteligente**: Prioriza scripts existentes sobre herramientas genéricas  
✅ **Tolerancia a fallos**: Múltiples estrategias de deployment con fallbacks  
✅ **Consistencia**: Ambas Function Apps usan la misma configuración robusta  

## Comandos de Verificación

```bash
# Verificar configuración en terraform plan
terraform plan -var-file="environments/dev.tfvars.json" -target="module.function_app" -target="module.bye_function_app"

# Verificar Function Apps funcionando
curl -s https://func-hello-world-XXXX.azurewebsites.net/api/hello-function
curl -s https://func-bye-function-YYYY.azurewebsites.net/api/bye-function
```

---

**Estado:** ✅ IMPLEMENTADO  
**Fecha:** 2025-07-21  
**Beneficio clave:** Eliminación de deployments manuales post-terraform  
**Archivos afectados:** 3 archivos (2 módulos + 1 config)
