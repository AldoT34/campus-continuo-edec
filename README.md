# Campus Continuo — Proyecto Integrador Unidad III

**Materia:** Computación en la Nube  
**Alumno:** Aldo Torres  
**Institución:** Universidad EDEC  
**Modalidad:** Individual  

## Descripción del Proyecto
Diseño e implementación de una solución mínima viable en Microsoft Azure para la recepción y procesamiento desacoplado de solicitudes académicas durante periodos de alta demanda, garantizando idempotencia, cero secretos expuestos, observabilidad por folio y control de costos bajo infraestructura como código (Bicep).

## Estructura del Repositorio
* `/docs` — Documento de alcance, diagrama de arquitectura, matriz de trazabilidad, ADRs, backlog técnico y runbooks operativos.
* `/infra` — Plantillas modulares en Bicep (`main.bicep`), archivos de parámetros por ambiente (`dev` y `prod`) y políticas de gobierno.
* `/app` — Código fuente de las Azure Functions (recepción HTTP y consumidores de Service Bus).
* `/pipeline` — Flujos de validación automática, análisis estático (`lint`) y previsualización `what-if`.
* `/evidence` — Capturas depuradas de despliegues, políticas, pruebas de fallo controlado y estimación de costos.

## Estado de Entregables
* [x] **Semana 1:** Descubrimiento, arquitectura, matriz de decisiones y 5 ADRs.
* [ ] **Semana 2:** Infraestructura como código en Bicep y gobierno.
* [ ] **Semana 3:** Observabilidad, alertas y pruebas de resiliencia.
* [ ] **Semana 4:** Auditoría de seguridad, FinOps y defensa final.
