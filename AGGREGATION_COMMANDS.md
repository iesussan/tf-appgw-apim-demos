# =============================================================================
# COMANDOS AGREGACIONES KQL - AppGW → APIM Circuit Monitoring
# Marco Villarreal - Monitoreo del flujo completo Gateway → API Management
# =============================================================================

WORKSPACE_ID="c7791757-b4e0-4a33-876a-a4db41840197"

## 🎯 CONSULTA BÁSICA - Formato exacto solicitado
az monitor log-analytics query -w $WORKSPACE_ID --analytics-query '
AzureDiagnostics 
| where ResourceProvider == "MICROSOFT.NETWORK" and Category == "ApplicationGatewayAccessLog"
| where TimeGenerated >= ago(1h)
| extend 
    HTTP_METHOD = httpMethod_s,
    STATUS_CODE = toint(httpStatus_d),
    RESPONSE_TIME = timeTaken_d,
    BACKEND_POOL = backendPoolName_s
| where isnotempty(HTTP_METHOD) and isnotempty(STATUS_CODE)
| extend IS_APIM_ROUTED = case(BACKEND_POOL contains "apim", true, false)
| summarize 
    TOTAL_APPGW_EVENTS = count(),
    TOTAL_APIM_EVENTS = countif(IS_APIM_ROUTED == true),
    AVG_RSP_TIME_APPGW = round(avg(RESPONSE_TIME), 1),
    AVG_RESP_TIME_APIM = round(avgif(RESPONSE_TIME, IS_APIM_ROUTED == true), 1)
by HTTP_METHOD, STATUS_CODE
| extend
    AVG_RSP_TIME_APPGW = case(isnull(AVG_RSP_TIME_APPGW) or isnan(AVG_RSP_TIME_APPGW), 0.0, AVG_RSP_TIME_APPGW),
    AVG_RESP_TIME_APIM = case(isnull(AVG_RESP_TIME_APIM) or isnan(AVG_RESP_TIME_APIM), 0.0, AVG_RESP_TIME_APIM)
| project HTTP_METHOD, STATUS_CODE, TOTAL_APPGW_EVENTS, TOTAL_APIM_EVENTS, AVG_RSP_TIME_APPGW, AVG_RESP_TIME_APIM
| order by HTTP_METHOD asc, STATUS_CODE asc
' --output table

## 📊 CONSULTA CON MÉTRICAS ADICIONALES
az monitor log-analytics query -w $WORKSPACE_ID --analytics-query '
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.NETWORK" and Category == "ApplicationGatewayAccessLog"
| where TimeGenerated >= ago(2h)
| extend 
    HTTP_METHOD = httpMethod_s,
    STATUS_CODE = toint(httpStatus_d),
    RESPONSE_TIME = timeTaken_d,
    BACKEND_POOL = backendPoolName_s,
    REQUEST_URI = requestUri_s
| where isnotempty(HTTP_METHOD) and isnotempty(STATUS_CODE)
| extend 
    IS_APIM_ROUTED = case(BACKEND_POOL contains "apim", true, false),
    ENDPOINT_TYPE = case(
        REQUEST_URI contains "/api/", "API",
        REQUEST_URI contains "/functions", "FUNCTIONS", 
        REQUEST_URI contains "/vm", "VM",
        "OTHER"
    )
| summarize 
    TOTAL_APPGW_EVENTS = count(),
    TOTAL_APIM_EVENTS = countif(IS_APIM_ROUTED == true),
    AVG_RSP_TIME_APPGW = round(avg(RESPONSE_TIME), 1),
    AVG_RESP_TIME_APIM = round(avgif(RESPONSE_TIME, IS_APIM_ROUTED == true), 1),
    APIM_ROUTING_RATE = round((countif(IS_APIM_ROUTED == true) * 100.0) / count(), 1),
    API_REQUESTS = countif(ENDPOINT_TYPE == "API"),
    FUNCTION_REQUESTS = countif(ENDPOINT_TYPE == "FUNCTIONS")
by HTTP_METHOD, STATUS_CODE
| extend
    AVG_RSP_TIME_APPGW = case(isnull(AVG_RSP_TIME_APPGW) or isnan(AVG_RSP_TIME_APPGW), 0.0, AVG_RSP_TIME_APPGW),
    AVG_RESP_TIME_APIM = case(isnull(AVG_RESP_TIME_APIM) or isnan(AVG_RESP_TIME_APIM), 0.0, AVG_RESP_TIME_APIM),
    CIRCUIT_HEALTH = case(
        STATUS_CODE == 200 and TOTAL_APIM_EVENTS > 0, "🟢 HEALTHY",
        STATUS_CODE == 200 and TOTAL_APIM_EVENTS == 0, "🟠 NO_APIM",
        STATUS_CODE >= 400, "🔴 ERROR",
        "🟡 WARNING"
    )
| project HTTP_METHOD, STATUS_CODE, TOTAL_APPGW_EVENTS, TOTAL_APIM_EVENTS, AVG_RSP_TIME_APPGW, AVG_RESP_TIME_APIM, CIRCUIT_HEALTH, APIM_ROUTING_RATE = strcat(APIM_ROUTING_RATE, "%"), API_REQUESTS, FUNCTION_REQUESTS
| order by HTTP_METHOD asc, STATUS_CODE asc
' --output table

## 🔍 CONSULTA DE HEALTH CHECK RÁPIDO
az monitor log-analytics query -w $WORKSPACE_ID --analytics-query '
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.NETWORK" and Category == "ApplicationGatewayAccessLog"  
| where TimeGenerated >= ago(10m)
| extend 
    STATUS_CODE = toint(httpStatus_d),
    BACKEND_POOL = backendPoolName_s,
    RESPONSE_TIME = timeTaken_d
| where isnotempty(httpMethod_s) and isnotempty(STATUS_CODE)
| extend IS_APIM_ROUTED = case(BACKEND_POOL contains "apim", true, false)
| summarize 
    TotalEvents = count(),
    SuccessEvents = countif(STATUS_CODE == 200),
    ApimEvents = countif(IS_APIM_ROUTED == true),
    AvgResponseTime = round(avg(RESPONSE_TIME), 1),
    MaxResponseTime = round(max(RESPONSE_TIME), 1)
| extend 
    SuccessRate = round((SuccessEvents * 100.0) / TotalEvents, 1),
    ApimRoutingRate = round((ApimEvents * 100.0) / TotalEvents, 1),
    HealthStatus = case(
        SuccessRate >= 95, "🟢 EXCELLENT", 
        SuccessRate >= 85, "🟡 GOOD",
        SuccessRate >= 70, "🟠 WARNING",
        "🔴 CRITICAL"
    )
| project TotalEvents, SuccessEvents, ApimEvents, SuccessRate = strcat(SuccessRate, "%"), ApimRoutingRate = strcat(ApimRoutingRate, "%"), AvgResponseTime, MaxResponseTime, HealthStatus
' --output table

## 📈 RESUMEN EJECUTIVO (últimas 6 horas)
az monitor log-analytics query -w $WORKSPACE_ID --analytics-query '
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.NETWORK" and Category == "ApplicationGatewayAccessLog"
| where TimeGenerated >= ago(6h)
| extend STATUS_CODE = toint(httpStatus_d), BACKEND_POOL = backendPoolName_s, RESPONSE_TIME = timeTaken_d
| where isnotempty(httpMethod_s) and isnotempty(STATUS_CODE) 
| extend IS_APIM_ROUTED = case(BACKEND_POOL contains "apim", true, false)
| summarize by TimeGenerated = bin(TimeGenerated, 1h)
| join (
    AzureDiagnostics
    | where ResourceProvider == "MICROSOFT.NETWORK" and Category == "ApplicationGatewayAccessLog"
    | where TimeGenerated >= ago(6h)
    | extend STATUS_CODE = toint(httpStatus_d), BACKEND_POOL = backendPoolName_s, RESPONSE_TIME = timeTaken_d
    | where isnotempty(httpMethod_s) and isnotempty(STATUS_CODE)
    | extend IS_APIM_ROUTED = case(BACKEND_POOL contains "apim", true, false)
    | summarize 
        HourlyRequests = count(),
        HourlySuccesses = countif(STATUS_CODE == 200), 
        HourlyApimRouted = countif(IS_APIM_ROUTED == true),
        HourlyAvgResponseTime = round(avg(RESPONSE_TIME), 1)
    by TimeGenerated = bin(TimeGenerated, 1h)
) on TimeGenerated
| project 
    Hour = TimeGenerated,
    TotalRequests = HourlyRequests,
    SuccessfulRequests = HourlySuccesses,
    ApimRoutedRequests = HourlyApimRouted, 
    AvgResponseTime = HourlyAvgResponseTime,
    SuccessRate = round((HourlySuccesses * 100.0) / HourlyRequests, 1),
    ApimRoutingRate = round((HourlyApimRouted * 100.0) / HourlyRequests, 1)
| order by Hour desc
' --output table

## 💡 TIPS DE USO:

# 1. Para monitoreo en tiempo real, ejecuta el health check cada 5-10 minutos
# 2. Para análisis de tendencias, usa el resumen ejecutivo
# 3. Para troubleshooting, usa la consulta con métricas adicionales
# 4. Ajusta los períodos de tiempo (ago(1h), ago(2h), etc.) según tus necesidades
# 5. Los valores 0.0 en AVG_RESP_TIME_APIM indican que no hubo routing a APIM para esa combinación

## 🚨 ALERTAS RECOMENDADAS:

# Alerta si Success Rate < 85%
# Alerta si AVG_RSP_TIME_APPGW > 2000ms  
# Alerta si APIM_ROUTING_RATE < 50% para requests /api/
# Alerta si no hay eventos en los últimos 15 minutos
