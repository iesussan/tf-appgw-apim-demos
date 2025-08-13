# k6 Load Testing para Azure Functions via APIM

Este directorio contiene la estrategia de load testing con k6 para probar las Azure Functions a través de Azure API Management.

## Configuración de la Prueba

### Endpoints Bajo Prueba
- **Hello Function**: `https://apim-demo-appgw-westus.azure-api.net/functions/hello-function`
- **Bye Function**: `https://apim-demo-appgw-westus.azure-api.net/bye/bye-function`

### Estrategia de Carga
- **Duración Total**: 15 minutos
- **Usuarios Concurrentes**: 5 por cada endpoint (10 total)
- **Cambio de Error Rates**: Cada 3 minutos

### Fases de Testing

| Fase | Tiempo | Hello Error Rate | Bye Error Rate | Objetivo |
|------|--------|------------------|----------------|----------|
| 1    | 0-3m   | 0%              | 0%             | Baseline |
| 2    | 3-6m   | 10%             | 25%            | Errores ligeros |
| 3    | 6-9m   | 30%             | 15%            | Errores moderados |
| 4    | 9-12m  | 5%              | 40%            | Bye con muchos errores |
| 5    | 12-15m | 20%             | 10%            | Hello con errores |

## Archivos

- `main-load-test.js` - Script principal de k6
- `run-test.sh` - Script de ejecución con configuraciones
- `config.js` - Configuraciones centralizadas
- `utils.js` - Utilidades para la prueba

## Prerequisitos

### Instalar k6

**macOS:**
```bash
brew install k6
```

**Linux:**
```bash
sudo apt-key adv --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys C5AD17C747E3415A3642D57D77C6C491D6AC1D69
echo "deb https://dl.k6.io/deb stable main" | sudo tee /etc/apt/sources.list.d/k6.list
sudo apt-get update
sudo apt-get install k6
```

**Windows:**
```bash
choco install k6
```

## Ejecución

### Ejecución Básica
```bash
# Ejecutar la prueba completa
k6 run main-load-test.js

# Ejecutar con output a archivo
k6 run --out json=results.json main-load-test.js
```

### Ejecución con Script
```bash
# Dar permisos de ejecución
chmod +x run-test.sh

# Ejecutar
./run-test.sh
```

### Ejecución con Configuraciones Personalizadas
```bash
# Cambiar número de usuarios
k6 run -e VUS=10 main-load-test.js

# Cambiar duración
k6 run -e DURATION=10m main-load-test.js

# Ejecutar solo hello function
k6 run -e ENDPOINT_FILTER=hello main-load-test.js
```

## Métricas Monitoreadas

### Métricas Globales
- `http_req_duration` - Tiempo de respuesta
- `http_req_failed` - Rate de errores
- `http_reqs` - Total de requests
- `vus` - Usuarios virtuales activos

### Métricas Personalizadas
- `hello_function_errors` - Errores específicos de hello function
- `bye_function_errors` - Errores específicos de bye function
- `hello_function_response_time` - Tiempo de respuesta hello function
- `bye_function_response_time` - Tiempo de respuesta bye function
- `hello_function_success_rate` - Success rate hello function
- `bye_function_success_rate` - Success rate bye function

## Thresholds Configurados

### Globales
- 95% de requests < 2 segundos
- Error rate < 10%

### Por Endpoint
- Hello function success rate > 80%
- Bye function success rate > 70%
- Response time p95 < 1.5 segundos

## Outputs

La prueba genera los siguientes archivos:
- `summary.txt` - Resumen legible de la prueba
- `summary.json` - Datos detallados en JSON
- `results.json` - Datos raw de todas las métricas (si se especifica)

## Análisis de Resultados

### Interpretar el Summary
```
scenarios: (100.00%) 10 scenarios, 10 max VUs, 15m30s max duration
✓ hello_status_is_200_or_500
✓ bye_status_is_200_or_500

checks.........................: 100.00% ✓ 4500 ✗ 0
data_received..................: 2.1 MB  2.3 kB/s
data_sent......................: 445 kB  495 B/s
http_req_blocked...............: avg=1.2ms    min=0s    med=1ms     max=15ms   p(90)=2ms    p(95)=3ms
http_req_duration..............: avg=156ms    min=45ms  med=142ms   max=890ms  p(90)=234ms  p(95)=312ms
```

### Métricas Clave a Analizar
1. **Success Rate por Endpoint** - ¿Se mantienen los thresholds?
2. **Response Time Trends** - ¿Aumenta la latencia con errores?
3. **Error Distribution** - ¿Los errores se distribuyen como se esperaba?
4. **APIM Performance** - ¿Cómo maneja APIM la carga?

## Troubleshooting

### Errores Comunes

**Error de conexión:**
```
WARN[0001] Request Failed error="Get https://...: dial tcp: lookup ... no such host"
```
- Verificar conectividad de red
- Confirmar que APIM esté disponible

**Rate limiting:**
```
status: 429 Too Many Requests
```
- Reducir número de VUs
- Aumentar pausa entre requests

**Timeouts:**
```
status: 0, error: "request timeout"
```
- Aumentar timeout en config
- Verificar performance de Azure Functions

## Personalización

### Modificar Error Rates
Editar el array `phases` en `main-load-test.js`:
```javascript
const phases = [
  { name: 'Phase 1', hello: 10, bye: 20 },
  // ...
];
```

### Cambiar Duración de Fases
Modificar el `duration` en cada scenario:
```javascript
duration: '5m', // Cambiar de 3m a 5m
```

### Agregar Nuevos Endpoints
1. Agregar endpoint al objeto `endpoints`
2. Crear nuevos scenarios para el endpoint
3. Agregar métricas personalizadas

## Integración con CI/CD

### GitHub Actions
```yaml
- name: Run k6 Load Test
  run: |
    k6 run --out json=results.json k6-testing/main-load-test.js
    
- name: Upload Results
  uses: actions/upload-artifact@v2
  with:
    name: k6-results
    path: results.json
```

### Azure DevOps
```yaml
- script: |
    k6 run --out json=results.json k6-testing/main-load-test.js
  displayName: 'Run k6 Load Test'
```
