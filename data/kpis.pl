:- module(kpis, [kpi/4, naturaleza_kpi/2]).
:- dynamic kpi/4.
:- dynamic naturaleza_kpi/2.

% kpi(Id, Perspectiva, Metodo, Plan)
kpi(ventas_totales, financiera, suma, lineal).
kpi(margen_ganancia, financiera, promedio, lineal).
kpi(costos_operativos, financiera, suma, lineal).
kpi(flujo_caja, financiera, ultimo, planificada).
kpi(roi, financiera, promedio, lineal).
kpi(satisfaccion_cliente, clientes, promedio, lineal).
kpi(tiempo_espera, clientes, promedio, lineal).
kpi(retencion_clientes, clientes, ultimo, planificada).
kpi(quejas_recibidas, clientes, suma, lineal).
kpi(nuevos_clientes, clientes, suma, lineal).
kpi(eficiencia_procesos, procesos, promedio, lineal).
kpi(tasa_errores, procesos, promedio, lineal).
kpi(tiempo_ciclo, procesos, promedio, lineal).
kpi(cumplimiento_sla, procesos, promedio, planificada).
kpi(incidentes_seguridad, procesos, suma, lineal).
kpi(capacitacion_personal, aprendizaje, suma, planificada).
kpi(rotacion_personal, aprendizaje, promedio, lineal).
kpi(satisfaccion_empleados, aprendizaje, promedio, lineal).
kpi(ausentismo, aprendizaje, promedio, lineal).
kpi(ideas_innovadoras, aprendizaje, suma, lineal).

% Naturaleza: acumulable (los valores se suman en el tiempo) o nivel
% (porcentajes, promedios o tasas que se comparan directamente).
naturaleza_kpi(ventas_totales, acumulable).
naturaleza_kpi(margen_ganancia, nivel).
naturaleza_kpi(costos_operativos, acumulable).
naturaleza_kpi(flujo_caja, acumulable).
naturaleza_kpi(roi, nivel).
naturaleza_kpi(satisfaccion_cliente, nivel).
naturaleza_kpi(tiempo_espera, nivel).
naturaleza_kpi(retencion_clientes, nivel).
naturaleza_kpi(quejas_recibidas, acumulable).
naturaleza_kpi(nuevos_clientes, acumulable).
naturaleza_kpi(eficiencia_procesos, nivel).
naturaleza_kpi(tasa_errores, nivel).
naturaleza_kpi(tiempo_ciclo, nivel).
naturaleza_kpi(cumplimiento_sla, nivel).
naturaleza_kpi(incidentes_seguridad, acumulable).
naturaleza_kpi(capacitacion_personal, acumulable).
naturaleza_kpi(rotacion_personal, nivel).
naturaleza_kpi(satisfaccion_empleados, nivel).
naturaleza_kpi(ausentismo, nivel).
naturaleza_kpi(ideas_innovadoras, acumulable).
