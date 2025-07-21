# Environments Configuration

Este directorio contiene archivos de configuración de variables para diferentes entornos en formato JSON.

## Archivos Disponibles

### `dev.tfvars.json` - Entorno de Desarrollo
- **Propósito**: Despliegue para desarrollo y pruebas
- **Características**: 
  - Recursos más pequeños (Standard_B1s)
  - Retención de logs corta (7 días)
  - APIM SKU Developer
  - Auto-deploy habilitado
  - Capacidad mínima de Application Gateway

### `staging.tfvars.json` - Entorno de Staging  
- **Propósito**: Pre-producción y testing de integración
- **Características**:
  - Recursos intermedios
  - Retención de logs media (30 días)
  - APIM SKU Developer
  - Auto-deploy habilitado
  - Configuración similar a producción pero con menos capacidad

### `prod.tfvars.json` - Entorno de Producción
- **Propósito**: Despliegue en producción
- **Características**:
  - Recursos de mayor capacidad (Standard_B2s)
  - Retención de logs extendida (90 días)
  - APIM SKU Standard_1
  - Application Gateway con WAF v2
  - Auto-deploy deshabilitado para mayor control
  - Autoscaling hasta 10 instancias

## Uso con el Script de Deployment

### 1. Generar Plan
```bash
# Para desarrollo
./scripts/infra-deploy.sh plan dev.tfvars.json

# Para staging
./scripts/infra-deploy.sh plan staging.tfvars.json

# Para producción  
./scripts/infra-deploy.sh plan prod.tfvars.json prod.tfplan
```

### 2. Aplicar Infraestructura
```bash
# Para desarrollo
./scripts/infra-deploy.sh apply

# Para staging con plan específico
./scripts/infra-deploy.sh apply staging.tfplan

# Para producción con modo verbose
./scripts/infra-deploy.sh apply prod.tfplan --verbose
```

### 3. Limpiar Estado
```bash
./scripts/infra-deploy.sh clean
```

## Personalización

Para crear un nuevo entorno:

1. Copia uno de los archivos existentes:
   ```bash
   cp environments/dev.tfvars.json environments/mi-entorno.tfvars.json
   ```

2. Modifica las variables según tus necesidades:
   - `location`: Región de Azure
   - `resource_group`: Nombre del grupo de recursos
   - `environment_tag`: Tag del entorno
   - Ajusta tamaños de VM, SKUs, capacidades, etc.

3. Usa el nuevo archivo con el script:
   ```bash
   ./scripts/infra-deploy.sh plan mi-entorno.tfvars.json
   ```

## Diferencias Clave Entre Entornos

| Variable | Dev | Staging | Prod |
|----------|-----|---------|------|
| `location` | westus2 | westus2 | eastus |
| `vm_size` | Standard_B1s | Standard_B1s | Standard_B2s |
| `apim_sku_name` | Developer_1 | Developer_1 | Standard_1 |
| `appgw_sku_name` | Standard_v2 | Standard_v2 | WAF_v2 |
| `appgw_max_capacity` | 2 | 3 | 10 |
| `monitoring_retention_days` | 7 | 30 | 90 |
| `enable_auto_deploy` | true | true | false |
| `node_version` | "18" | "18" | "20" |

## Validación JSON

Para validar que los archivos JSON son válidos, puedes usar:

```bash
# Validar sintaxis JSON
cat environments/dev.tfvars.json | jq '.'

# Verificar todas las configuraciones
for file in environments/*.json; do
    echo "Validating $file..."
    cat "$file" | jq '.' > /dev/null && echo "✅ Valid" || echo "❌ Invalid"
done
```

## Notas de Seguridad

⚠️ **IMPORTANTE**: Los archivos contienen contraseñas en texto plano. En un entorno real deberías:

1. Usar Azure Key Vault para contraseñas
2. Configurar variables de entorno sensibles
3. No commitear archivos con credenciales reales
4. Usar herramientas como `terraform.tfvars` local o CI/CD secrets

## Estructura de Red por Entorno

- **Dev**: 10.0.0.0/16
- **Staging**: 10.2.0.0/16  
- **Prod**: 10.1.0.0/16

Esto permite despliegues simultáneos sin conflictos de red.
