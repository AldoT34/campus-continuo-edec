# Auditoría de Seguridad y FinOps – Campus Continuo

**Proyecto:** Campus Continuo (Unidad III)  
**Institución:** Universidad EDEC  
**Autor:** Aldo Torres  
**Ambiente:** Desarrollo (`rg-campuscontinuo-dev`) y Producción Simulada (`prod`)

---

## 1. Revisión de Seguridad y Gobierno

| Dominio | Control Implementado | Estado | Evidencia / Verificación |
| :--- | :--- | :---: | :--- |
| **Identidad y Acceso (IAM)** | Uso de Identidades Administradas (*Managed Identities*) y asignación de permisos mínimos mediante RBAC (*Role-Based Access Control*) para la comunicación entre servicios. | Cumple | Definición en plantillas Bicep (`/infra`) sin credenciales estáticas. |
| **Gestión de Secretos** | Cero cadenas de conexión, contraseñas, tokens o llaves privadas incrustadas en código fuente, archivos de parámetros (`.bicepparam`), pipelines o capturas de pantalla. | Cumple | Revisión de repositorio completo, `.gitignore` y `/evidence`. |
| **Red y Exposición Pública** | Acceso restringido mediante endpoints HTTPS (TLS 1.2+) en Service Bus, Storage Account y aplicación; validación de reglas de firewall y políticas de región. | Cumple | Configuración de red en módulos Bicep y validación con Azure Policy. |
| **Protección de Datos** | Cifrado en reposo (*Encryption at Rest*) habilitado por defecto en Storage Account y Service Bus; bloqueo de eliminación accidental en recursos críticos con datos. | Cumple | Propiedades de cifrado activo y prueba de retención en `campus-fila`. |
| **Gobierno y Etiquetado** | Etiquetas obligatorias aplicadas a todos los recursos (`Environment`, `Owner`, `CostCenter`, `Application`, `DataClass`) y restricción de regiones permitidas (`eastus`). | Cumple | Validación mediante Azure Policy y despliegue `Succeeded`. |

---

## 2. Estimación de Costos Mensuales (FinOps)

### Supuestos Explícitos
* **Tipo de cambio de referencia:** 1 USD ≈ $20.00 MXN.
* **Carga operativa esperada:** ~80 solicitudes/hora en horario normal y picos de hasta 1,200 solicitudes/hora durante las primeras 2 horas de inscripción.
* **Presupuesto máximo autorizado por Dirección:** **$4,500.00 MXN / mes** para el ambiente de Producción.
* **Ambiente de Desarrollo (`dev`):** Desplegado con recursos de laboratorio / nivel gratuito o mínimo y apagado/eliminado fuera de ventanas de prueba.

### Comparativa Mensual: Desarrollo vs. Producción Simulada

| Servicio Azure | SKU / Configuración (Desarrollo) | Costo Est. Dev (MXN/mes) | SKU / Configuración (Producción Simulada) | Costo Est. Prod (MXN/mes) |
| :--- | :--- | :---: | :--- | :---: |
| **Azure Service Bus** | Standard (1 unidad de mensajería, pruebas puntuales) | $200.00 | Standard (1 unidad, ~150k operaciones/mes, detección de duplicados y DLQ) | $220.00 |
| **Cómputo (App / Functions)** | Plan Consumo / F1 Free (ejecución bajo demanda) | $0.00 | App Service Plan B2 / Functions Premium EP1 (baja latencia p95 < 2s) | $1,950.00 |
| **Persistencia de Estado y Documentos** | Storage Account Standard_LRS (GPv2, < 5 GB) | $25.00 | Storage Account Standard_ZRS / GRS (redundancia y respaldos RPO 15 min, 50 GB) | $380.00 |
| **Observabilidad (Monitor + App Insights + Log Analytics)** | Capa gratuita (ingesta < 5 GB/mes, 3 reglas de alerta métricas) | $30.00 | Log Analytics + Application Insights (retención 30 días, 15 GB/mes + alertas) | $750.00 |
| **Total Mensual Estimado** | | **$255.00 MXN** | | **$3,300.00 MXN** |

> **Resultado financiero:** El costo estimado de Producción (**$3,300.00 MXN/mes**) se mantiene **26.6% por debajo del límite autorizado de $4,500.00 MXN/mes**, dejando un margen de seguridad de **$1,200.00 MXN** para picos extraordinarios de inscripción.

---

## 3. Presupuesto y Alertas de Costo (Azure Cost Management)

Se define un presupuesto mensual de **$4,500.00 MXN** sobre el grupo de recursos productivo con tres umbrales de notificación automática:

| Umbral de Alerta | Monto (MXN) | Tipo de Medición | Destinatario | Acción Concreta del Equipo |
| :---: | :---: | :--- | :--- | :--- |
| **50%** | $2,250.00 | Gasto real acumulado | Líder Técnico / FinOps | Auditar el consumo diario por servicio en Cost Analysis y verificar que no existan recursos huérfanos o pruebas olvidadas encendidas. |
| **80%** | $3,600.00 | Gasto real o pronosticado | Operaciones y Arquitectura | Congelar despliegues no críticos, revisar tasa de ingesta de logs en Application Insights y activar muestreo (*sampling*) si la telemetría excede lo previsto. |
| **100%** | $4,500.00 | Gasto real o pronosticado | Dirección y Responsable de Cuenta | Detener/escalar a mínimo los entornos no productivos, aplicar el plan de optimización de emergencia y emitir reporte de causa raíz antes de autorizar ampliaciones. |

---

## 4. Optimizaciones Propuestas y Restricción Arquitectónica

### Optimizaciones FinOps
1. **Apagado y destrucción automatizada en Desarrollo (`dev`):** Ejecutar el pipeline de limpieza (`az group delete`) al concluir las sesiones de prueba y fuera de horario académico, reduciendo el gasto del ambiente de laboratorio en más de un 80%.
2. **Muestreo adaptativo (*Adaptive Sampling*) y políticas de retención en Log Analytics:** Configurar muestreo de telemetría rutinaria (manteniendo el 100% de errores y alertas de DLQ) y mover logs históricos mayores a 30 días hacia almacenamiento frío (*Archive Tier*), reduciendo el costo de observabilidad hasta en un 35%.

### ¿Qué requisito impide reducir más el costo?
No es viable migrar Azure Service Bus al nivel **Basic** (más económico) ni reducir la redundancia de almacenamiento o instancias de cómputo al mínimo absoluto debido a tres criterios críticos del negocio:
* **Detección de duplicados y Dead-Letter Queue (DLQ):** El nivel *Basic* de Service Bus no soporta detección nativa de duplicados ni temas/suscripciones avanzados necesarios para cumplir la regla de *"una solicitud repetida no debe generar dos trámites activos"* durante picos de 1,200 solicitudes/hora[span_0](start_span)[span_0](end_span).
* **Latencia p95 < 2 segundos en recepción:** Evitar el arranque en frío (*cold start*) durante las horas pico de inscripción requiere mantener capacidad cálida mínima en el componente receptor[span_1](start_span)[span_1](end_span).
* **Continuidad operativa (RTO 60 min / RPO 15 min):** Garantizar que ningún registro académico se pierda obliga a mantener redundancia de almacenamiento y respaldos frecuentes, lo cual fija un piso mínimo de inversión[span_2](start_span)[span_2](end_span).
