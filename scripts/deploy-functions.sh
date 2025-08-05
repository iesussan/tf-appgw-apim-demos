#!/bin/bash

# Script para desplegar Azure Functions después del despliegue de infraestructura
# Uso: ./scripts/deploy-functions.sh <environment>

set -e

# Obtener la ruta absoluta del directorio del script
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para mostrar ayuda
show_help() {
    echo -e "${BLUE}Uso: $0 <environment>${NC}"
    echo ""
    echo -e "${YELLOW}Entornos disponibles:${NC}"
    echo -e "  ${GREEN}dev${NC}      - Development environment"
    echo -e "  ${GREEN}staging${NC}  - Staging environment"
    echo -e "  ${GREEN}prod${NC}     - Production environment"
    echo ""
    echo -e "${YELLOW}Ejemplos:${NC}"
    echo "  $0 dev"
    echo "  $0 staging"
    echo "  $0 prod"
    echo ""
    echo -e "${YELLOW}Prerrequisitos:${NC}"
    echo "  - Azure Functions Core Tools (func)"
    echo "  - Azure CLI (az) - autenticado"
    echo "  - Infraestructura desplegada con Terraform"
    echo "  - Node.js y npm instalados"
}

# Función para verificar prerrequisitos
check_prerequisites() {
    echo -e "${YELLOW}🔍 Verificando prerrequisitos...${NC}"
    
    # Verificar Azure Functions Core Tools
    if ! command -v func &> /dev/null; then
        echo -e "${RED}❌ Azure Functions Core Tools no está instalado${NC}"
        echo -e "${YELLOW}💡 Instala con: npm install -g azure-functions-core-tools@4 --unsafe-perm true${NC}"
        exit 1
    fi
    
    # Verificar Azure CLI
    if ! command -v az &> /dev/null; then
        echo -e "${RED}❌ Azure CLI no está instalado${NC}"
        echo -e "${YELLOW}💡 Instala desde: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli${NC}"
        exit 1
    fi
    
    # Verificar autenticación de Azure CLI
    if ! az account show &> /dev/null; then
        echo -e "${RED}❌ No estás autenticado en Azure CLI${NC}"
        echo -e "${YELLOW}💡 Ejecuta: az login${NC}"
        exit 1
    fi
    
    # Verificar Node.js
    if ! command -v node &> /dev/null; then
        echo -e "${RED}❌ Node.js no está instalado${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ Todos los prerrequisitos están disponibles${NC}"
}

# Función para obtener el nombre de la Function App desde Terraform
get_function_app_name() {
    local environment=$1
    local function_type=$2  # "hello" o "bye"
    
    cd "${SCRIPT_DIR}/../infra"
    
    local result
    if [ "$function_type" = "hello" ]; then
        result=$(terraform output -json function_app_info | jq -r '.name')
    else
        result=$(terraform output -json bye_function_app_info | jq -r '.name')
    fi
    
    echo "$result"
}

# Función para desplegar una función específica
deploy_function() {
    local environment=$1
    local function_type=$2  # "hello" o "bye"
    
    echo -e "${YELLOW}🚀 Desplegando ${function_type}-function para entorno ${environment}...${NC}"
    
    # Obtener el nombre de la Function App desde Terraform
    local app_name
    app_name=$(get_function_app_name "$environment" "$function_type")
    
    if [ -z "$app_name" ] || [ "$app_name" = "null" ]; then
        echo -e "${RED}❌ Error: No se pudo obtener el nombre de la Function App ${function_type}${NC}"
        echo -e "${YELLOW}💡 Asegúrate de que la infraestructura esté desplegada con Terraform${NC}"
        return 1
    fi
    
    echo -e "${BLUE}📱 Function App Name: $app_name${NC}"
    
    # Cambiar al directorio de la función
    local function_dir
    if [ "$function_type" = "hello" ]; then
        function_dir="${SCRIPT_DIR}/../hello-function"
    else
        function_dir="${SCRIPT_DIR}/../bye-function"
    fi
    
    if [ ! -d "$function_dir" ]; then
        echo -e "${RED}❌ Error: Directorio de función no encontrado: $function_dir${NC}"
        return 1
    fi
    
    cd "$function_dir"
    echo -e "${BLUE}📁 Working directory: $(pwd)${NC}"
    
    # Instalar dependencias
    echo -e "${YELLOW}📦 Instalando dependencias npm...${NC}"
    npm install
    
    # Verificar que la Function App existe en Azure
    echo -e "${YELLOW}🔍 Verificando Function App en Azure...${NC}"
    RG=$(cat "${SCRIPT_DIR}/../infra/environments/${environment}.tfvars.json" | jq -r '.resource_group')
    if ! az functionapp show --name "$app_name" --resource-group "$RG" &> /dev/null; then
        echo -e "${RED}❌ Error: Function App $app_name no existe en Azure${NC}"
        echo -e "${YELLOW}💡 Verifica que la infraestructura esté correctamente desplegada${NC}"
        return 1
    fi
    
    # Esperar un poco para que la Function App esté completamente lista
    echo -e "${YELLOW}⏰ Esperando que la Function App esté lista...${NC}"
    sleep 15
    
    # Desplegar la función
    echo -e "${YELLOW}🚀 Ejecutando deployment...${NC}"
    func azure functionapp publish "$app_name" --javascript
    
    echo -e "${GREEN}✅ ${function_type}-function desplegada exitosamente${NC}"
    
    # Mostrar URL de la función
    local function_url="https://$app_name.azurewebsites.net/api/${function_type}-function"
    echo -e "${BLUE}🌐 Function URL: $function_url${NC}"
    
    # Probar la función
    echo -e "${YELLOW}🧪 Probando la función...${NC}"
    if curl -s "$function_url" | grep -q "Hello\|Goodbye"; then
        echo -e "${GREEN}✅ Función respondiendo correctamente${NC}"
    else
        echo -e "${YELLOW}⚠️  La función puede necesitar unos minutos adicionales para estar lista${NC}"
    fi
}

# Función principal
deploy_environment() {
    local environment=$1
    
    echo -e "${BLUE}🌍 Desplegando funciones para entorno: $environment${NC}"
    
    # Verificar que el archivo de configuración existe
    local config_file="${SCRIPT_DIR}/../infra/environments/${environment}.tfvars.json"
    if [ ! -f "$config_file" ]; then
        echo -e "${RED}❌ Error: Archivo de configuración no encontrado: $config_file${NC}"
        exit 1
    fi
    
    # Desplegar hello-function
    if deploy_function "$environment" "hello"; then
        echo -e "${GREEN}✅ hello-function desplegada${NC}"
    else
        echo -e "${RED}❌ Error desplegando hello-function${NC}"
        exit 1
    fi
    
    echo ""
    
    # Desplegar bye-function
    if deploy_function "$environment" "bye"; then
        echo -e "${GREEN}✅ bye-function desplegada${NC}"
    else
        echo -e "${RED}❌ Error desplegando bye-function${NC}"
        exit 1
    fi
    
    echo ""
    echo -e "${GREEN}🎉 Todas las funciones desplegadas exitosamente para $environment${NC}"
    
    # Mostrar URLs finales
    echo -e "${BLUE}📝 URLs de las funciones:${NC}"
    local hello_app_name
    local bye_app_name
    hello_app_name=$(get_function_app_name "$environment" "hello")
    bye_app_name=$(get_function_app_name "$environment" "bye")
    
    echo -e "  Hello Function: https://$hello_app_name.azurewebsites.net/api/hello-function"
    echo -e "  Bye Function:   https://$bye_app_name.azurewebsites.net/api/bye-function"
}

# Función principal
main() {
    if [ $# -eq 0 ]; then
        echo -e "${RED}❌ Error: No se especificó entorno${NC}"
        show_help
        exit 1
    fi
    
    local environment=$1
    
    case "$environment" in
        dev|staging|prod)
            check_prerequisites
            deploy_environment "$environment"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo -e "${RED}❌ Error: Entorno '$environment' no reconocido${NC}"
            show_help
            exit 1
            ;;
    esac
}

# Ejecutar función principal con todos los argumentos
main "$@"
