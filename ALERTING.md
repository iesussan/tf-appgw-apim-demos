
# 🔵 Azure Application Gateway – Alertas basadas en métricas

| **Métrica**                    | **Descripción**                                     | **Condición de alerta recomendada**                       | **Motivo**                                                       |
| ------------------------------ | --------------------------------------------------- | --------------------------------------------------------- | ---------------------------------------------------------------- |
| `Unhealthy backend host count` | Número de instancias backend en estado no saludable | `> 0` durante 5–10 min                                    | Indica que un backend está caído o no responde como se espera    |
| `Current Connections`          | Número actual de conexiones abiertas                | Pico > `valor base histórico x 2`                         | Puede indicar tráfico anómalo o ataque                           |
| `Failed Requests`              | Número de solicitudes que fallaron                  | `> 0` sostenido (dependiendo del patrón normal)           | Señal de mal funcionamiento de backend o reglas mal configuradas |
| `Total Requests`               | Cantidad total de solicitudes recibidas             | Cambios bruscos, caída súbita (>70% comparado a promedio) | Caídas inesperadas del tráfico por error general                 |
| `Throughput`                   | Bytes por segundo procesados                        | Caída >70% comparado a la media histórica                 | Indica caída de tráfico, posible interrupción                    |
| `Capacity units`               | Uso del recurso asignado                            | `> 70%` durante más de 15 minutos                         | Riesgo de saturación si se mantiene alto                         |

---

# 🟢 Azure API Management (APIM) – Alertas basadas en métricas

| **Métrica**             | **Descripción**                                                  | **Condición de alerta recomendada**             | **Motivo**                                                                |
| ----------------------- | ---------------------------------------------------------------- | ----------------------------------------------- | ------------------------------------------------------------------------- |
| `Failed Requests`       | Número de solicitudes que fallaron                               | `> 0` sostenido (ajustable según patrón normal) | Indica errores frecuentes en el backend o en políticas de APIM            |
| `Capacity`              | Porcentaje de uso de capacidad (unidades de escalado consumidas) | `> 80%` sostenido por 10–15 min                 | Previene sobrecarga y problemas de escalabilidad                          |
| `Total Requests`        | Número de solicitudes procesadas                                 | Caída súbita o cambio abrupto >70%              | Puede indicar caída completa o error de routing                           |
| `Backend latency`       | Tiempo promedio de respuesta del backend                         | `> 1000 ms` sostenido                           | Indica lentitud o sobrecarga en el backend                                |
| `Gateway errors`        | Errores del gateway de APIM (e.g. timeouts, errores de red)      | `> 0` durante 5 min                             | Problemas internos de APIM o conectividad                                 |
| `Unauthorized requests` | Requiere que se estén aplicando políticas de autorización        | `pico repentino > base histórica + 50%`         | Puede indicar intentos maliciosos o errores de configuración de seguridad |

---

# ✅ Paso a paso para configurar alertas en el portal de Azure

## 1. Ingresar a Azure Monitor

* Entra al portal: [https://portal.azure.com](https://portal.azure.com)
* Busca e ingresa al recurso **Monitor** en la barra de búsqueda.

## 2. Crear una regla de alerta

1. En el panel de Azure Monitor, selecciona **"Alerts"** > **"+ Create"** > **"Alert rule"**.
2. En **Scope**, selecciona el recurso (API Management o Application Gateway).
3. En **Condition**, haz clic en **"Add condition"** y elige la métrica deseada (por ejemplo, `Failed Requests`).
4. Configura la condición:

   * Operador (e.g., Greater Than)
   * Umbral (e.g., 0, 70, 1000)
   * Agregación (e.g., Average, Total)
   * Granularidad (e.g., 5 minutos)
5. En **Action group**, selecciona uno existente o crea uno nuevo:

   * Puede enviar notificaciones por email, SMS, webhook o ejecutar Logic Apps.
6. En **Alert rule details**:

   * Nombre de la alerta
   * Severidad (1–4, siendo 1 la más crítica)
   * (Opcional) Etiquetas para clasificación
7. Clic en **"Create alert rule"**.

## 3. Monitoreo

* Puedes revisar las alertas activas desde Azure Monitor > **Alerts** > pestaña **Fired**.
* Las métricas pueden ser vistas desde la pestaña **Metrics** del recurso correspondiente.

---


1. Crear Workspace de Azure monitor ASociado a workspace de log analytics


