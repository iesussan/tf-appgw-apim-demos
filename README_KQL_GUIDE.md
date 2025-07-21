# 📊 KQL QUERIES GUIDE - Application Gateway + APIM Monitoring
**Marco Villarreal | Azure AppGW + APIM Integration**

*¡Sí, creé muchas queries! 😅 Esta guía te ayuda a saber cuál usar cuándo.*

---

## 🎯 **QUERIES POR PROPÓSITO**

### **Para empezar rápido - USA ESTOS:**

| **📁 Archivo** | **🎯 Para qué sirve** | **⏱️ Cuándo usarlo** |
|---|---|---|
| `SIMPLE_AGGREGATED_QUERY.kql` | **El formato exacto que pediste** | ✅ **EMPEZAR AQUÍ** - Para tu reporte básico |
| `LOGANALYTICS_FEED.sh` | **Genera tráfico de prueba** | ✅ **USAR SIEMPRE** - Para tener datos que analizar |
| `MONITORING_COMMANDS.md` | **Comandos CLI listos** | ✅ **COMANDOS RÁPIDOS** - Copy/paste directo |

---

## 📚 **TODAS LAS QUERIES EXPLICADAS**

### **🟢 NIVEL BÁSICO - Para comenzar**

#### **1. `SIMPLE_AGGREGATED_QUERY.kql`** ⭐ **RECOMENDADO**
```
HTTP_METHOD | STATUS_CODE | TOTAL_APPGW_EVENTS | TOTAL_APIM_EVENTS | AVG_RSP_TIME_APPGW | AVG_RESP_TIME_APIM
GET         | 200         | 17                 | 11                | 0.1                | 0.2
```
- **✅ USA ESTE:** Para el formato exacto que pediste
- **🎯 Propósito:** Agregaciones básicas AppGW → APIM
- **⏱️ Tiempo:** Datos de última 1 hora

#### **2. `APPLICATION_INSIGHTS_VALIDATED_QUERY.kql`**
- **✅ USA ESTE:** Para análisis detallado request por request
- **🎯 Propósito:** Ver cada request individual con categorización
- **⏱️ Tiempo:** Datos de últimas 24 horas
- **📊 Output:** Lista de requests con análisis de routing

#### **3. `RECENT_REQUESTS_QUERY.kql`**
- **✅ USA ESTE:** Para validar que tu script de tráfico funcione
- **🎯 Propósito:** Ver requests de los últimos 10 minutos con análisis
- **⏱️ Tiempo:** Últimos 10 minutos
- **🧪 Perfecto para:** Testing después de ejecutar `LOGANALYTICS_FEED.sh`

### **🟡 NIVEL INTERMEDIO - Para análisis profundo**

#### **4. `CIRCUIT_MONITORING_QUERY.kql`**
- **✅ USA ESTE:** Para monitoreo completo con health indicators
- **🎯 Propósito:** Análisis completo con métricas de salud del circuito
- **📊 Output:** Incluye health status, routing rates, breakdown por endpoints
- **👨‍💼 Para:** Reportes gerenciales y dashboards

#### **5. `PIPE_SEPARATED_QUERY.kql`**
- **✅ USA ESTE:** Si necesitas formato pipe-separated específico
- **🎯 Propósito:** Igual que SIMPLE pero con formato `|` incluido en output
- **📄 Para:** Exportar a CSV o parsing automático

### **🔴 NIVEL AVANZADO - Para producción**

#### **6. `PRODUCTION_AGGREGATED_QUERY.kql`**
- **✅ USA ESTE:** Cuando tengas datos reales de APIM disponibles
- **🎯 Propósito:** Correlación real entre AppGW y APIM
- **🚀 Para:** Ambiente de producción con logging completo de APIM
- **⚠️ Nota:** Requiere que APIM tenga diagnostic settings configurados

#### **7. `AGGREGATED_MONITORING_QUERY.kql`**
- **✅ USA ESTE:** Para análisis estadístico avanzado
- **🎯 Propósito:** Métricas detalladas con breakdown por tipo de endpoint
- **📈 Para:** Análisis de performance y optimización

---

## 🚀 **ARCHIVOS DE SOPORTE**

### **Scripts y Comandos**
| **📁 Archivo** | **🎯 Para qué sirve** |
|---|---|
| `LOGANALYTICS_FEED.sh` | **Script de tráfico** - Genera requests de prueba |
| `MONITORING_COMMANDS.md` | **Comandos CLI** - Copy/paste para usar queries desde terminal |
| `AGGREGATION_COMMANDS.md` | **Comandos agregaciones** - Específicos para reportes de métricas |

### **Queries de diagnóstico**
| **📁 Archivo** | **🎯 Para qué sirve** |
|---|---|
| `DIAGNOSTIC_TABLES_QUERY.kql` | **Diagnóstico** - Ver qué tablas tienes disponibles |
| `ENDPOINTS_ANALYSIS_QUERY.kql` | **Análisis específico** - Solo para /api/hello y /api/bye |
| `APPLICATION_INSIGHTS_UNIFIED_QUERY.kql` | **Correlación AppGW+APIM** - Para cuando tengas ambos logs |

---

## 🎯 **FLUJO DE TRABAJO RECOMENDADO**

### **🚀 Quick Start (5 minutos):**
1. **Ejecuta:** `./LOGANALYTICS_FEED.sh` (genera tráfico)
2. **Espera:** 2-3 minutos 
3. **Usa:** `SIMPLE_AGGREGATED_QUERY.kql` (tu formato solicitado)

### **📊 Análisis completo (15 minutos):**
1. **Ejecuta:** `LOGANALYTICS_FEED.sh` varias veces
2. **Usa:** `RECENT_REQUESTS_QUERY.kql` (validar tráfico)
3. **Usa:** `CIRCUIT_MONITORING_QUERY.kql` (análisis profundo)
4. **Usa:** Commands de `MONITORING_COMMANDS.md`

### **🏭 Setup Producción:**
1. **Configura:** APIM diagnostic settings
2. **Usa:** `PRODUCTION_AGGREGATED_QUERY.kql`
3. **Automatiza:** Commands de `AGGREGATION_COMMANDS.md`

---

## 🎯 **CHEAT SHEET - ¿Cuál usar cuándo?**

| **🤔 Necesito...** | **📁 Usa este archivo** |
|---|---|
| **El formato exacto que pediste** | `SIMPLE_AGGREGATED_QUERY.kql` ⭐ |
| **Generar tráfico de prueba** | `LOGANALYTICS_FEED.sh` |
| **Ver requests individuales** | `APPLICATION_INSIGHTS_VALIDATED_QUERY.kql` |
| **Monitoreo en tiempo real** | `RECENT_REQUESTS_QUERY.kql` |
| **Dashboard completo** | `CIRCUIT_MONITORING_QUERY.kql` |
| **Comandos desde terminal** | `MONITORING_COMMANDS.md` |
| **Para ambiente producción** | `PRODUCTION_AGGREGATED_QUERY.kql` |
| **Troubleshooting** | `DIAGNOSTIC_TABLES_QUERY.kql` |

---

## 💡 **TIPS RÁPIDOS**

- **🎯 90% de las veces vas a usar:** `SIMPLE_AGGREGATED_QUERY.kql`
- **🚀 Para testing:** Siempre ejecuta `LOGANALYTICS_FEED.sh` primero
- **⏱️ Los logs tardan:** 2-5 minutos en aparecer en Log Analytics
- **🔧 Para debugging:** Usa `MONITORING_COMMANDS.md` con az CLI
- **📊 Para reportes:** `CIRCUIT_MONITORING_QUERY.kql` tiene todo

---

## 🎉 **RESUMEN EJECUTIVO**

**Marco, realísticamente solo necesitas 3 archivos:**

1. **`SIMPLE_AGGREGATED_QUERY.kql`** ← Tu formato exacto ⭐
2. **`LOGANALYTICS_FEED.sh`** ← Para generar tráfico 🚀  
3. **`MONITORING_COMMANDS.md`** ← Para comandos rápidos 📋

**Los demás son variaciones avanzadas para casos específicos.** 

*¡Perdón por el exceso de queries! 😅 Pero ahora tienes opciones para cualquier escenario posible.* 🎊
