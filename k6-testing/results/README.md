# k6 Load Testing Results

Este directorio contiene los resultados de las pruebas de carga ejecutadas.

## Estructura de Archivos

- `basic_test_YYYYMMDD_HHMMSS.*` - Resultados de prueba básica (15 minutos)
- `quick_test_YYYYMMDD_HHMMSS.*` - Resultados de prueba rápida (5 minutos)
- `extended_test_YYYYMMDD_HHMMSS.*` - Resultados de prueba extendida (30 minutos)
- `hello_only_YYYYMMDD_HHMMSS.*` - Resultados de prueba solo hello function
- `bye_only_YYYYMMDD_HHMMSS.*` - Resultados de prueba solo bye function

## Tipos de Archivos

### `.json`
Datos detallados de métricas en formato JSON para análisis programático.

### `.log`
Log completo de la ejecución de k6 con salida de consola.

### `summary.txt`
Resumen legible de los resultados principales.

### `summary.json`
Resumen en formato JSON con métricas agregadas.

## Análisis de Resultados

### Métricas Clave
- **Success Rate**: % de requests exitosos
- **Response Time**: Latencia p95, p99
- **Error Rate**: % de errores por endpoint
- **Throughput**: Requests per second

### Comando para Análisis
```bash
# Ver resumen rápido
cat results/basic_test_*/summary.txt

# Analizar JSON con jq
cat results/basic_test_*/summary.json | jq '.metrics'
```
