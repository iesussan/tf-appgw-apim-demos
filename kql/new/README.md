# 📊 KQL QUERIES PARA APPLICATION INSIGHTS WORKBOOKS

Esta documentación describe las **6 queries KQL esenciales** para monitorear el tráfico y escalado entre Application Gateway y API Management en Azure.


## 📋 **ANÁLISIS DETALLADO DE QUERIES**

### **1️⃣ Circuit Monitoring - Graph Version (`01-circuit-monitoring-graph.kql`) 📊**

**Propósito:** **Versión optimizada para gráficos** del circuit monitoring con datos temporales para visualización.

**Qué retorna:** Series temporales de requests y tiempos de respuesta agregados por intervalos de 5 minutos.

**Ejemplo de resultado:**
| TimeGenerated | StatusCategory | Service | RequestCount | AvgResponseTime | MaxResponseTime |
|---------------|----------------|---------|--------------|-----------------|-----------------|
| 2025-07-22T19:15:00Z | 4XX Client Error | APIM | 3 | 0 | 0 |
| 2025-07-22T19:20:00Z | 4XX Client Error | APIM | 1 | 0 | 0 |
| 2025-07-22T19:25:00Z | 2XX Success | APIM | 5 | 245.6 | 890 |

**Configuración recomendada para Workbooks:**
- **📈 Tipo de gráfico:** Line Chart (tendencias) o Stacked Column Chart (volumen)
- **🎯 X-Axis:** TimeGenerated
- **📊 Y-Axis:** RequestCount (para volumen) o AvgResponseTime (para performance)
- **🎨 Series:** Service (APIM vs AppGW)
- **🔄 Split By:** StatusCategory (2XX Success, 4XX Client Error, 5XX Server Error)

**Métricas clave para dashboards:**
1. **Request Volume Over Time** - RequestCount por intervalo
2. **Response Time Trend** - AvgResponseTime vs MaxResponseTime  
3. **Error Rate Distribution** - Proporción de StatusCategory

---

### **1️⃣ Circuit Monitoring (`01-circuit-monitoring.kql`)**

**Propósito:** Vista consolidada del flujo completo AppGW→APIM con métricas comparativas.

**Qué retorna:** Métricas agregadas por método HTTP y categoría de respuesta para ambos servicios.

**Ejemplo de resultado:**
| HttpMethod | StatusCategory | AppGWRequestCount | APIMRequestCount | AppGWAvgResponseTime | APIMAvgResponseTime | AppGWMinResponseTime | APIMMinResponseTime | AppGWMaxResponseTime | APIMMaxResponseTime |
|------------|----------------|-------------------|------------------|---------------------|---------------------|---------------------|---------------------|---------------------|---------------------|
| GET | 2XX | 0 | 4 | 0.0 | 331.5 | 0.0 | 42 | 0.0 | 1163 |
| GET | 4XX | 0 | 6 | 0.0 | 2.83 | 0.0 | 0 | 0.0 | 17 |

**Campos de salida:**
- `HttpMethod` - Verbo HTTP (GET, POST, PUT, DELETE)
- `StatusCategory` - Categoría de código (2XX, 4XX, 5XX)
- `AppGWRequestCount` - Total requests procesados por AppGW
- `APIMRequestCount` - Total requests procesados por APIM
- `AppGWAvgResponseTime` - Tiempo promedio de respuesta AppGW (ms)
- `APIMAvgResponseTime` - Tiempo promedio de respuesta APIM (ms)
- `AppGWMinResponseTime` - Tiempo mínimo de respuesta AppGW (ms)
- `APIMMinResponseTime` - Tiempo mínimo de respuesta APIM (ms)
- `AppGWMaxResponseTime` - Tiempo máximo de respuesta AppGW (ms)
- `APIMMaxResponseTime` - Tiempo máximo de respuesta APIM (ms)

---

### **2️⃣ AppGW Monitoring (`02-appgw-monitoring.kql`)**

**Propósito:** Análisis específico de performance de Application Gateway.

**Estado actual:** ⚠️ Sin datos - Requiere habilitar `ApplicationGatewayAccessLog`

**Ejemplo de resultado esperado:**
| HttpMethod | StatusCategory | AppGWRequestCount | AppGWAvgResponseTime | AppGWMinResponseTime | AppGWMaxResponseTime |
|------------|----------------|-------------------|---------------------|---------------------|---------------------|
| GET | 2XX | 25 | 145.2 | 23 | 890 |
| POST | 2XX | 8 | 230.5 | 67 | 1205 |
| GET | 4XX | 12 | 35.8 | 12 | 156 |

**Campos de salida:**
- `HttpMethod` - Verbo HTTP utilizado
- `StatusCategory` - Categoría de código de respuesta
- `AppGWRequestCount` - Número total de requests
- `AppGWAvgResponseTime` - Tiempo promedio de respuesta (ms)
- `AppGWMinResponseTime` - Tiempo mínimo de respuesta (ms)
- `AppGWMaxResponseTime` - Tiempo máximo de respuesta (ms)

---

### **3️⃣ APIM Monitoring (`03-apim-monitoring.kql`)**

**Propósito:** Análisis específico de performance de API Management.

**Qué retorna:** Métricas de rendimiento agregadas por método HTTP y categoría de respuesta.

**Ejemplo de resultado real:**
| HttpMethod | StatusCategory | APIMRequestCount | APIMAvgResponseTime | APIMMinResponseTime | APIMMaxResponseTime |
|------------|----------------|------------------|---------------------|---------------------|---------------------|
| GET | 2XX | 4 | 331.5 | 42 | 1163 |
| GET | 4XX | 6 | 2.83 | 0 | 17 |

**Campos de salida:**
- `HttpMethod` - Verbo HTTP utilizado
- `StatusCategory` - Categoría de código de respuesta
- `APIMRequestCount` - Número total de requests
- `APIMAvgResponseTime` - Tiempo promedio de respuesta (ms)
- `APIMMinResponseTime` - Tiempo mínimo de respuesta (ms)
- `APIMMaxResponseTime` - Tiempo máximo de respuesta (ms)

---

### **4️⃣ APIM Error Quota (`04-apim-error-quota.kql`)**

**Propósito:** Análisis detallado de errores y cuotas por endpoint específico en APIM.

**Qué retorna:** Desglose granular por endpoint con métricas de performance.

**Ejemplo de resultado real:**
| HttpMethod | Endpoint | StatusCategory | RequestCount | APIMAvgResponseTime | APIMMinResponseTime | APIMMaxResponseTime |
|------------|----------|----------------|--------------|---------------------|---------------------|---------------------|
| GET | unknown/unknown | 4XX | 6 | 2.83 | 0 | 17 |
| GET | functions-api/function-proxy-get | 2XX | 1 | 70 | 70 | 70 |
| GET | functions-api/api-hello | 2XX | 1 | 51 | 51 | 51 |
| GET | bye-functions-api/bye-function-proxy-get | 2XX | 1 | 1163 | 1163 | 1163 |
| GET | bye-functions-api/api-bye | 2XX | 1 | 42 | 42 | 42 |

**Campos de salida:**
- `HttpMethod` - Verbo HTTP utilizado
- `Endpoint` - Identificador del endpoint (apiId/operationId)
- `StatusCategory` - Categoría de código de respuesta
- `RequestCount` - Número de requests a este endpoint
- `APIMAvgResponseTime` - Tiempo promedio de respuesta (ms)
- `APIMMinResponseTime` - Tiempo mínimo de respuesta (ms)
- `APIMMaxResponseTime` - Tiempo máximo de respuesta (ms)

---

### **6️⃣ Scaling Detection (`06-scaling-detection.kql`) ⭐**

**Propósito:** **Detecta eventos de escalado manual en APIM y AppGW para monitoreo en producción**.

**Qué retorna:** Eventos de escalado desde Activity Logs de los últimos 7 días.

**Ejemplo de resultado esperado:**
| TimeGenerated | Service | ResourceName | OperationNameValue | Caller |
|---------------|---------|--------------|-------------------|--------|
| 2025-07-22T14:30:00Z | APIM | apim-demo-appgw-westus | Scale API Management Service | user@company.com |
| 2025-07-21T09:15:00Z | AppGW | appgw-demo | Update Application Gateway | admin@company.com |

**Campos de salida:**
- `TimeGenerated` - Timestamp del evento de escalado
- `Service` - Servicio escalado (APIM/AppGW)
- `ResourceName` - Nombre del recurso
- `OperationNameValue` - Descripción de la operación de escalado
- `Caller` - Usuario que ejecutó el escalado

**Para detección automática de escalado:**
- Monitorear esta query diariamente
- Configurar alertas cuando aparezcan nuevos eventos
- Analizar patrones de escalado para optimización

## 🔧 **CAMPOS Y FUENTES DE DATOS**

### **Application Gateway (`ApplicationGatewayAccessLog`):**
- `httpMethod_s` → Método HTTP
- `httpStatus_d` → Código de respuesta
- `timeTaken_d` → Tiempo de respuesta (ms)
- `requestUri_s` → URI del request

### **API Management (`GatewayLogs`):**
- `method_s` → Método HTTP  
- `responseCode_d` → Código de respuesta
- `DurationMs` → Tiempo de respuesta (ms) *(Corregido de `duration_d`)*
- `apiId_s` → ID de la API
- `operationId_s` → ID de la operación

## 🚀 **INSTRUCCIONES DE USO**

### **📥 Importar en Application Insights Workbooks:**

1. **Navegar a Workbooks:**
   ```
   Azure Portal → Application Insights → Workbooks → + New
   ```

2. **Agregar Query:**
   ```
   + Add → Add query → Data source: Logs
   ```

3. **Copiar y Pegar:**
   - Abrir cualquier archivo `.kql` del directorio
   - Copiar el contenido completo
   - Pegar en el editor de consultas de Workbooks
   - Configurar el rango temporal según necesidades

4. **Configurar Visualización:**
   - **Tabla:** Para análisis detallado de datos
   - **Chart (Line/Bar):** Para tendencias temporales
   - **Grid:** Para comparativas lado a lado

### **⏰ Personalizar Rango Temporal:**

```kql
// Cambiar ago(30m) en las queries por:
ago(1h)    // Última hora
ago(24h)   // Últimas 24 horas  
ago(7d)    // Últimos 7 días
ago(30d)   // Últimos 30 días
```

## 🔍 **TROUBLESHOOTING**

### **❌ Problema: No aparecen datos**
**Solución:**
1. Verificar que diagnostic settings estén habilitados
2. Ejecutar script de tráfico: `./traffic-test.sh 20`
3. Esperar 2-3 minutos para ingesta de logs
4. Verificar categorías de logs en Diagnostic Settings

### **❌ Problema: Errores de sintaxis**
**Solución:**
- Verificar que se copió la query completa
- Comprobar que no hay caracteres especiales
- Usar las queries validadas exactamente como están

### **❌ Problema: Performance lento**
**Solución:**
- Reducir rango temporal: `ago(1h)` en lugar de `ago(24h)`
- Agregar filtros específicos por endpoint
- Usar `take 100` para limitar resultados

## 📋 **VERIFICACIÓN RÁPIDA**

Para confirmar que todo funciona:

```bash
# 1. Generar tráfico de prueba
./traffic-test.sh 10

# 2. Esperar ingesta de logs (2-3 minutos)

# 3. Probar query APIM en Log Analytics:
# Azure Portal → Log Analytics → Queries → Pegar 03-apim-monitoring.kql

# 4. Verificar resultados en Workbooks
```

## 🎯 **CASOS DE USO RECOMENDADOS**

### **📊 Dashboard Ejecutivo:**
- Usar `01-circuit-monitoring.kql` para vista general
- Visualización: Grid con métricas lado a lado

### **🔧 Troubleshooting Técnico:**
- Usar `04-apim-error-quota.kql` para identificar endpoints problemáticos
- Visualización: Tabla ordenada por `RequestCount` descendente

### **📈 Análisis de Performance:**
- Usar `03-apim-monitoring.kql` con gráficos de líneas
- Filtrar por `StatusCategory = "2XX"` para requests exitosos

### **🚨 Monitoreo de Errores:**
- Usar `04-apim-error-quota.kql` filtrado por `StatusCategory = "4XX"`
- Configurar alertas basadas en `RequestCount > threshold`

## 🔗 **RECURSOS ADICIONALES**

- **Script de Tráfico:** `../traffic-test.sh` - Genera datos de prueba
- **Logs Terraform:** `../../infra/` - Configuración de diagnostic settings
- **Documentación Azure:** [KQL Reference](https://docs.microsoft.com/en-us/azure/data-explorer/kusto/query/)

