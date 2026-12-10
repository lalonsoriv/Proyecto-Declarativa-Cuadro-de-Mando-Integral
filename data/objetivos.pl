:- encoding(utf8).
:- module(objetivos, [objetivo_estrategico/3, objetivo_anual/4, kpi_objetivo/2, responsable_objetivo/2]).

objetivo_estrategico(oe1, 'Maximizar rentabilidad', financiera).
objetivo_estrategico(oe2, 'Fidelizar clientes', clientes).
objetivo_estrategico(oe3, 'Optimizar operaciones', procesos).
objetivo_estrategico(oe4, 'Desarrollar talento humano', aprendizaje).

objetivo_anual(oa1, oe1, 2026, 'Aumentar ingresos por ventas').
objetivo_anual(oa2, oe1, 2026, 'Reducir costos operativos').
objetivo_anual(oa3, oe2, 2026, 'Mejorar satisfacción del cliente').
objetivo_anual(oa4, oe2, 2026, 'Reducir tiempos de atención').
objetivo_anual(oa5, oe3, 2026, 'Aumentar eficiencia de procesos').
objetivo_anual(oa6, oe3, 2026, 'Reducir tasa de errores').
objetivo_anual(oa7, oe4, 2026, 'Capacitar al personal').
objetivo_anual(oa8, oe4, 2026, 'Mejorar clima laboral').
objetivo_anual(oa9, oe1, 2026, 'Optimizar flujo de caja y rentabilidad').
objetivo_anual(oa10, oe2, 2026, 'Fidelizar y captar clientes').
objetivo_anual(oa11, oe3, 2026, 'Mejorar tiempos y cumplimiento').
objetivo_anual(oa12, oe4, 2026, 'Fortalecer clima e innovación').

kpi_objetivo(ventas_totales, oa1).
kpi_objetivo(margen_ganancia, oa1).
kpi_objetivo(costos_operativos, oa2).
kpi_objetivo(satisfaccion_cliente, oa3).
kpi_objetivo(tiempo_espera, oa4).
kpi_objetivo(eficiencia_procesos, oa5).
kpi_objetivo(tasa_errores, oa6).
kpi_objetivo(capacitacion_personal, oa7).
kpi_objetivo(rotacion_personal, oa8).
kpi_objetivo(flujo_caja, oa9).
kpi_objetivo(roi, oa9).
kpi_objetivo(retencion_clientes, oa10).
kpi_objetivo(quejas_recibidas, oa10).
kpi_objetivo(nuevos_clientes, oa10).
kpi_objetivo(tiempo_ciclo, oa11).
kpi_objetivo(cumplimiento_sla, oa11).
kpi_objetivo(incidentes_seguridad, oa11).
kpi_objetivo(satisfaccion_empleados, oa12).
kpi_objetivo(ausentismo, oa12).
kpi_objetivo(ideas_innovadoras, oa12).

responsable_objetivo(oa1, 'Dir. Comercial').
responsable_objetivo(oa2, 'Dir. Financiera').
responsable_objetivo(oa3, 'Dir. Atención al Cliente').
responsable_objetivo(oa4, 'Dir. Atención al Cliente').
responsable_objetivo(oa5, 'Dir. Operaciones').
responsable_objetivo(oa6, 'Dir. Operaciones').
responsable_objetivo(oa7, 'Dir. Recursos Humanos').
responsable_objetivo(oa8, 'Dir. Recursos Humanos').
responsable_objetivo(oa9, 'Dir. Financiera').
responsable_objetivo(oa10, 'Dir. Comercial').
responsable_objetivo(oa11, 'Dir. Operaciones').
responsable_objetivo(oa12, 'Dir. Recursos Humanos').
