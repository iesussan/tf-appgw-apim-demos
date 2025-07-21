#!/bin/bash
# =============================================================================
# SCRIPT DE GENERACIÓN DE TRÁFICO PARA LOG ANALYTICS
# Genera requests a los endpoints de Application Gateway para validar KQL queries
# =============================================================================

# 🌐 Variables de configuración
APPGW_IP="4.155.134.96"
BASE_URL="http://${APPGW_IP}"

# 🎨 Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 GENERANDO TRÁFICO PARA LOG ANALYTICS FEED${NC}"
echo -e "${BLUE}Application Gateway IP: ${APPGW_IP}${NC}"
echo "=============================================================="

# 📊 Función para mostrar resultado
show_result() {
    local url=$1
    local description=$2
    local response_code=$3
    
    if [[ $response_code -eq 200 ]]; then
        echo -e "${GREEN}✅ SUCCESS${NC} - ${description}"
        echo -e "   URL: ${url}"
        echo -e "   Status: ${response_code}"
    elif [[ $response_code -eq 404 ]]; then
        echo -e "${YELLOW}⚠️  NOT FOUND${NC} - ${description}"
        echo -e "   URL: ${url}"
        echo -e "   Status: ${response_code}"
    else
        echo -e "${RED}❌ ERROR${NC} - ${description}"
        echo -e "   URL: ${url}"
        echo -e "   Status: ${response_code}"
    fi
    echo ""
}

# 🎯 ENDPOINTS PRINCIPALES (Los que deberían funcionar)
echo -e "${GREEN}🎯 TESTING MAIN ENDPOINTS (Expected to work)${NC}"
echo "--------------------------------------------------------------"

# Test 1: API Hello via Application Gateway (should route to APIM)
echo -e "${PURPLE}Test 1: /api/hello (AppGW -> APIM -> Function)${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/api/hello")
show_result "${BASE_URL}/api/hello" "API Hello Endpoint" $response_code

# Test 2: API Bye via Application Gateway (should route to APIM) 
echo -e "${PURPLE}Test 2: /api/bye (AppGW -> APIM -> Function)${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/api/bye")
show_result "${BASE_URL}/api/bye" "API Bye Endpoint" $response_code

# 🔧 ENDPOINTS DE FUNCTIONS DIRECTOS
echo -e "${BLUE}🔧 TESTING FUNCTION DIRECT PATHS${NC}"
echo "--------------------------------------------------------------"

# Test 3: Functions Hello Direct
echo -e "${PURPLE}Test 3: /functions/api/hello (Direct Function path)${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/functions/api/hello")
show_result "${BASE_URL}/functions/api/hello" "Functions Hello Direct" $response_code

# Test 4: Bye Function Direct
echo -e "${PURPLE}Test 4: /bye/api/bye (Direct Bye Function path)${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/bye/api/bye")
show_result "${BASE_URL}/bye/api/bye" "Bye Function Direct" $response_code

# 💻 ENDPOINTS DE VM (Para comparar routing)
echo -e "${YELLOW}💻 TESTING VM BACKEND ENDPOINTS${NC}"
echo "--------------------------------------------------------------"

# Test 5: Home page (should go to VM)
echo -e "${PURPLE}Test 5: / (Home page - VM Backend)${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/")
show_result "${BASE_URL}/" "Home Page VM Backend" $response_code

# Test 6: VM1 specific
echo -e "${PURPLE}Test 6: /vm1 (VM1 Backend)${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/vm1")
show_result "${BASE_URL}/vm1" "VM1 Backend" $response_code

# Test 7: VM2 specific
echo -e "${PURPLE}Test 7: /vm2 (VM2 Backend)${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/vm2")
show_result "${BASE_URL}/vm2" "VM2 Backend" $response_code

# 🧪 ENDPOINTS DE PRUEBA (Para generar diferentes tipos de logs)
echo -e "${RED}🧪 TESTING EDGE CASES AND ERROR SCENARIOS${NC}"
echo "--------------------------------------------------------------"

# Test 8: Non-existent endpoint
echo -e "${PURPLE}Test 8: /nonexistent (Should generate 404)${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/nonexistent")
show_result "${BASE_URL}/nonexistent" "Non-existent Endpoint" $response_code

# Test 9: Old function format
echo -e "${PURPLE}Test 9: /functions/hello-function (Old format)${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/functions/hello-function")
show_result "${BASE_URL}/functions/hello-function" "Old Function Format" $response_code

# Test 10: Different user agent
echo -e "${PURPLE}Test 10: /api/hello with custom User-Agent${NC}"
response_code=$(curl -s -o /dev/null -w "%{http_code}" -H "User-Agent: LogAnalytics-Test-Script/1.0" "${BASE_URL}/api/hello")
show_result "${BASE_URL}/api/hello" "API Hello with Custom UA" $response_code

echo "=============================================================="
echo -e "${GREEN}🎉 TRÁFICO GENERADO COMPLETAMENTE${NC}"
echo -e "${BLUE}ℹ️  Los requests aparecerán en Log Analytics en ~2-5 minutos${NC}"
echo -e "${YELLOW}💡 Ejecuta la consulta KQL después de esperar unos minutos${NC}"

# 📋 COMANDOS ÚTILES ADICIONALES
echo ""
echo -e "${PURPLE}📋 COMANDOS CURL INDIVIDUALES PARA TESTING MANUAL:${NC}"
echo "--------------------------------------------------------------"
echo "# Endpoints principales:"
echo "curl -v ${BASE_URL}/api/hello"
echo "curl -v ${BASE_URL}/api/bye"
echo ""
echo "# Function paths directos:"
echo "curl -v ${BASE_URL}/functions/api/hello"  
echo "curl -v ${BASE_URL}/bye/api/bye"
echo ""
echo "# VM backends:"
echo "curl -v ${BASE_URL}/"
echo "curl -v ${BASE_URL}/vm1"
echo "curl -v ${BASE_URL}/vm2"
echo ""
echo "# Testing con diferentes métodos HTTP:"
echo "curl -X POST -v ${BASE_URL}/api/hello"
echo "curl -X PUT -v ${BASE_URL}/api/bye"
echo "curl -X DELETE -v ${BASE_URL}/functions/api/hello"
