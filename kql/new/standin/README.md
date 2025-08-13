# Standin Mode API transaccionales
## Visión general
La consulta monitoriza un grupo priorizado de APIs y responde a tres
preguntas operativas:

1.	**¿Cuál es el % de errores (4xx / 5xx) de cada API en ventanas móviles de 5 min?**
     
     → **Er## Bloque 5 – Persistencia de fallo (5 min seguidos)
```kusto
// Paso 1: Flag básico usando ventana deslizante
| extend hasConsecutiveFailure = iif(
    windowsFailureActive + wf_p1 + wf_p2 + wf_p3 + wf_p4 >= 5, 1, 0)

// Paso 2: Contador simplificado (sin auto-referencia)
| extend consecutiveFailureCount = iif(
    windowsFailureActive == 1,
    1 + wf_p1 + wf_p2 + wf_p3 + wf_p4,
    0)

// Paso 3: Flag final basado en el contador
| extend standinModeActive = iif(consecutiveFailureCount >= 5, 1, 0)
```

**¿Qué hace?**

1. **hasConsecutiveFailure**: Detecta si hay al menos 5 minutos consecutivos en fallo (usando ventana deslizante).

2. **consecutiveFailureCount**: Cuenta exactamente cuántos minutos consecutivos lleva fallando la API usando suma directa:
   - Si `windowsFailureActive = 1` (falla actual): cuenta `1 + wf_p1 + wf_p2 + wf_p3 + wf_p4`
     - Ejemplo: Si falla ahora + 2 min previos → `1 + 1 + 1 + 0 + 0 = 3`
     - Ejemplo: Si falla ahora + 4 min previos → `1 + 1 + 1 + 1 + 1 = 5`
   - Si `windowsFailureActive = 0`: resetea el contador a 0

3. **standinModeActive**: Se activa cuando el contador alcanza o supera 5 minutos consecutivos.

**Nota técnica**: Usa suma directa de flags binarios (0/1) en lugar de lógica condicional anidada para mayor simplicidad y confiabilidad.

**Resultado**: `standinModeActive = 1` **solo durante los períodos de fallo sostenido** (≥5 min), y se desactiva automáticamente cuando el fallo termina.

### Diferencia clave vs. versión anterior
- **Antes**: Se activaba en todos los minutos que tuvieran "5 minutos consecutivos en la ventana" (problema de ventana deslizante)
- **Ahora**: Se activa solo durante períodos reales de fallo sostenido y proporciona el conteo exacto de duraciónUna API lleva 5 min seguidos por encima del 20 % de errores?**
    
    → **windowsFailureActive** (flag por minuto)
    
    → **standinModeActive** (flag de "5 min consecutivos")

3.	**¿TODAS las APIs del grupo critico están en esa situación al mismo tiempo?**

    → **standinModeAllApis**

El resultado es una tabla minuto × API con los tres flags, fácil de
gobernar desde alertas de Azure Monitor o dashboards.

2. **consecutiveFailureCount**: Cuenta exactamente cuántos minutos consecutivos lleva fallando la API:
   - Si `windowsFailureActive = 1`: suma 1 + el contador del minuto anterior (si también estaba fallando)
   - Si `windowsFailureActive = 0`: resetea el contador a 0

3. **standinModeActive**: Se activa cuando el contador alcanza o supera 5 minutos consecutivos.

**Resultado**: `standinModeActive = 1` **solo durante los períodos de fallo sostenido** (≥5 min), y se desactiva automáticamente cuando el fallo termina.

### Diferencia clave vs. versión anterior
- **Antes**: Se activaba en todos los minutos que tuvieran "5 minutos consecutivos en la ventana" (problema de ventana deslizante)
- **Ahora**: Se activa solo durante períodos reales de fallo sostenido y proporciona el conteo exacto de duración
     → **ErrPct**

2.	**¿Una API lleva 5 min seguidos por encima del 20 % de errores?**
    
    → **windowsFailureActive** (flag por minuto)
    
    → **standinModeActive** (flag de “5 min consecutivos”)

3.	**¿TODAS las APIs del grupo critico están en esa situación al mismo tiempo?**

    → **standinModeAllApis**

El resultado es una tabla minuto × API con los tres flags, fácil de
gobernar desde alertas de Azure Monitor o dashboards.

## Consulta de Azure Monitor

```kusto
// ─── Parámetros ─────────────────────────────────────────────
let standinApis = dynamic(["bye-functions-api","functions-api"]);
let periodStart = bin(ago(30m), 1m);
let periodEnd   = bin(now(),    1m);

// ─── 1 · Skeleton minuto × API ──────────────────────────────
let skeleton =
    range TimeBin from periodStart to periodEnd step 1m
    | mv-expand ApiName = standinApis
    | extend ApiName = tostring(ApiName)
    | project ApiName, TimeBin;

// ─── 2 · Métricas reales ────────────────────────────────────
let raw =
    ApiManagementGatewayLogs
    | where TimeGenerated between (periodStart .. periodEnd)
    | where Category == "GatewayLogs"
    | where ApiId in (standinApis)
    | project ApiName = tostring(ApiId),
             TimeBin  = bin(TimeGenerated,1m),
             ResponseCode = toint(ResponseCode)
    | summarize tot = count(),
                err = countif(ResponseCode between (400..599))
      by ApiName, TimeBin;

// ─── 3 · Skeleton + huecos a 0  ➜  tabla “Detail” ───────────
let Detail =
    skeleton
    | join kind=leftouter raw on ApiName, TimeBin
    | extend tot = coalesce(tot,0), err = coalesce(err,0)
    | sort by ApiName, TimeBin
    | serialize
    // ─ ventana móvil de 5 min
    | extend
        tot_p1 = iff(ApiName==prev(ApiName,1), prev(tot,1), 0),
        tot_p2 = iff(ApiName==prev(ApiName,2), prev(tot,2), 0),
        tot_p3 = iff(ApiName==prev(ApiName,3), prev(tot,3), 0),
        tot_p4 = iff(ApiName==prev(ApiName,4), prev(tot,4), 0),
        err_p1 = iff(ApiName==prev(ApiName,1), prev(err,1), 0),
        err_p2 = iff(ApiName==prev(ApiName,2), prev(err,2), 0),
        err_p3 = iff(ApiName==prev(ApiName,3), prev(err,3), 0),
        err_p4 = iff(ApiName==prev(ApiName,4), prev(err,4), 0)
    | extend
        Tot5m = tot + tot_p1 + tot_p2 + tot_p3 + tot_p4,
        Err5m = err + err_p1 + err_p2 + err_p3 + err_p4
    | extend                                    // ➊ primero ErrPct
    ErrPct = todouble(Err5m)*100.0 / iff(Tot5m==0,1,Tot5m)
    | extend                                    // ➋ luego el flag
    windowsFailureActive = iif(ErrPct >= 20, 1, 0)
    // ─ 5 min consecutivos en fallo
    | extend
        wf_p1 = iff(ApiName==prev(ApiName,1), prev(windowsFailureActive,1), 0),
        wf_p2 = iff(ApiName==prev(ApiName,2), prev(windowsFailureActive,2), 0),
        wf_p3 = iff(ApiName==prev(ApiName,3), prev(windowsFailureActive,3), 0),
        wf_p4 = iff(ApiName==prev(ApiName,4), prev(windowsFailureActive,4), 0)
    | extend
        // Flag básico: hay 5+ minutos consecutivos
        hasConsecutiveFailure = iif(
            windowsFailureActive + wf_p1 + wf_p2 + wf_p3 + wf_p4 >= 5, 1, 0)
    | extend
        // Contador simplificado: cuenta hacia adelante desde el inicio del fallo
        consecutiveFailureCount = iif(
            windowsFailureActive == 1,
            1 + wf_p1 + wf_p2 + wf_p3 + wf_p4,
            0)
    | extend
        // Flag final: activo cuando supera el umbral
        standinModeActive = iif(consecutiveFailureCount >= 5, 1, 0);

// ─── 4 · ¿Todas las APIs fallan simultáneamente? ────────────
let AllFail =
    Detail
    | summarize APIsInFailure = dcountif(ApiName, standinModeActive == 1)
              by TimeBin
    | extend standinModeAllApis =
             iif(APIsInFailure == array_length(standinApis), 1, 0)
    | project TimeBin, standinModeAllApis;

// ─── 5 · Resultado final ────────────────────────────────────
Detail
| join kind=leftouter AllFail on TimeBin
| project TimeBin, ApiName,
          Tot5m, Err5m, ErrPct,
          windowsFailureActive, consecutiveFailureCount, standinModeActive,
          standinModeAllApis
| order by TimeBin asc, ApiName asc
```

## Bloque 0 – Parámetros
```kusto
let standinApis = dynamic(["bye-functions-api","functions-api"]);
let periodStart = bin(ago(30m), 1m);
let periodEnd   = bin(now(),    1m);
```

* ¿Qué hace?
    
    * Declara el conjunto de APIs críticas que queremos vigilar (standinApis).
    * Fija un horizonte de análisis: los últimos 30 minutos, redondeado al minuto (periodStart … periodEnd).
* ¿Por qué?

    * Así filtramos el ruido de otras APIs que no participan en el mecanismo de contingencia.
    * La ventana temporal acotada mantiene la consulta rápida y predecible, sin recorrer volúmenes de logs innecesarios en cada evaluación.

## Bloque 1 – Skeleton (malla de tiempo × API)

```kusto
range TimeBin from periodStart to periodEnd step 1m
| mv-expand ApiName = standinApis
```

* ¿Qué hace?
- Genera una fila por cada minuto y por cada API.
    ⇒ estructura completa y continua (≈ 30 min × 2 APIs = 60 filas).

¿Por qué? 
- Nos aseguramos de no perder minutos sin tráfico (si no hay trafico se rellenan con 0) para que el cálculo de ventanas sea exacto.

## Bloque 2 – Métricas reales

```kusto
ApiManagementGatewayLogs … | summarize tot, err by ApiName, TimeBin
```

* tot – peticiones totales en el minuto.
* err – peticiones con 4xx / 5xx (fallos funcionales o técnicos).

* El filtrado previo (Category == "GatewayLogs" y el mismo rango temporal)
    * evita leer datos irrelevantes.

## Bloque 3 – Detail (join + huecos)

```kusto
skeleton
| join kind=leftouter raw …
| extend tot = coalesce(tot,0), err = coalesce(err,0)
```
* ¿Qué hace?
    * Une la malla con los datos reales; donde falta tráfico
    * inserta tot = 0, err = 0.
	* serialize + sort – Obliga a que cada API quede estrictamente ordenada; imprescindible para prev().

**Nota:** “Skeleton” no es una palabra reservada de KQL.Es un nombre de variable que damos a una tabla artificial / plantilla que contiene —por diseño— todas las combinaciones de tiempo y dimensión. En este caso “plantilla vacía” minuto × API

**Nota:**  En la consulta **Detail** es simplemente el nombre de
una tabla intermedia (una variable let) que reúne todo lo siguiente
en un solo paso:

1.	Estructura completa (minuto × API):
Parte del skeleton —la malla que garantiza una fila por cada minuto y
por cada API del grupo—, de modo que nunca haya huecos temporales.

2.	Métricas reales con huecos rellenados:
Hace un leftouter join con los conteos reales (raw) y rellena con
ceros (tot = 0, err = 0) cuando no hubo tráfico. Así los cálculos de ventana no se rompen.

3.	KPIs de calidad
Calcula, para esa fila (API + minuto), el tráfico en la ventana móvil
de 5 min (Tot5m), los errores (Err5m) y el porcentaje (ErrPct).

4.	Flags de error:

- windowsFailureActive → indica que en la ventana de 5 min el
porcentaje de error ≥ 20 %.
- standinModeActive  → indica que la API lleva 5 minutos
consecutivos en esa condición.

Detail es el dataset enriquecido por API y minuto.
Se utiliza como base para dos cosas:
- Reporting / dashboards: Se proyecta al final para mostrar la
información detallada de cada servicio.
- Agregación global: otro bloque (AllFail) resume Detail
por minuto para saber si todas las APIs están fallando a la vez.

**¿Para qué se usa?**

1.	**Rellenar huecos:**
    - Al hacer leftouter join con los contadores reales (raw), si en un minuto una API no recibió tráfico, la fila sigue existiendo con tot = 0, err = 0.
Esto evita “agujeros” que romperían el cálculo de ventanas (prev()).
2.	**Uniformidad temporal:**
    - Todas las APIs se evalúan con la misma rejilla de 1 minuto; así los indicadores son comparables y las alertas no quedan en Missing data.
3.	**Coste mínimo:**
 - El skeleton se crea totalmente en memoria, sin tocar la tabla de logs.

## Bloque 4 – Ventana móvil y flag inmediato

1.	**Rolling sums (5 min)**
    - Suma el minuto actual + 4 anteriores (tot_p1…p4, err_p1…p4) 
    
    → Tot5m, Err5m.
2.	**ErrPct**
    - Calcula ErrPct = Err5m / Tot5m * 100

3.	**windowsFailureActive**
    - Flag = 1 si ErrPct ≥ 20 % en esa ventana deslizante.

## Bloque 5 – Persistencia de fallo (5 min seguidos)
```kusto
standinModeActive =
  iif(windowsFailureActive + wf_p1 + … + wf_p4 == 5, 1, 0)
```

**¿Qué hace?**

- Verifica que el flag inmediato sea 1 en los 5 minutos consecutivos (actual + 4 previos).
- Resultado – standinModeActive = 1 cuando la API lleva 5 min seguidos en “fallando”.

### Diferencia clave
- windowsFailureActive detecta un pico de 5 min con 20 % de errores.
- standinModeActive exige persistencia (5 picos consecutivos).

## Bloque 6 – Sincronía entre APIs

```kusto
summarize APIsInFailure = dcountif(ApiName, standinModeActive == 1)
       by TimeBin
standinModeAllApis = (APIsInFailure == array_length(standinApis))
```
¿Que hace?
    
- Recuenta cuántas APIs están en standinModeActive = 1.
- standinModeAllApis = 1 sólo si el 100 % de las APIs prioritarias llevan 5 min caídas.

## Bloque 7 – Salida final

```kusto
project TimeBin, ApiName, Tot5m, Err5m, ErrPct,
        windowsFailureActive, consecutiveFailureCount, standinModeActive, standinModeAllApis
| order by TimeBin asc, ApiName asc
```
¿Que hace?

Proyecta las columnas finales incluyendo la nueva métrica `consecutiveFailureCount` que proporciona visibilidad exacta sobre la duración de los fallos.

| Columna | Tipo | Cómo se calcula | Qué significa / Cómo se usa |
|---------|------|-----------------|----------------------------|
| TimeBin | datetime | Minuto redondeado (bin(TimeGenerated, 1m)). | Marca el intervalo temporal (minuto UTC) al que pertenecen las métricas. Todas las demás cifras se refieren exactamente a ese minuto. |
| ApiName | string | Valor de ApiId convertido a texto. | Identifica la API dentro del conjunto prioritario (standinApis). Permite filtrar, agrupar o hacer split-by en las alertas. |
| Tot5m | long | Suma de las peticiones del minuto actual + 4 anteriores.tot + tot_p1 + … + tot_p4 | Volumen de tráfico de la API en la ventana móvil de 5 min. Útil para contextualizar el % de error (no es lo mismo 30 % sobre 10 req que sobre 10 000). |
| Err5m | long | Suma de los errores 4xx + 5xx en la misma ventana.err + err_p1 + … + err_p4 | Número absoluto de operaciones fallidas en los últimos 5 min. |
| ErrPct | double (%) | (Err5m / Tot5m) * 100, con división protegida si Tot5m = 0. | Indicador clave de calidad. Mide el porcentaje de fallos en la ventana móvil. Una alerta básica podría dispararse cuando ErrPct ≥ 20 %. |
| windowsFailureActive | int (0/1) | 1 si ErrPct ≥ 20 %; de lo contrario 0. Evaluado minuto a minuto. | Flag instantáneo: señala que la API está fuera de SLA en este momento (el 20 % de errores se alcanzó en la ventana de 5 min que termina en TimeBin). |
| consecutiveFailureCount | int | Cuenta exacta de minutos consecutivos en fallo. Se incrementa cuando windowsFailureActive=1 y se resetea a 0 cuando windowsFailureActive=0. | Métrica de duración: indica exactamente cuántos minutos consecutivos lleva fallando la API. Útil para dashboards y análisis de tendencias. |
| standinModeActive | int (0/1) | 1 cuando consecutiveFailureCount >= 5; 0 en caso contrario. | Fallo sostenido: la API está actualmente en un período de fallo de 5+ minutos consecutivos. Se activa al alcanzar 5 min y se desactiva cuando el fallo termina. |
| standinModeAllApis | int (0/1) | Para cada minuto, se cuenta cuántas APIs tienen standinModeActive = 1.Es 1 solo si ese número iguala el tamaño de standinApis. | Flag global de contingencia. Significa que todas las APIs críticas están actualmente en fallo sostenido (5+ min consecutivos). |


## Resumen General
| Flag | Ámbito | Lógica | Cuándo vale 1 |
|------|--------|--------|---------------|
| windowsFailureActive | por API · minuto | compara el % de errores (4xx + 5xx) en la ventana móvil de 5 min (minuto actual + 4 previos) | Si el error ≥ 20 % en esa ventana —indica que el API está "en rojo" ahora mismo. |
| consecutiveFailureCount | por API · minuto | cuenta exacta de minutos consecutivos en fallo; se incrementa si windowsFailureActive=1 y se resetea si windowsFailureActive=0 | Valor numérico (0, 1, 2, 3...) que indica cuántos minutos consecutivos lleva fallando la API. |
| standinModeActive | por API · minuto | se activa cuando consecutiveFailureCount >= 5 | Cuando la API está actualmente en un período de fallo sostenido de 5+ minutos consecutivos. |
| standinModeAllApis | global · minuto | cuenta cuántas APIs cumplen standinModeActive = 1 y las compara con el total de standinApis | Vale 1 sólo si todas las APIs de la lista están actualmente en fallo sostenido al mismo tiempo. |

