# KQL Queries v2 - Tiempos en Segundos

Esta carpeta contiene las versiones v2 de las queries KQL (01-05) con los tiempos de respuesta expresados en **segundos** en lugar de milisegundos.

## Principales cambios respecto a la versión original:

### 1. **Conversión de Unidades**
- **APIM Queries (01, 03, 04)**: `DurationMs` se convierte de milisegundos a segundos dividiendo entre 1000
  ```kql
  # Versión original
  ResponseTime = todouble(DurationMs)  // milisegundos
  
  # Versión v2
  ResponseTime = todouble(DurationMs) / 1000.0  // segundos
  ```

- **AppGW Queries (02, 05)**: `timeTaken_d` ya viene en segundos según documentación de Azure
  ```kql
  # Ambas versiones (sin cambio en la conversión)
  ResponseTime = coalesce(timeTaken_d, 0.0)  // segundos
  ```

### 2. **Precisión Aumentada**
- Se aumentó la precisión de `round()` de 2 a 3 decimales para mejor granularidad en segundos
- Ejemplo: `0.150` segundos (en lugar de `150.00` milisegundos)

### 3. **Documentación Mejorada**
- Comentarios actualizados indicando las unidades
- Header actualizado con "VERSIÓN v2: Tiempos de respuesta expresados en SEGUNDOS"

## Interpretación de Resultados

### Ejemplos de valores típicos en segundos:
- **Muy rápido**: `0.050` = 50 milisegundos
- **Rápido**: `0.150` = 150 milisegundos  
- **Normal**: `0.500` = 500 milisegundos (0.5 segundos)
- **Lento**: `2.000` = 2 segundos
- **Muy lento**: `5.000` = 5 segundos

### Campos afectados:
- `APIMAvgResponseTime` → promedio en segundos
- `APIMMinResponseTime` → mínimo en segundos
- `APIMMaxResponseTime` → máximo en segundos
- `AppGWAvgResponseTime` → promedio en segundos
- `AppGWMinResponseTime` → mínimo en segundos
- `AppGWMaxResponseTime` → máximo en segundos

## Archivos incluidos:
- `01-circuit-monitoring.kql` - Monitoreo del circuito completo APPGW → APIM
- `02-appgw-monitoring.kql` - Monitoreo detallado de Application Gateway
- `03-apim-monitoring.kql` - Monitoreo detallado de API Management
- `04-apim-error-quota.kql` - Análisis de errores por endpoint en APIM
- `05-appgw-error-quota.kql` - Análisis de errores por endpoint en AppGW
