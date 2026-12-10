:- encoding(utf8).
:- module(kpis, [kpi/4, naturaleza_kpi/2, tipo_comparacion/2, referencias/3,
                 referencias_4/5, meta_anual/2, meta_periodica/3, unidad_kpi/2]).
:- dynamic kpi/4.
:- dynamic naturaleza_kpi/2.
:- dynamic tipo_comparacion/2.
:- dynamic referencias/3.
:- dynamic referencias_4/5.
:- dynamic meta_anual/2.
:- dynamic meta_periodica/3.
:- dynamic unidad_kpi/2.

% kpi(Id, Perspectiva, Método, Plan)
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

tipo_comparacion(ventas_totales, tipo1).
tipo_comparacion(margen_ganancia, tipo3).
tipo_comparacion(costos_operativos, tipo2).
tipo_comparacion(flujo_caja, tipo1).
tipo_comparacion(roi, tipo1).
tipo_comparacion(satisfaccion_cliente, tipo1).
tipo_comparacion(tiempo_espera, tipo2).
tipo_comparacion(retencion_clientes, tipo1).
tipo_comparacion(quejas_recibidas, tipo2).
tipo_comparacion(nuevos_clientes, tipo1).
tipo_comparacion(eficiencia_procesos, tipo1).
tipo_comparacion(tasa_errores, tipo2).
tipo_comparacion(tiempo_ciclo, tipo2).
tipo_comparacion(cumplimiento_sla, tipo1).
tipo_comparacion(incidentes_seguridad, tipo2).
tipo_comparacion(capacitacion_personal, tipo1).
tipo_comparacion(rotacion_personal, tipo2).
tipo_comparacion(satisfaccion_empleados, tipo1).
tipo_comparacion(ausentismo, tipo2).
tipo_comparacion(ideas_innovadoras, tipo1).

% En KPIs acumulables las referencias son bandas anuales y se ajustan al
% periodo. En KPIs de nivel las referencias son bandas del propio indicador.
referencias(ventas_totales, 6000, 12000).
referencias(costos_operativos, 3600, 4800).
referencias(flujo_caja, 1200, 2000).
referencias(roi, 5, 15).
referencias(satisfaccion_cliente, 70, 95).
referencias(tiempo_espera, 5, 15).
referencias(retencion_clientes, 85, 95).
referencias(quejas_recibidas, 60, 120).
referencias(nuevos_clientes, 300, 600).
referencias(eficiencia_procesos, 60, 90).
referencias(tasa_errores, 1, 5).
referencias(tiempo_ciclo, 2, 10).
referencias(cumplimiento_sla, 80, 98).
referencias(incidentes_seguridad, 0, 10).
referencias(capacitacion_personal, 200, 400).
referencias(rotacion_personal, 2, 10).
referencias(satisfaccion_empleados, 60, 90).
referencias(ausentismo, 1, 5).
referencias(ideas_innovadoras, 75, 150).

referencias_4(margen_ganancia, 50, 30, 10, 5).

meta_anual(ventas_totales, 12000).
meta_anual(margen_ganancia, 40).
meta_anual(costos_operativos, 4800).
meta_anual(flujo_caja, 2000).
meta_anual(roi, 12).
meta_anual(satisfaccion_cliente, 95).
meta_anual(tiempo_espera, 5).
meta_anual(retencion_clientes, 90).
meta_anual(quejas_recibidas, 120).
meta_anual(nuevos_clientes, 600).
meta_anual(eficiencia_procesos, 95).
meta_anual(tasa_errores, 2).
meta_anual(tiempo_ciclo, 3).
meta_anual(cumplimiento_sla, 98).
meta_anual(incidentes_seguridad, 10).
meta_anual(capacitacion_personal, 400).
meta_anual(rotacion_personal, 5).
meta_anual(satisfaccion_empleados, 90).
meta_anual(ausentismo, 2).
meta_anual(ideas_innovadoras, 150).

meta_periodica(flujo_caja, 1, 100).
meta_periodica(flujo_caja, 2, 150).
meta_periodica(flujo_caja, 3, 200).
meta_periodica(flujo_caja, 4, 180).
meta_periodica(flujo_caja, 5, 220).
meta_periodica(flujo_caja, 6, 250).

meta_periodica(retencion_clientes, 1, 80).
meta_periodica(retencion_clientes, 2, 85).
meta_periodica(retencion_clientes, 3, 88).
meta_periodica(retencion_clientes, 4, 89).
meta_periodica(retencion_clientes, 5, 90).
meta_periodica(retencion_clientes, 6, 91).

meta_periodica(cumplimiento_sla, 1, 85).
meta_periodica(cumplimiento_sla, 2, 90).
meta_periodica(cumplimiento_sla, 3, 92).
meta_periodica(cumplimiento_sla, 4, 94).
meta_periodica(cumplimiento_sla, 5, 95).
meta_periodica(cumplimiento_sla, 6, 96).

meta_periodica(capacitacion_personal, 1, 20).
meta_periodica(capacitacion_personal, 2, 40).
meta_periodica(capacitacion_personal, 3, 50).
meta_periodica(capacitacion_personal, 4, 60).
meta_periodica(capacitacion_personal, 5, 70).
meta_periodica(capacitacion_personal, 6, 80).

unidad_kpi(ventas_totales, 'USD').
unidad_kpi(margen_ganancia, '%').
unidad_kpi(costos_operativos, 'USD').
unidad_kpi(flujo_caja, 'USD').
unidad_kpi(roi, '%').
unidad_kpi(satisfaccion_cliente, '%').
unidad_kpi(tiempo_espera, 'Minutos').
unidad_kpi(retencion_clientes, '%').
unidad_kpi(quejas_recibidas, 'Unidades').
unidad_kpi(nuevos_clientes, 'Clientes').
unidad_kpi(eficiencia_procesos, '%').
unidad_kpi(tasa_errores, '%').
unidad_kpi(tiempo_ciclo, 'Días').
unidad_kpi(cumplimiento_sla, '%').
unidad_kpi(incidentes_seguridad, 'Incidentes').
unidad_kpi(capacitacion_personal, 'Horas').
unidad_kpi(rotacion_personal, '%').
unidad_kpi(satisfaccion_empleados, '%').
unidad_kpi(ausentismo, '%').
unidad_kpi(ideas_innovadoras, 'Ideas').
