#!/bin/bash

# =============================================================================
# TRAFFIC GENERATOR SCRIPT - AppGW & APIM Testing
# Genera tráfico de prueba para validar logs y métricas
# Uso: ./traffic-test.sh [número_de_requests]
# =============================================================================

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuración
REQUESTS=${1:-10}  # Default 10 requests si no se especifica
DELAY=0.5          # Delay entre requests en segundos

# Endpoints y descripciones (arrays indexados para compatibilidad)
ENDPOINT_DESCRIPTIONS=(
    "APIM Bye Function"
    "APIM Hello Function" 
    "AppGW API Bye"
    "AppGW API Hello"
    "AppGW VM1"
    "AppGW VM2"
    "APIM 404 Error"
    "AppGW 404 Error"
)

ENDPOINT_URLS=(
    "https://apim-demo-appgw-westus.azure-api.net/bye/bye-function"
    "https://apim-demo-appgw-westus.azure-api.net/functions/hello-function"
    "http://20.245.164.24/api/bye"
    "http://20.245.164.24/api/hello"
    "http://20.245.164.24/vm1"
    "http://20.245.164.24/vm2"
    "https://apim-demo-appgw-westus.azure-api.net/nonexistent/endpoint"
    "http://20.245.164.24/invalid/path"
)

# Función para verificar conectividad de endpoints
check_endpoint_connectivity() {
    local url=$1
    local desc=$2
    
    echo -e "${BLUE}🔍 Testing connectivity: ${desc}${NC}"
    
    # Test básico de conectividad con timeout corto
    if curl -s --max-time 10 --head "$url" >/dev/null 2>&1; then
        echo -e "   ${GREEN}✅ $desc - REACHABLE${NC}"
        return 0
    else
        echo -e "   ${RED}❌ $desc - UNREACHABLE${NC}"
        return 1
    fi
}

# Función para hacer request con logging
make_request() {
    local url=$1
    local desc=$2
    local method=${3:-GET}
    
    echo -e "${BLUE}[$(date '+%H:%M:%S')] Testing: ${desc}${NC}"
    
    # Configurar headers según el tipo de endpoint
    headers=(-H "User-Agent: TrafficGenerator/1.0" -H "Accept: application/json")
    
    # Para métodos que requieren body, agregar Content-Length
    if [[ "$method" == "POST" || "$method" == "PUT" || "$url" == *"function"* || "$url" == *"/api/"* ]]; then
        headers+=(-H "Content-Length: 0")
        headers+=(-H "Content-Type: application/json")
    fi
    
    # Hacer el request y capturar tanto headers como body
    response=$(curl -s -w "\n%{http_code}\n%{time_total}" \
                   -X "$method" \
                   "${headers[@]}" \
                   "$url" 2>/dev/null)
    
    # Extraer información de la respuesta (compatible con macOS)
    body=$(echo "$response" | sed '$d' | sed '$d')
    http_code=$(echo "$response" | tail -n 2 | head -n 1)
    time_total=$(echo "$response" | tail -n 1)
    
    # Colorear según el código de respuesta
    if [[ $http_code =~ ^2[0-9][0-9]$ ]]; then
        color=$GREEN
        status="✅ SUCCESS"
    elif [[ $http_code =~ ^4[0-9][0-9]$ ]]; then
        color=$YELLOW
        status="⚠️  4XX ERROR"
    else
        color=$RED
        status="❌ ERROR"
    fi
    
    echo -e "   ${color}${status} - HTTP ${http_code} - ${time_total}s${NC}"
    
    # Log detallado opcional (uncomment para debug)
    # echo "   Response: $(echo $body | head -c 100)..."
}

# Función para generar diferentes tipos de requests
generate_traffic() {
    local requests=$1
    local endpoint=$2
    local description=$3
    
    echo -e "\n${YELLOW}📊 Generating $requests requests to: $description${NC}"
    echo "   URL: $endpoint"
    echo "   ================================================"
    
    for ((i=1; i<=requests; i++)); do
        # Variar métodos HTTP para APIs
        if [[ $endpoint == *"/api/"* ]] || [[ $endpoint == *"function"* ]]; then
            case $((i % 4)) in
                0) method="GET" ;;
                1) method="POST" ;;
                2) method="PUT" ;;
                3) method="DELETE" ;;
            esac
        else
            method="GET"
        fi
        
        make_request "$endpoint" "$description [$i/$requests]" "$method"
        
        # Progress indicator
        if (( i % 10 == 0 )); then
            echo -e "   ${BLUE}Progress: $i/$requests completed${NC}"
        fi
        
        sleep $DELAY
    done
}

# Función principal
main() {
    echo -e "${GREEN}🚀 TRAFFIC GENERATOR STARTED${NC}"
    echo -e "📋 Configuration:"
    echo -e "   Requests per endpoint: ${YELLOW}$REQUESTS${NC}"
    echo -e "   Delay between requests: ${YELLOW}${DELAY}s${NC}"
    echo -e "   Total endpoints: ${YELLOW}${#ENDPOINT_URLS[@]}${NC}"
    echo -e "   Estimated duration: ${YELLOW}$(echo "scale=1; ${#ENDPOINT_URLS[@]} * $REQUESTS * $DELAY / 60" | bc 2>/dev/null || echo "N/A")min${NC}"
    
    # Verificar conectividad de endpoints antes de comenzar
    echo -e "\n${YELLOW}🔍 CONNECTIVITY CHECK${NC}"
    echo "   ================================================"
    
    reachable_count=0
    for i in "${!ENDPOINT_URLS[@]}"; do
        endpoint="${ENDPOINT_URLS[$i]}"
        description="${ENDPOINT_DESCRIPTIONS[$i]}"
        
        if check_endpoint_connectivity "$endpoint" "$description"; then
            ((reachable_count++))
        fi
    done
    
    echo -e "\n${BLUE}📊 Connectivity Summary: $reachable_count/${#ENDPOINT_URLS[@]} endpoints reachable${NC}"
    
    if [ $reachable_count -eq 0 ]; then
        echo -e "${RED}❌ No endpoints are reachable. Please check your network connection and endpoint URLs.${NC}"
        exit 1
    fi
    
    echo -e "\n${YELLOW}🚦 STARTING TRAFFIC GENERATION${NC}"
    echo "   ================================================"
    
    # Contador global
    total_requests=$((${#ENDPOINT_URLS[@]} * REQUESTS))
    current_request=0
    
    # Iterar sobre todos los endpoints
    for i in "${!ENDPOINT_URLS[@]}"; do
        endpoint="${ENDPOINT_URLS[$i]}"
        description="${ENDPOINT_DESCRIPTIONS[$i]}"
        
        generate_traffic "$REQUESTS" "$endpoint" "$description"
        
        current_request=$((current_request + REQUESTS))
        echo -e "\n${GREEN}✅ Completed: $description ($current_request/$total_requests total)${NC}"
    done
    
    echo -e "\n${GREEN}🎉 TRAFFIC GENERATION COMPLETED!${NC}"
    echo -e "📈 Summary:"
    echo -e "   Total requests sent: ${YELLOW}$total_requests${NC}"
    echo -e "   Endpoints tested: ${YELLOW}${#ENDPOINTS[@]}${NC}"
    echo -e "   Duration: ${YELLOW}$(date)${NC}"
    
    echo -e "\n${BLUE}💡 Next steps:${NC}"
    echo -e "   1. Check Application Gateway logs in Azure Portal"
    echo -e "   2. Check APIM Analytics"
    echo -e "   3. Run KQL queries in Log Analytics"
    echo -e "   4. Verify metrics in Azure Monitor"
}

# Validación de argumentos
if ! [[ "$REQUESTS" =~ ^[0-9]+$ ]] || [ "$REQUESTS" -lt 1 ]; then
    echo -e "${RED}❌ Error: Please provide a valid number of requests${NC}"
    echo -e "Usage: $0 [number_of_requests]"
    echo -e "Example: $0 50"
    exit 1
fi

# Verificar que curl está disponible
if ! command -v curl &> /dev/null; then
    echo -e "${RED}❌ Error: curl is required but not installed${NC}"
    exit 1
fi

# Verificar que bc está disponible (para cálculos)
if ! command -v bc &> /dev/null; then
    echo -e "${YELLOW}⚠️  Warning: bc not found, duration calculation disabled${NC}"
fi

# Ejecutar script principal
main

# Final cleanup
echo -e "\n${BLUE}📊 For detailed analysis, use the provided KQL queries in Log Analytics${NC}"
