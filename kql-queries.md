# =============================================================================
# KQL QUERIES FOR TRAFFIC ANALYSIS
# Consultas para analizar los logs generados por el traffic-test.sh
# =============================================================================

## 📊 APPLICATION GATEWAY QUERIES

### 1. Resumen de requests por código de estado (últimos 30 min)
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "ApplicationGatewayAccessLog"
| summarize RequestCount = count() by httpStatus_d
| order by RequestCount desc
```

### 2. Top URLs más solicitadas
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "ApplicationGatewayAccessLog"
| summarize RequestCount = count() by requestUri_s
| order by RequestCount desc
| take 10
```

### 3. Análisis de performance (tiempo de respuesta)
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "ApplicationGatewayAccessLog"
| where isnotnull(timeTaken_d)
| summarize 
    AvgResponseTime = avg(timeTaken_d),
    MaxResponseTime = max(timeTaken_d),
    MinResponseTime = min(timeTaken_d),
    P95ResponseTime = percentile(timeTaken_d, 95)
    by requestUri_s
| order by AvgResponseTime desc
```

### 4. Errores 4XX y 5XX detallados
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "ApplicationGatewayAccessLog"
| where httpStatus_d >= 400
| project TimeGenerated, requestUri_s, httpStatus_d, httpMethod_s, clientIP_s, timeTaken_d
| order by TimeGenerated desc
```

### 5. Distribución de tráfico por método HTTP
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "ApplicationGatewayAccessLog"
| summarize RequestCount = count() by httpMethod_s, httpStatus_d
| order by RequestCount desc
```

## 🔧 APIM QUERIES

### 6. Requests APIM por API
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "GatewayLogs"
| summarize RequestCount = count() by apiId_s, operationId_s
| order by RequestCount desc
```

### 7. Códigos de respuesta APIM
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "GatewayLogs"
| summarize RequestCount = count() by responseCode_d
| order by RequestCount desc
```

### 8. Latencia de requests APIM
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "GatewayLogs"
| where isnotnull(duration_d)
| summarize 
    AvgDuration = avg(duration_d),
    MaxDuration = max(duration_d),
    P95Duration = percentile(duration_d, 95)
    by apiId_s
| order by AvgDuration desc
```

### 9. Análisis de errores APIM
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "GatewayLogs"
| where responseCode_d >= 400
| project TimeGenerated, apiId_s, operationId_s, responseCode_d, clientIP_s, duration_d
| order by TimeGenerated desc
```

## 📈 MÉTRICAS COMBINADAS

### 10. Dashboard general de tráfico
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category in ("ApplicationGatewayAccessLog", "GatewayLogs")
| summarize 
    TotalRequests = count(),
    SuccessfulRequests = countif(httpStatus_d < 400 or responseCode_d < 400),
    ClientErrors = countif(httpStatus_d >= 400 and httpStatus_d < 500 or responseCode_d >= 400 and responseCode_d < 500),
    ServerErrors = countif(httpStatus_d >= 500 or responseCode_d >= 500)
    by bin(TimeGenerated, 5m), Category
| order by TimeGenerated desc
```

### 11. Comparación AppGW vs APIM performance
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| extend 
    ResponseTime = case(
        Category == "ApplicationGatewayAccessLog", timeTaken_d,
        Category == "GatewayLogs", duration_d,
        0.0
    ),
    Service = case(
        Category == "ApplicationGatewayAccessLog", "Application Gateway",
        Category == "GatewayLogs", "APIM",
        "Unknown"
    )
| where ResponseTime > 0
| summarize 
    AvgResponseTime = avg(ResponseTime),
    MaxResponseTime = max(ResponseTime),
    RequestCount = count()
    by Service
```

### 12. Timeline de requests por servicio
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category in ("ApplicationGatewayAccessLog", "GatewayLogs")
| extend Service = case(
    Category == "ApplicationGatewayAccessLog", "AppGW",
    Category == "GatewayLogs", "APIM",
    "Unknown"
)
| summarize RequestCount = count() by bin(TimeGenerated, 1m), Service
| order by TimeGenerated desc
```

## 🔍 TROUBLESHOOTING QUERIES

### 13. Identificar requests fallidos
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where (Category == "ApplicationGatewayAccessLog" and httpStatus_d >= 400) 
    or (Category == "GatewayLogs" and responseCode_d >= 400)
| project 
    TimeGenerated, 
    Category,
    URL = coalesce(requestUri_s, strcat(apiId_s, "/", operationId_s)),
    StatusCode = coalesce(httpStatus_d, responseCode_d),
    ClientIP = coalesce(clientIP_s, clientIP_s),
    Method = coalesce(httpMethod_s, "N/A")
| order by TimeGenerated desc
```

### 14. Análisis de User Agents
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "ApplicationGatewayAccessLog"
| where userAgent_s contains "TrafficGenerator"
| summarize RequestCount = count() by userAgent_s, httpStatus_d
| order by RequestCount desc
```

### 15. Detección de patrones de tráfico anómalos
```kql
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category in ("ApplicationGatewayAccessLog", "GatewayLogs")
| extend ClientIP = coalesce(clientIP_s, clientIP_s)
| summarize 
    RequestCount = count(),
    UniqueURLs = dcount(coalesce(requestUri_s, apiId_s)),
    TimeSpan = max(TimeGenerated) - min(TimeGenerated)
    by ClientIP
| where RequestCount > 100  // Threshold para detectar high volume
| order by RequestCount desc
```

## 📋 USAGE INSTRUCTIONS

1. **Ejecutar el script de tráfico:**
   ```bash
   ./traffic-test.sh 50
   ```

2. **Esperar 2-3 minutos** para que los logs aparezcan en Log Analytics

3. **Ejecutar las queries KQL** en Azure Portal > Log Analytics Workspace

4. **Ajustar el tiempo** en las queries cambiando `ago(30m)` según necesites

5. **Crear dashboards** utilizando estas queries como base
