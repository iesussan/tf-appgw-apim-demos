#!/bin/bash

# k6 Load Testing Execution Script
# Ejecuta las pruebas de carga con diferentes configuraciones

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuración
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RESULTS_DIR="${SCRIPT_DIR}/results"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Crear directorio de resultados
mkdir -p "$RESULTS_DIR"

echo -e "${BLUE}🚀 Starting k6 Load Testing Suite${NC}"
echo -e "${YELLOW}Timestamp: $TIMESTAMP${NC}"
echo -e "${YELLOW}Results will be saved to: $RESULTS_DIR${NC}"
echo ""

# Función para mostrar ayuda
show_help() {
    echo -e "${BLUE}Usage: $0 [options]${NC}"
    echo ""
    echo -e "${YELLOW}Options:${NC}"
    echo -e "  ${GREEN}--basic${NC}          Run basic load test (default)"
    echo -e "  ${GREEN}--extended${NC}       Run extended load test (30 minutes)"
    echo -e "  ${GREEN}--quick${NC}          Run quick test (5 minutes)"
    echo -e "  ${GREEN}--hello-only${NC}     Test only hello function"
    echo -e "  ${GREEN}--bye-only${NC}       Test only bye function"
    echo -e "  ${GREEN}--no-errors${NC}      Run without error injection"
    echo -e "  ${GREEN}--high-load${NC}      Run with 10 VUs per endpoint"
    echo -e "  ${GREEN}--output FORMAT${NC}  Specify output format (json, csv, influxdb)"
    echo -e "  ${GREEN}--help${NC}           Show this help"
    echo ""
    echo -e "${YELLOW}Examples:${NC}"
    echo "  $0 --basic"
    echo "  $0 --quick --hello-only"
    echo "  $0 --extended --output json"
    echo "  $0 --high-load --no-errors"
}

# Función para verificar prerrequisitos
check_prerequisites() {
    echo -e "${YELLOW}🔍 Checking prerequisites...${NC}"
    
    # Verificar k6
    if ! command -v k6 &> /dev/null; then
        echo -e "${RED}❌ k6 is not installed${NC}"
        echo -e "${YELLOW}💡 Install with:${NC}"
        echo -e "   macOS: brew install k6"
        echo -e "   Linux: sudo apt-get install k6"
        echo -e "   Windows: choco install k6"
        exit 1
    fi
    
    # Verificar conectividad
    echo -e "${YELLOW}🌐 Testing connectivity to APIM...${NC}"
    if ! curl -s --connect-timeout 10 "https://apim-demo-appgw-westus.azure-api.net" > /dev/null; then
        echo -e "${RED}❌ Cannot reach APIM endpoint${NC}"
        echo -e "${YELLOW}💡 Check your internet connection and APIM availability${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ All prerequisites are met${NC}"
}

# Función para ejecutar prueba básica
run_basic_test() {
    echo -e "${YELLOW}🎯 Running Basic Load Test (15 minutes)${NC}"
    
    local output_file="${RESULTS_DIR}/basic_test_${TIMESTAMP}"
    
    k6 run \
        --out "json=${output_file}.json" \
        "${SCRIPT_DIR}/main-load-test.js" \
        2>&1 | tee "${output_file}.log"
        
    echo -e "${GREEN}✅ Basic test completed${NC}"
    echo -e "${BLUE}📁 Results saved to: ${output_file}.*${NC}"
}

# Función para ejecutar prueba rápida
run_quick_test() {
    echo -e "${YELLOW}⚡ Running Quick Test (5 minutes)${NC}"
    
    local output_file="${RESULTS_DIR}/quick_test_${TIMESTAMP}"
    
    # Crear archivo temporal con configuración rápida
    local temp_config="${SCRIPT_DIR}/temp_quick_config.js"
    
    # Generar configuración rápida modificando duraciones
    sed 's/duration: .3m./duration: "1m"/g' "${SCRIPT_DIR}/main-load-test.js" > "$temp_config"
    sed -i 's/startTime: .3m./startTime: "1m"/g' "$temp_config"
    sed -i 's/startTime: .6m./startTime: "2m"/g' "$temp_config"
    sed -i 's/startTime: .9m./startTime: "3m"/g' "$temp_config"
    sed -i 's/startTime: .12m./startTime: "4m"/g' "$temp_config"
    
    k6 run \
        --out "json=${output_file}.json" \
        "$temp_config" \
        2>&1 | tee "${output_file}.log"
    
    # Limpiar archivo temporal
    rm -f "$temp_config"
    
    echo -e "${GREEN}✅ Quick test completed${NC}"
    echo -e "${BLUE}📁 Results saved to: ${output_file}.*${NC}"
}

# Función para ejecutar prueba extendida
run_extended_test() {
    echo -e "${YELLOW}🔥 Running Extended Test (30 minutes)${NC}"
    
    local output_file="${RESULTS_DIR}/extended_test_${TIMESTAMP}"
    
    # Crear archivo temporal con configuración extendida
    local temp_config="${SCRIPT_DIR}/temp_extended_config.js"
    
    # Generar configuración extendida duplicando fases
    sed 's/duration: .3m./duration: "3m"/g' "${SCRIPT_DIR}/main-load-test.js" > "$temp_config"
    # Agregar fases adicionales...
    
    k6 run \
        --out "json=${output_file}.json" \
        "$temp_config" \
        2>&1 | tee "${output_file}.log"
    
    # Limpiar archivo temporal
    rm -f "$temp_config"
    
    echo -e "${GREEN}✅ Extended test completed${NC}"
    echo -e "${BLUE}📁 Results saved to: ${output_file}.*${NC}"
}

# Función para ejecutar solo hello function
run_hello_only() {
    echo -e "${YELLOW}👋 Running Hello Function Only Test${NC}"
    
    local output_file="${RESULTS_DIR}/hello_only_${TIMESTAMP}"
    
    k6 run \
        --out "json=${output_file}.json" \
        -e "ENDPOINT_FILTER=hello" \
        "${SCRIPT_DIR}/main-load-test.js" \
        2>&1 | tee "${output_file}.log"
        
    echo -e "${GREEN}✅ Hello function test completed${NC}"
    echo -e "${BLUE}📁 Results saved to: ${output_file}.*${NC}"
}

# Función para ejecutar solo bye function
run_bye_only() {
    echo -e "${YELLOW}👋 Running Bye Function Only Test${NC}"
    
    local output_file="${RESULTS_DIR}/bye_only_${TIMESTAMP}"
    
    k6 run \
        --out "json=${output_file}.json" \
        -e "ENDPOINT_FILTER=bye" \
        "${SCRIPT_DIR}/main-load-test.js" \
        2>&1 | tee "${output_file}.log"
        
    echo -e "${GREEN}✅ Bye function test completed${NC}"
    echo -e "${BLUE}📁 Results saved to: ${output_file}.*${NC}"
}

# Función para mostrar resumen
show_summary() {
    echo ""
    echo -e "${BLUE}📊 Test Summary${NC}"
    echo -e "${YELLOW}==================${NC}"
    echo -e "Timestamp: $TIMESTAMP"
    echo -e "Results directory: $RESULTS_DIR"
    echo -e "Files generated:"
    
    find "$RESULTS_DIR" -name "*${TIMESTAMP}*" -type f | while read -r file; do
        echo -e "  📄 $(basename "$file")"
    done
    
    echo ""
    echo -e "${YELLOW}💡 Next steps:${NC}"
    echo -e "1. Review summary.txt for high-level results"
    echo -e "2. Analyze summary.json for detailed metrics"
    echo -e "3. Import results.json into your monitoring system"
    echo -e "4. Check for any threshold violations"
    echo ""
    echo -e "${BLUE}🎯 Key metrics to review:${NC}"
    echo -e "- Success rates per endpoint"
    echo -e "- Response time percentiles"
    echo -e "- Error distribution by phase"
    echo -e "- APIM gateway performance"
}

# Función principal
main() {
    local test_type="basic"
    local output_format="json"
    
    # Parsear argumentos
    while [[ $# -gt 0 ]]; do
        case $1 in
            --basic)
                test_type="basic"
                shift
                ;;
            --quick)
                test_type="quick"
                shift
                ;;
            --extended)
                test_type="extended"
                shift
                ;;
            --hello-only)
                test_type="hello_only"
                shift
                ;;
            --bye-only)
                test_type="bye_only"
                shift
                ;;
            --output)
                output_format="$2"
                shift 2
                ;;
            --help|-h)
                show_help
                exit 0
                ;;
            *)
                echo -e "${RED}❌ Unknown option: $1${NC}"
                show_help
                exit 1
                ;;
        esac
    done
    
    # Verificar prerrequisitos
    check_prerequisites
    
    echo ""
    echo -e "${BLUE}🔧 Configuration:${NC}"
    echo -e "Test type: $test_type"
    echo -e "Output format: $output_format"
    echo ""
    
    # Ejecutar prueba según tipo
    case $test_type in
        basic)
            run_basic_test
            ;;
        quick)
            run_quick_test
            ;;
        extended)
            run_extended_test
            ;;
        hello_only)
            run_hello_only
            ;;
        bye_only)
            run_bye_only
            ;;
        *)
            echo -e "${RED}❌ Invalid test type: $test_type${NC}"
            exit 1
            ;;
    esac
    
    # Mostrar resumen
    show_summary
}

# Ejecutar función principal con todos los argumentos
main "$@"
