# =============================================================================
# COMANDOS ÚTILES PARA MONITOREO CONTINUO - LOG ANALYTICS
# Marco Villarreal - Application Gateway + APIM Integration
# =============================================================================

## 🎯 WORKSPACE INFORMATION
WORKSPACE_ID="c7791757-b4e0-4a33-876a-a4db41840197"
APPGW_IP="4.155.134.96"

## 📊 CONSULTAS KQL RÁPIDAS (VÍA AZ CLI)

### ✅ Ver requests exitosos recientes (últimos 10 minutos)
az monitor log-analytics query -w $WORKSPACE_ID --analytics-query "
AzureDiagnostics 
| where ResourceProvider == 'MICROSOFT.NETWORK' and Category == 'ApplicationGatewayAccessLog' 
| where TimeGenerated >= ago(10m) and httpStatus_d == 200
| extend requestUri = requestUri_s, backendPoolName = backendPoolName_s
| project TimeGenerated, requestUri, backendPoolName, httpStatus_d
| order by TimeGenerated desc
" --output table

### 🎯 Monitorear endpoints principales específicamente
az monitor log-analytics query -w $WORKSPACE_ID --analytics-query "
AzureDiagnostics 
| where ResourceProvider == 'MICROSOFT.NETWORK' and Category == 'ApplicationGatewayAccessLog' 
| where TimeGenerated >= ago(30m)
| where requestUri_s in ('/api/hello', '/api/bye', '/functions/api/hello', '/bye/api/bye')
| extend 
  endpoint = requestUri_s,
  status = toint(httpStatus_d),
  backend = backendPoolName_s,
  routingFlow = case(
    backendPoolName_s contains 'apim' and httpStatus_d == 200, 'AppGW→APIM→Function ✅',
    backendPoolName_s contains 'apim', 'AppGW→APIM ❌',
    'Other'
  )
| project TimeGenerated, endpoint, status, backend, routingFlow
| order by TimeGenerated desc
" --output table

### 📈 Estadísticas de rendimiento (últimas 2 horas)
az monitor log-analytics query -w $WORKSPACE_ID --analytics-query "
AzureDiagnostics 
| where ResourceProvider == 'MICROSOFT.NETWORK' and Category == 'ApplicationGatewayAccessLog' 
| where TimeGenerated >= ago(2h)
| summarize 
  TotalRequests = count(),
  SuccessCount = countif(httpStatus_d == 200),
  ErrorCount = countif(httpStatus_d >= 400),
  AvgResponseTime = avg(timeTaken_d),
  MaxResponseTime = max(timeTaken_d),
  ApimRequests = countif(backendPoolName_s contains 'apim'),
  VMRequests = countif(backendPoolName_s contains 'vm')
| extend SuccessRate = round((SuccessCount * 100.0) / TotalRequests, 2)
" --output table

### 🔍 Detectar problemas (últimos 30 minutos)
az monitor log-analytics query -w $WORKSPACE_ID --analytics-query "
AzureDiagnostics 
| where ResourceProvider == 'MICROSOFT.NETWORK' and Category == 'ApplicationGatewayAccessLog' 
| where TimeGenerated >= ago(30m) and httpStatus_d >= 400
| extend requestUri = requestUri_s, status = toint(httpStatus_d), backend = backendPoolName_s
| extend problemType = case(
  status == 404, '⚠️ NOT FOUND',
  status >= 500, '💥 SERVER ERROR', 
  status >= 400, '❌ CLIENT ERROR',
  '❓ OTHER'
)
| project TimeGenerated, requestUri, status, problemType, backend
| order by TimeGenerated desc
" --output table

## 🚀 COMANDOS DE GENERACIÓN DE TRÁFICO

### Generar tráfico de prueba rápido
curl -s "http://$APPGW_IP/api/hello" && echo " -> API Hello test"
curl -s "http://$APPGW_IP/api/bye" && echo " -> API Bye test" 
curl -s "http://$APPGW_IP/functions/api/hello" && echo " -> Functions Hello test"
curl -s "http://$APPGW_IP/bye/api/bye" && echo " -> Bye Function test"

### Generar múltiples requests para testing
for i in {1..5}; do
  curl -s "http://$APPGW_IP/api/hello" > /dev/null && echo "Request $i to /api/hello completed"
  sleep 2
done

### Test de diferentes User-Agents
curl -H "User-Agent: MonitoringBot/1.0" "http://$APPGW_IP/api/hello"
curl -H "User-Agent: HealthCheck/2.0" "http://$APPGW_IP/api/bye"

## 📋 ARCHIVOS DE CONSULTA DISPONIBLES

### Para Azure Portal / Log Analytics Workspace:
# - APPLICATION_INSIGHTS_VALIDATED_QUERY.kql (Consulta principal validada)
# - APPLICATION_INSIGHTS_UNIFIED_QUERY.kql (Consulta unificada corregida) 
# - RECENT_REQUESTS_QUERY.kql (Para requests recientes con análisis)
# - ENDPOINTS_ANALYSIS_QUERY.kql (Para análisis específico de endpoints)

## 🔧 COMANDOS ÚTILES ADICIONALES

### Ver logs en tiempo real (ejecutar cada pocos minutos)
watch -n 60 "az monitor log-analytics query -w $WORKSPACE_ID --analytics-query \"AzureDiagnostics | where ResourceProvider == 'MICROSOFT.NETWORK' and TimeGenerated >= ago(5m) | project TimeGenerated, requestUri_s, httpStatus_d, backendPoolName_s | order by TimeGenerated desc | take 10\" --output table"

### Verificar conectividad básica
ping -c 3 $APPGW_IP
curl -I "http://$APPGW_IP/api/hello"

### Generar reporte resumido
echo "=== APPLICATION GATEWAY HEALTH CHECK ===" 
echo "Time: $(date)"
echo "AppGW IP: $APPGW_IP"
echo ""
echo "API Hello Status:"
curl -s -o /dev/null -w "Status: %{http_code} | Time: %{time_total}s\n" "http://$APPGW_IP/api/hello"
echo ""
echo "API Bye Status:" 
curl -s -o /dev/null -w "Status: %{http_code} | Time: %{time_total}s\n" "http://$APPGW_IP/api/bye"
echo ""
echo "=== END HEALTH CHECK ==="

## 💡 TIPS DE USO

# 1. Para monitoreo continuo, usa el archivo LOGANALYTICS_FEED.sh para generar tráfico
# 2. Ejecuta las consultas KQL en Azure Portal para análisis visual
# 3. Los logs tienen ~2-5 minutos de delay
# 4. Usa los comandos az CLI para verificación rápida desde terminal
# 5. Para alertas, configura Azure Monitor Alerts basadas en las consultas KQL

## 🎯 NEXT STEPS

# 1. Configurar Azure Monitor Alerts para notificaciones automáticas
# 2. Crear dashboard en Azure Portal con las métricas principales  
# 3. Implementar health checks automatizados
# 4. Configurar retention policy para logs según necesidades
