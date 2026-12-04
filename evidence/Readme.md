# Registro de Evidencias y Pruebas de Aceptación – Campus Continuo

**Proyecto:** Campus Continuo (Unidad III)  
**Institución:** Universidad EDEC  
**Autor:** Aldo Torres  

En cumplimiento con la **Regla de Evidencia** del proyecto, cada captura incluida en este directorio documenta: **qué se probó, qué resultado se esperaba, qué ocurrió y qué decisión se tomó**.

---

## 1. Catálogo de Evidencias

### Evidencia 01: Validación Estática y Linter de Bicep en CI/CD
* **Archivo:** `github-actions-validate-bicep.jpg`
* **Qué se probó:** Ejecución automática del flujo de integración continua (`validate-bicep`) en GitHub Actions al actualizar `main.bicep` para compilar la plantilla y verificar reglas de sintaxis y buenas prácticas (*lint*).
* **Resultado esperado:** Compilación exitosa sin errores de sintaxis ni credenciales expuestas antes de permitir cualquier despliegue.
* **Qué ocurrió:** El job `validate-bicep` finalizó correctamente en 14 segundos (`Succeeded`), mostrando únicamente una advertencia menor no bloqueante.
* **Decisión tomada:** Mantener la validación estática como puerta obligatoria (*gate*) en cada *push* o *Pull Request* hacia la rama `main`.

---

### Evidencia 02: Análisis de Impacto (`what-if`) para Producción Simulada
* **Archivo:** `azure-prod-whatif.jpg`
* **Qué se probó:** Simulación previa de cambios mediante `az deployment group what-if` sobre el grupo de recursos productivo simulado (`rg-campuscontinuo-prod`) utilizando parámetros de producción.
* **Resultado esperado:** Identificación exacta de los recursos a crear sin eliminar recursos existentes ni aplicar cambios reales, detectando dependencias entre módulos.
* **Qué ocurrió:** Azure ARM reportó `Resource changes: 12 to create` y mostró 2 diagnósticos `NestedDeploymentShortCircuited` en los módulos `deploy-app-prod` y `deploy-governance-prod` debido a referencias dinámicas (`reference()`) que solo se evalúan en tiempo de ejecución.
* **Decisión tomada:** Documentar el comportamiento esperado del corto circuito en despliegues anidados y exigir revisión humana del reporte `what-if` antes de liberar cambios a producción.

---

### Evidencia 03: Despliegue Reproducible del Ambiente de Desarrollo
* **Archivo:** `Despliegue De Infraestructura.jpg`
* **Qué se probó:** Aprovisionamiento completo de la infraestructura modular en Azure (`rg-campuscontinuo-dev`, región `eastus`) mediante Azure CLI y plantillas Bicep con parámetros de desarrollo.
* **Resultado esperado:** Creación idempotente de todos los módulos (red, mensajería, almacenamiento, observabilidad y gobierno) con estado final `Succeeded`.
* **Qué ocurrió:** La salida JSON de ARM confirmó `"provisioningState": "Succeeded"` para `rg-campuscontinuo-dev`, desplegando correctamente los espacios de trabajo de Log Analytics, Application Insights, grupos de acción, alertas y Service Bus.
* **Decisión tomada:** Establecer esta plantilla parametrizada como línea base única para reconstruir el entorno de desarrollo desde cero cuando sea necesario.

---

### Evidencia 04: Configuración de Reglas de Alerta en Azure Monitor
* **Archivos:** `Reglas De Monitoreo.jpg` / `Monitoreo Y Alertas.jpg`
* **Qué se probó:** Despliegue y activación de las tres reglas de alerta operativas vinculadas a Application Insights y al espacio de nombres de Service Bus.
* **Resultado esperado:** Tres alertas habilitadas cubriendo latencia de solicitudes, acumulación de mensajes activos en cola y aparición de mensajes en la cola de mensajes fallidos (DLQ).
* **Qué ocurrió:** Azure Monitor registró activas las reglas `alt-01-latencia-campu...` (`requests/duration > 20...`, Gravedad 2), `alt-02-cola-campusco...` (`ActiveMessages > 100`, Gravedad 1) y `alt-03-dlq-campuscont...` (`DeadletteredMessage...`, Gravedad 2).
* **Decisión tomada:** Asignar propietarios operativos y runbooks de respuesta rápida ante cada alerta para cumplir el compromiso de atención a mensajes fallidos en menos de 24 horas.

---

### Evidencia 05: Configuración de Cola `campus-fila` y Retención sin Consumidor
* **Archivo:** `Configuración de la cola.jpg`
* **Qué se probó:** Verificación de propiedades de la cola `campus-fila` en `sb-campuscontinuo-dev` y comportamiento de retención cuando el consumidor está detenido.
* **Resultado esperado:** Cola activa con detección de duplicados habilitada (ventana de 10 minutos), retención segura de mensajes recibidos y cero errores de servidor.
* **Qué ocurrió:** La vista general confirmó `Estado: Active`, `Detección de duplicados: Enabled` (`10 MINUTOS`), `Active: 1 MENSAJES` y `Mensajes fallidos: 0`, reflejando en las gráficas de métricas el ingreso sin pérdida mientras no hay consumidor activo.
* **Decisión tomada:** Confirmar el desacoplamiento asíncrono entre la recepción HTTP y el procesamiento posterior, tolerando caídas temporales del consumidor.

---

### Evidencia 06: Prueba de Detección de Duplicados en Service Bus Explorer
* **Archivo:** `Prueba De RetenciónY Duplicados.jpg`
* **Qué se probó:** Envío consecutivo de dos solicitudes idénticas con el payload `{"folio": "CC-2026-000101", "tramite": "constancia"}` asignando el mismo `Id. de mensaje` (`CC-2026-000101`) dentro de la ventana de detección.
* **Resultado esperado:** Aceptación del primer mensaje y descarte silencioso del segundo envío duplicado, manteniendo un único trámite activo en la cola.
* **Qué ocurrió:** Al inspeccionar desde el inicio en Service Bus Explorer (`Cola (1)`), se mostró `"Mostrando 1 de 1 mensajes"` con número de secuencia `1` e ID `CC-2026-000101`, demostrando que el duplicado fue filtrado automáticamente.
* **Decisión tomada:** Utilizar el folio único de solicitud como `MessageId` en producción para garantizar idempotencia durante picos de reintentos de estudiantes.

---

### Evidencia 07: Retiro Seguro de Recursos de Laboratorio (FinOps)
* **Archivo:** `limpieza-recursos.jpg`
* **Qué se probó:** Ejecución del procedimiento controlado de eliminación del grupo de recursos de laboratorio (`rg-campuscontinuo-dev`) al concluir las pruebas de validación.
* **Resultado esperado:** Eliminación completa de los recursos temporales sin afectar el código fuente en GitHub, evitando cargos innecesarios en la suscripción.
* **Qué ocurrió:** Tras verificar con `az group show` que el grupo estaba en estado `Succeeded` en `eastus`, se ejecutó `az group delete --name rg-campuscontinuo-dev --yes --no-wait`, confirmando inmediatamente la transición al estado `Deleting`.
* **Decisión tomada:** Incorporar este comando como paso obligatorio de cierre tras cada sesión de pruebas en laboratorio para mantener el gasto dentro del presupuesto FinOps.

---

## 2. Matriz de Pruebas de Aceptación

| Tipo | Prueba | Condición Evaluada | Resultado Obtenido | Evidencia Asociada |
| :--- | :--- | :--- | :--- | :--- |
| **Obligatoria 1** | Idempotencia / Duplicados | Se envía dos veces la misma solicitud (`CC-2026-000101`). | Existe un solo trámite activo en `campus-fila`; el segundo es descartado automáticamente. | `Prueba De RetenciónY Duplicados.jpg` |
| **Obligatoria 2** | Tolerancia a fallos del consumidor | El consumidor se mantiene detenido durante la ventana de prueba (>10 min). | La recepción continúa y la cola retiene los mensajes activos sin pérdida ni errores. | `Configuración de la cola.jpg` |
| **Obligatoria 3** | Protección ante eliminación en `what-if` | `what-if` evalúa cambios estructurales o propuestas de eliminación en producción. | El flujo exige revisión previa de cambios y bloqueos antes de aprobar liberación. | `azure-prod-whatif.jpg` |
| **Obligatoria 4** | Gobierno y cumplimiento de políticas | Validación de etiquetas obligatorias, regiones permitidas y reglas de plantilla. | El linter y Azure Policy auditan/bloquean configuraciones fuera de estándar. | `github-actions-validate-bicep.jpg` |
| **Opcional 1** | Manejo de mensajes fallidos (DLQ) | Un mensaje inválido supera el máximo de entregas (`10`). | Se enruta a DLQ, dispara la alerta `alt-03-dlq` y sigue el runbook de recuperación. | `Reglas De Monitoreo.jpg` / `docs/runbook-incidentes.md` |
| **Opcional 2** | Control presupuestario y limpieza FinOps | Cierre de laboratorio y control de umbral de gasto (50%, 80%, 100%). | Se ejecuta retiro seguro (`az group delete`) eliminando costos ociosos sin perder IaC. | `limpieza-recursos.jpg` / `docs/auditoria.md` |
