# Application Gateway v2 con Path-Based Routing

Esta infraestructura despliega un **Azure Application Gateway v2** con routing basado en paths (`/vm1` y `/vm2`) hacia dos VMs Linux con Nginx, solucionando el problema de error 404 mediante rewrite rules.

## 🏗️ Arquitectura

```
Internet → Application Gateway v2 → Path Routing → Backend VMs
                                 ↓
                            Rewrite Rules
                        (/vm1/* → /*, /vm2/* → /*)
                                 ↓
                        VM1 (nginx) | VM2 (nginx)
```

### Componentes Principales

- **Application Gateway v2**: Standard_v2 con autoscaling (1-3 instancias)
- **Virtual Network**: 10.0.0.0/16 con subnets dedicadas
- **2 VMs Linux Ubuntu**: Con Nginx preconfigurado
- **Network Security Groups**: Configurados para tráfico seguro
- **Rewrite Rules**: Solucionan el problema de routing de paths

## 🚀 Despliegue Rápido

```bash
# 1. Clonar e inicializar
git clone <repo> && cd appgw
terraform init

# 2. Desplegar infraestructura
terraform plan
terraform apply

# 3. Obtener URLs de prueba
terraform output test_urls

# 4. Ejecutar diagnóstico
chmod +x diagnostico.sh
./diagnostico.sh
```

## 🔧 Problema Resuelto: Error 404 de Nginx

### El Problema Original
Cuando se accedía a `/vm1` o `/vm2`, el Application Gateway enviaba estos paths directamente a Nginx, que no tenía contenido configurado para esos paths, resultando en error 404.

### La Solución Implementada
Se configuraron **rewrite rules** en el Application Gateway que transforman los paths antes de enviarlos a los backends:

```terraform
rewrite_rule_set {
  name = "path-rewrite-rules"
  
  # /vm1/* → /*
  rewrite_rule {
    name = "rewrite-vm1-path"
    condition {
      variable = "var_uri_path"
      pattern  = "^/vm1(.*)$"
    }
    url {
      path = "/{var_uri_path_1}"
    }
  }
  
  # /vm2/* → /*
  rewrite_rule {
    name = "rewrite-vm2-path"
    condition {
      variable = "var_uri_path"
      pattern  = "^/vm2(.*)$"
    }
    url {
      path = "/{var_uri_path_1}"
    }
  }
}
```

### Funcionamiento de la Reescritura

| URL Original | Path Reescrito | Resultado |
|-------------|----------------|-----------|
| `/vm1`      | `/`            | Página principal de nginx |
| `/vm1/`     | `/`            | Página principal de nginx |
| `/vm1/test` | `/test`        | Si existe `/test` en nginx |
| `/vm2`      | `/`            | Página principal de nginx |
| `/vm2/api`  | `/api`         | Si existe `/api` en nginx |

## 📋 Componentes de la Infraestructura

### Networking
```hcl
Virtual Network: 10.0.0.0/16
├── subnet-appgw: 10.0.1.0/28    (Application Gateway)
└── subnet-backend: 10.0.2.0/24   (VMs Backend)
```

### Application Gateway v2
- **SKU**: Standard_v2 (hasta 125 Gbps)
- **Autoscaling**: 1-3 instancias automático
- **Features**: Zone redundancy ready, mejor latencia que v1
- **Routing**: Path-based con rewrite rules

### Virtual Machines
```yaml
VM1: vm-backend-1 (10.0.2.4)
├── OS: Ubuntu 18.04 LTS
├── Size: Standard_B1s
├── Nginx: Preconfigurado con cloud-init
└── Backend Pool: backend-pool-vm1

VM2: vm-backend-2 (10.0.2.5)
├── OS: Ubuntu 18.04 LTS
├── Size: Standard_B1s
├── Nginx: Preconfigurado con cloud-init
└── Backend Pool: backend-pool-vm2
```

## 🔒 Seguridad (NSGs)

### NSG Application Gateway
```
ALLOW: Internet → AppGW (80, 443)
ALLOW: GatewayManager → AppGW (65200-65535)
```

### NSG Backend
```
ALLOW: AppGW Subnet → Backend (80)
ALLOW: Internal mgmt (22, 80)
```

## 📊 Outputs y Monitoreo

### Terraform Outputs
```bash
# Obtener información de la infraestructura
terraform output application_gateway_public_ip
terraform output test_urls
terraform output network_summary
terraform output application_gateway_info
```

### URLs de Prueba
Después del deployment, las siguientes URLs estarán disponibles:
- `http://<IP>/` - Página por defecto
- `http://<IP>/vm1` - Rutea a VM1
- `http://<IP>/vm2` - Rutea a VM2

### Script de Diagnóstico
```bash
./diagnostico.sh           # Diagnóstico completo
./diagnostico.sh <IP>      # Prueba con IP específica
```

## 🔍 Troubleshooting

### Verificar Backend Health
```bash
az network application-gateway show-backend-health \
  --name "appgw-main" \
  --resource-group "rg-appgw-migracion" \
  --output table
```

### Verificar Rewrite Rules
```bash
az network application-gateway rewrite-rule list \
  --gateway-name "appgw-main" \
  --resource-group "rg-appgw-migracion" \
  --rule-set-name "path-rewrite-rules"
```

### Logs del Application Gateway
1. Habilitar diagnostic logs en Azure Portal
2. Revisar Application Gateway Access Log
3. Usar Azure Monitor para queries de logs

## ⚡ Características Avanzadas

### Autoscaling
- **Mínimo**: 1 instancia
- **Máximo**: 3 instancias
- **Escalado**: Basado en CPU, conexiones y throughput

### Performance
- **Throughput**: Hasta 125 Gbps
- **Latencia**: Mejorada vs v1
- **SSL Offloading**: Listo para HTTPS

### Alta Disponibilidad
- **Zone Redundancy**: Configurado para múltiples AZs
- **Health Probes**: Monitoring automático de backends
- **Failover**: Automático entre VMs healthy

## 📝 Archivos del Proyecto

```
appgw/
├── main.tf                    # Infraestructura principal
├── cloud-init-vm1.yaml       # Configuración VM1
├── cloud-init-vm2.yaml       # Configuración VM2
├── diagnostico.sh            # Script de diagnóstico
└── README.md                 # Esta documentación
```

## 🔄 Mejoras Futuras

1. **HTTPS/SSL**: Agregar certificados SSL
2. **WAF**: Web Application Firewall
3. **Monitoring**: Azure Monitor Dashboard
4. **CI/CD**: Pipeline de deployment
5. **Multi-region**: Deployment en múltiples regiones

## 📞 Soporte

Para issues o mejoras:
1. Ejecutar `./diagnostico.sh` para información detallada
2. Revisar logs en Azure Portal
3. Verificar configuración con `terraform plan`

---

**Nota**: Esta configuración ha sido optimizada para resolver específicamente el problema de error 404 de Nginx cuando se accede a paths `/vm1` y `/vm2`, sin necesidad de modificar la configuración de las VMs o recrear la infraestructura.
