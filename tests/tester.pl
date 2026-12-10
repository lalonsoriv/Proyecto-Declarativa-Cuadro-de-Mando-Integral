:- encoding(utf8).
:- module(tester, [correr_pruebas/0, pruebas_fallidas/1]).

:- use_module(library(readutil)).
:- use_module('../core/motor').
:- use_module('../core/reportes').
:- use_module('../core/validador').
:- use_module('../core/explicador').
:- use_module('../core/simulador').
:- use_module('../core/persistencia').
:- use_module('../core/gestion').
:- use_module('../users/interfaz').
:- use_module('../users/menu').
:- use_module('../data/kpis').
:- use_module('../data/objetivos').
:- use_module('../data/registros').
:- use_module('../data/perspectivas').

% ============================================================
% INFRAESTRUCTURA DE PRUEBAS
% ============================================================

reset_contadores :-
    nb_setval(tester_ok, 0),
    nb_setval(tester_fallidos, 0).

registrar_ok :-
    nb_getval(tester_ok, N), N1 is N + 1, nb_setval(tester_ok, N1).

registrar_fallo :-
    nb_getval(tester_fallidos, N), N1 is N + 1, nb_setval(tester_fallidos, N1).

pruebas_fallidas(N) :-
    (   nb_getval(tester_fallidos, N) -> true
    ;   N = 0 ).

seccion(Titulo) :-
    nl, format('--- ~w ---~n', [Titulo]).

check(Nombre, Meta) :-
    catch(
        (   Meta ->
            registrar_ok, format('[OK] ~w~n', [Nombre])
        ;   registrar_fallo, format('[ERROR] ~w: la consulta falló~n', [Nombre])
        ),
        E,
        (   registrar_fallo,
            format('[ERROR] ~w: excepción ~w~n', [Nombre, E]) )).

check_eq(Nombre, Meta, Esperado) :-
    catch(
        (   call(Meta, Obtenido) ->
            (   Obtenido == Esperado ->
                registrar_ok, format('[OK] ~w~n', [Nombre])
            ;   registrar_fallo,
                format('[ERROR] ~w. Esperado: ~w, Obtenido: ~w~n',
                       [Nombre, Esperado, Obtenido]) )
        ;   registrar_fallo,
            format('[ERROR] ~w: la consulta falló~n', [Nombre])
        ),
        E,
        (   registrar_fallo,
            format('[ERROR] ~w: excepción ~w~n', [Nombre, E]) )).

check_num(Nombre, Meta, Esperado) :-
    catch(
        (   call(Meta, Obtenido) ->
            (   Obtenido =:= Esperado ->
                registrar_ok, format('[OK] ~w~n', [Nombre])
            ;   registrar_fallo,
                format('[ERROR] ~w. Esperado: ~w, Obtenido: ~w~n',
                       [Nombre, Esperado, Obtenido]) )
        ;   registrar_fallo,
            format('[ERROR] ~w: la consulta falló~n', [Nombre])
        ),
        E,
        (   registrar_fallo,
            format('[ERROR] ~w: excepción ~w~n', [Nombre, E]) )).

check_falla(Nombre, Meta) :-
    catch(
        (   Meta ->
            registrar_fallo, format('[ERROR] ~w: debía fallar~n', [Nombre])
        ;   registrar_ok, format('[OK] ~w~n', [Nombre])
        ),
        E,
        (   registrar_fallo,
            format('[ERROR] ~w: excepción inesperada ~w~n', [Nombre, E]) )).

check_salida(Nombre, Meta, Subcadenas) :-
    catch(
        (   with_output_to(string(Salida), Meta) ->
            (   forall(member(Sub, Subcadenas),
                       sub_string(Salida, _, _, _, Sub)) ->
                registrar_ok, format('[OK] ~w~n', [Nombre])
            ;   registrar_fallo,
                format('[ERROR] ~w. Salida obtenida: ~w~n',
                       [Nombre, Salida]) )
        ;   registrar_fallo,
            format('[ERROR] ~w: la consulta falló~n', [Nombre])
        ),
        E,
        (   registrar_fallo,
            format('[ERROR] ~w: excepción ~w~n', [Nombre, E]) )).

check_salida_siempre(Nombre, Meta, Subcadenas) :-
    catch(
        (   with_output_to(string(Salida), (Meta -> true ; true)),
            (   forall(member(Sub, Subcadenas),
                       sub_string(Salida, _, _, _, Sub)) ->
                registrar_ok, format('[OK] ~w~n', [Nombre])
            ;   registrar_fallo,
                format('[ERROR] ~w. Salida obtenida: ~w~n',
                       [Nombre, Salida]) )
        ),
        E,
        (   registrar_fallo,
            format('[ERROR] ~w: excepción ~w~n', [Nombre, E]) )).

% ---------- Utilidades de estado temporal ----------

con_refs2(Tipo, KPI, Menor, Mayor, Valor, Estado) :-
    setup_call_cleanup(
        ( retractall(kpis:referencias(KPI, _, _)),
          assertz(kpis:referencias(KPI, Menor, Mayor)) ),
        evaluar_segun_tipo(Tipo, KPI, Valor, 1, Estado),
        retractall(kpis:referencias(KPI, _, _)) ).

con_refs4(Tipo, KPI, R1, R2, R3, R4, Valor, Estado) :-
    setup_call_cleanup(
        ( retractall(kpis:referencias_4(KPI, _, _, _, _)),
          assertz(kpis:referencias_4(KPI, R1, R2, R3, R4)) ),
        evaluar_segun_tipo(Tipo, KPI, Valor, 1, Estado),
        retractall(kpis:referencias_4(KPI, _, _, _, _)) ).

limpiar_kpi_sintetico(KPI) :-
    retractall(kpis:kpi(KPI, _, _, _)),
    retractall(kpis:naturaleza_kpi(KPI, _)),
    retractall(kpis:tipo_comparacion(KPI, _)),
    retractall(kpis:referencias(KPI, _, _)),
    retractall(kpis:referencias_4(KPI, _, _, _, _)),
    retractall(kpis:meta_anual(KPI, _)),
    retractall(kpis:meta_periodica(KPI, _, _)),
    retractall(kpis:unidad_kpi(KPI, _)),
    retractall(registros:registro(KPI, _, _, _)).

con_kpi(KPI, Hechos, Meta) :-
    setup_call_cleanup(
        ( limpiar_kpi_sintetico(KPI),
          forall(member(Hecho, Hechos), assertz(Hecho)) ),
        Meta,
        limpiar_kpi_sintetico(KPI) ).

con_kpi_y_registros(KPI, Metodo, Plan, Naturaleza, Registros, Meta) :-
    findall(registros:registro(KPI, A, M, V),
            member(registro(A, M, V), Registros),
            HechosRegistros),
    con_kpi(KPI,
        [ kpis:kpi(KPI, financiera, Metodo, Plan),
          kpis:naturaleza_kpi(KPI, Naturaleza),
          kpis:tipo_comparacion(KPI, tipo1),
          kpis:referencias(KPI, 0, 100),
          kpis:meta_anual(KPI, 1200),
          kpis:unidad_kpi(KPI, 'u')
          | HechosRegistros ],
        Meta).

check_registros(KPI, Metodo, Registros, ValorEsperado, Nombre) :-
    check(Nombre,
          con_kpi_y_registros(KPI, Metodo, lineal, acumulable, Registros,
              ( recalcular_valor_real(KPI, norte, 1, Valor),
                Valor =:= ValorEsperado ))).

check_refs2(Tipo, KPI, Menor, Mayor, Valor, Esperado, Nombre) :-
    check(Nombre,
          ( con_refs2(Tipo, KPI, Menor, Mayor, Valor, Estado),
            Estado == Esperado )).

check_refs4(Tipo, KPI, R1, R2, R3, R4, Valor, Esperado, Nombre) :-
    check(Nombre,
          ( con_refs4(Tipo, KPI, R1, R2, R3, R4, Valor, Estado),
            Estado == Esperado )).

con_registros_preservados(KPI, Area, Mes, Meta) :-
    findall(V, registros:registro(KPI, Area, Mes, V), Originales),
    setup_call_cleanup(
        true,
        Meta,
        ( retractall(registros:registro(KPI, Area, Mes, _)),
          forall(member(V, Originales),
                 assertz(registros:registro(KPI, Area, Mes, V))) )).

kpis_sin_duplicados :-
    findall(K, kpi(K, _, _, _), L),
    sort(L, S),
    length(L, N),
    length(S, N).

objetivos_sin_duplicados :-
    findall(O, objetivo_anual(O, _, _, _), L),
    sort(L, S),
    length(L, N),
    length(S, N).

con_archivo_preservado(Archivo, Meta) :-
    (   exists_file(Archivo) ->
        read_file_to_string(Archivo, Original, []),
        setup_call_cleanup(true, Meta, restaurar_archivo(Archivo, Original))
    ;   setup_call_cleanup(true, Meta, limpiar_archivo(Archivo))
    ).

restaurar_archivo(Archivo, Contenido) :-
    setup_call_cleanup(
        open(Archivo, write, Flujo),
        write(Flujo, Contenido),
        close(Flujo)).

escribir_archivo(Archivo, Contenido) :-
    setup_call_cleanup(
        open(Archivo, write, Flujo),
        write(Flujo, Contenido),
        close(Flujo)).

limpiar_archivo(Archivo) :-
    (   exists_file(Archivo) -> catch(delete_file(Archivo), _, true)
    ;   true ).

con_entrada(Lineas, Meta) :-
    tmp_file('cmi_menu', Archivo),
    setup_call_cleanup(
        ( open(Archivo, write, Flujo),
          forall(member(Linea, Lineas), format(Flujo, '~w~n', [Linea])),
          close(Flujo),
          see(Archivo) ),
        Meta,
        ( seen, delete_file(Archivo) )).

% ============================================================
% EJECUCIÓN
% ============================================================


correr_pruebas :-
    reset_contadores,
    write('=================================================='), nl,
    write('      INICIANDO PRUEBAS DEL SISTEMA CMI           '), nl,
    write('=================================================='), nl,
    pruebas_integridad,
    pruebas_carga_modulos,
    pruebas_motor,
    pruebas_objetivos,
    pruebas_reportes,
    pruebas_validador,
    pruebas_explicador,
    pruebas_simulador,
    pruebas_gestion,
    pruebas_persistencia,
    pruebas_interfaz,
    pruebas_menu,
    resumen.

resumen :-
    nb_getval(tester_ok, Ok),
    nb_getval(tester_fallidos, Fallos),
    nl,
    write('=================================================='), nl,
    format('RESULTADO: ~w correctas, ~w fallidas~n', [Ok, Fallos]),
    (   Fallos =:= 0 ->
        writeln('ESTADO: TODAS LAS PRUEBAS PASARON')
    ;   writeln('ESTADO: HAY PRUEBAS FALLIDAS') ),
    write('=================================================='), nl.


% ============================================================
% 1. INTEGRIDAD DE DATOS
% ============================================================

pruebas_integridad :-
    seccion('INTEGRIDAD DE DATOS'),
    check('Cada objetivo estratégico apunta a una perspectiva válida',
          forall(objetivo_estrategico(_, _, P), perspectiva(P))),
    check('Cada objetivo anual referencia un objetivo estratégico existente',
          forall(objetivo_anual(_, OE, _, _), objetivo_estrategico(OE, _, _))),
    check('Cada asociación KPI-objetivo referencia KPI y objetivo existentes',
          forall(kpi_objetivo(K, O),
                 (kpi(K, _, _, _), objetivo_anual(O, _, _, _)))),
    check('Cada objetivo anual tiene al menos un KPI asociado',
          forall(objetivo_anual(O, _, _, _), kpi_objetivo(_, O))),
    check('Cada objetivo anual tiene responsable',
          forall(objetivo_anual(O, _, _, _), responsable_objetivo(O, _))),
    check('Cada KPI tiene tipo de comparación',
          forall(kpi(K, _, _, _), tipo_comparacion(K, _))),
    check('Cada KPI tiene naturaleza',
          forall(kpi(K, _, _, _), naturaleza_kpi(K, _))),
    check('Cada KPI tiene meta anual',
          forall(kpi(K, _, _, _), meta_anual(K, _))),
    check('Cada KPI tiene unidad de medida',
          forall(kpi(K, _, _, _), unidad_kpi(K, _))),
    check('Cada KPI está asociado a un objetivo anual',
          forall(kpi(K, _, _, _), kpi_objetivo(K, _))),
    check('Tipos de comparación son tipo1..tipo4',
          forall(tipo_comparacion(_, T), member(T, [tipo1, tipo2, tipo3, tipo4]))),
    check('Naturalezas son acumulable o nivel',
          forall(naturaleza_kpi(_, N), member(N, [acumulable, nivel]))),
    check('Cada KPI tiene referencias acordes a su tipo',
          forall((kpi(K, _, _, _), tipo_comparacion(K, T)),
                 ((T == tipo1 ; T == tipo2) ->
                     referencias(K, _, _)
                 ;   referencias_4(K, _, _, _, _)))),
    check('Referencias de tipo1/tipo2 ordenadas (menor < mayor)',
          forall(referencias(_, Menor, Mayor),
                 (number(Menor), number(Mayor), Menor < Mayor))),
    check('Referencias de tipo3/tipo4 ordenadas (R1>R2>R3>R4)',
          forall(referencias_4(_, R1, R2, R3, R4),
                 (number(R1), number(R2), number(R3), number(R4),
                  R1 > R2, R2 > R3, R3 > R4))),
    check('Métodos de cálculo y planes válidos',
          forall(kpi(_, Area, Metodo, Plan),
                 (member(Area, [financiera, clientes, procesos, aprendizaje]),
                  member(Metodo, [suma, promedio, ultimo]),
                  member(Plan, [lineal, planificada])))),
    check('Metas anuales positivas',
          forall(meta_anual(_, M), (number(M), M > 0))),
    check('Cada registro referencia un KPI existente',
          forall(registro(K, _, _, _), kpi(K, _, _, _))),
    check('Meses de registros entre 1 y 12',
          forall(registro(_, _, Mes, _), (integer(Mes), Mes >= 1, Mes =< 12))),
    check('Áreas de registros conocidas',
          forall(registro(_, Area, _, _), member(Area, [norte, sur, este, rrhh]))),
    check('Valores de registros numéricos',
          forall(registro(_, _, _, V), number(V))),
    check('KPIs planificados tienen meta periódica para sus meses con datos',
          forall((registro(K, _, Mes, _), kpi(K, _, _, planificada)),
                 meta_periodica(K, Mes, _))),
    check('Todos los KPIs tienen al menos un registro',
          forall(kpi(K, _, _, _), registro(K, _, _, _))),
    check('Las cuatro áreas tienen datos',
          ( findall(A, registro(_, A, _, _), Areas),
            sort(Areas, [este, norte, rrhh, sur]) )),
    check('No hay KPIs duplicados', kpis_sin_duplicados),
    check('No hay objetivos anuales duplicados', objetivos_sin_duplicados),
    check('No hay referencias huérfanas',
          forall((referencias(K, _, _) ; referencias_4(K, _, _, _, _)),
                 kpi(K, _, _, _))),
    check('No hay metas anuales huérfanas',
          forall(meta_anual(K, _), kpi(K, _, _, _))),
    check('No hay metas periódicas huérfanas',
          forall(meta_periodica(K, _, _), kpi(K, _, _, _))),
    check('No hay naturalezas huérfanas',
          forall(naturaleza_kpi(K, _), kpi(K, _, _, _))),
    check('No hay unidades huérfanas',
          forall(unidad_kpi(K, _), kpi(K, _, _, _))).


% ============================================================
% 2. CARGA DE MÓDULOS
% ============================================================

pruebas_carga_modulos :-
    seccion('CARGA DE MÓDULOS'),
    forall(member(M, [motor, reportes, validador, explicador, simulador,
                      persistencia, gestion, interfaz, menu, kpis,
                      objetivos, registros, perspectivas]),
           ( format(atom(Nombre), 'Módulo cargado: ~w', [M]),
             check(Nombre, current_module(M)) )).


% ============================================================
% 3. MOTOR LÓGICO
% ============================================================

pruebas_motor :-
    seccion('MOTOR LÓGICO'),

    check_num('Meta del periodo lineal acumulable mes 1 (ventas_totales)',
              calcular_meta_periodo(ventas_totales, 1), 1000),
    check_num('Meta del periodo lineal acumulable mes 6 (ventas_totales)',
              calcular_meta_periodo(ventas_totales, 6), 1000),
    check_num('Meta del periodo lineal nivel (margen_ganancia)',
              calcular_meta_periodo(margen_ganancia, 3), 40),
    check_num('Meta del periodo planificada mes 1 (flujo_caja)',
              calcular_meta_periodo(flujo_caja, 1), 100),
    check_num('Meta del periodo planificada mes 3 (flujo_caja)',
              calcular_meta_periodo(flujo_caja, 3), 200),
    check_num('Meta del periodo planificada mes 6 (flujo_caja)',
              calcular_meta_periodo(flujo_caja, 6), 250),
    check_num('Meta del periodo planificada mes 3 (retencion_clientes)',
              calcular_meta_periodo(retencion_clientes, 3), 88),
    check_num('Meta del periodo planificada mes 6 (cumplimiento_sla)',
              calcular_meta_periodo(cumplimiento_sla, 6), 96),
    check_num('Meta del periodo planificada mes 1 (capacitacion_personal)',
              calcular_meta_periodo(capacitacion_personal, 1), 20),

    check_num('Factor de ajuste lineal acumulable mes 1',
              factor_ajuste(ventas_totales, 1), 1/12),
    check_num('Factor de ajuste lineal acumulable mes 6',
              factor_ajuste(ventas_totales, 6), 1/12),
    check_num('Factor de ajuste lineal nivel',
              factor_ajuste(margen_ganancia, 1), 1),
    check_num('Factor de ajuste planificada mes 1 (flujo_caja)',
              factor_ajuste(flujo_caja, 1), 0.05),
    check_num('Factor de ajuste planificada mes 6 (flujo_caja)',
              factor_ajuste(flujo_caja, 6), 0.125),
    check_num('Factor de ajuste planificada mes 6 (capacitacion_personal)',
              factor_ajuste(capacitacion_personal, 6), 0.2),

    check_num('Meta acumulada lineal mes 3 (ventas_totales)',
              calcular_meta_acumulada(ventas_totales, 3), 3000),
    check_num('Meta acumulada lineal mes 12 (ventas_totales)',
              calcular_meta_acumulada(ventas_totales, 12), 12000),
    check_num('Meta acumulada lineal nivel (margen_ganancia)',
              calcular_meta_acumulada(margen_ganancia, 6), 40),
    check_num('Meta acumulada planificada mes 2 (flujo_caja)',
              calcular_meta_acumulada(flujo_caja, 2), 250),
    check_num('Meta acumulada planificada mes 3 (flujo_caja)',
              calcular_meta_acumulada(flujo_caja, 3), 450),
    check_num('Meta acumulada planificada mes 6 (flujo_caja)',
              calcular_meta_acumulada(flujo_caja, 6), 1100),
    check_num('Meta acumulada planificada nivel (retencion_clientes)',
              calcular_meta_acumulada(retencion_clientes, 3), 88),
    check_num('Meta acumulada planificada acumulable (capacitacion_personal)',
              calcular_meta_acumulada(capacitacion_personal, 3), 110),

    check_num('Valor real suma (ventas_totales norte mes 1)',
              recalcular_valor_real(ventas_totales, norte, 1), 600),
    check_num('Valor real promedio (tiempo_espera sur mes 1)',
              recalcular_valor_real(tiempo_espera, sur, 1), 12),
    check_num('Valor real último (flujo_caja norte mes 1)',
              recalcular_valor_real(flujo_caja, norte, 1), 120),
    check_falla('Valor real sin registros falla (ventas_totales sur mes 6)',
                recalcular_valor_real(ventas_totales, sur, 6, _)),

    check_registros(kpi_suma, suma,
                    [registro(norte, 1, 10), registro(norte, 1, 20),
                     registro(norte, 1, 30)],
                    60, 'Valor real suma con varios registros'),
    check_registros(kpi_prom, promedio,
                    [registro(norte, 1, 10), registro(norte, 1, 20),
                     registro(norte, 1, 30)],
                    20, 'Valor real promedio con varios registros'),
    check_registros(kpi_ultimo, ultimo,
                    [registro(norte, 1, 10), registro(norte, 1, 20),
                     registro(norte, 1, 30)],
                    30, 'Valor real último con varios registros'),
    check('Valor real sin registros falla con KPI sintético',
          con_kpi_y_registros(kpi_vacio, suma, lineal, acumulable, [],
              \+ recalcular_valor_real(kpi_vacio, norte, 1, _))),

    check_refs2(tipo1, kpi_t1, 500, 1000, 500, 'MAL',
                'tipo1: valor igual al límite menor es MAL'),
    check_refs2(tipo1, kpi_t1, 500, 1000, 499, 'MAL',
                'tipo1: valor bajo el límite menor es MAL'),
    check_refs2(tipo1, kpi_t1, 500, 1000, 700, 'REGULAR',
                'tipo1: valor intermedio es REGULAR'),
    check_refs2(tipo1, kpi_t1, 500, 1000, 1000, 'BIEN',
                'tipo1: valor igual al límite mayor es BIEN'),
    check_refs2(tipo1, kpi_t1, 500, 1000, 1500, 'BIEN',
                'tipo1: valor alto es BIEN'),

    check_refs2(tipo2, kpi_t2, 5, 15, 5, 'BIEN',
                'tipo2: valor igual al límite menor es BIEN'),
    check_refs2(tipo2, kpi_t2, 5, 15, 4, 'BIEN',
                'tipo2: valor bajo el límite menor es BIEN'),
    check_refs2(tipo2, kpi_t2, 5, 15, 10, 'REGULAR',
                'tipo2: valor intermedio es REGULAR'),
    check_refs2(tipo2, kpi_t2, 5, 15, 15, 'MAL',
                'tipo2: valor igual al límite mayor es MAL'),
    check_refs2(tipo2, kpi_t2, 5, 15, 16, 'MAL',
                'tipo2: valor alto es MAL'),

    check_refs4(tipo3, kpi_t3, 50, 30, 10, 5, 20, 'BIEN',
                'tipo3: valor en franja central es BIEN'),
    check_refs4(tipo3, kpi_t3, 50, 30, 10, 5, 30, 'BIEN',
                'tipo3: valor en límite R2 es BIEN'),
    check_refs4(tipo3, kpi_t3, 50, 30, 10, 5, 10, 'BIEN',
                'tipo3: valor en límite R3 es BIEN'),
    check_refs4(tipo3, kpi_t3, 50, 30, 10, 5, 40, 'REGULAR',
                'tipo3: valor por encima de R2 es REGULAR'),
    check_refs4(tipo3, kpi_t3, 50, 30, 10, 5, 7, 'REGULAR',
                'tipo3: valor bajo R3 y sobre R4 es REGULAR'),
    check_refs4(tipo3, kpi_t3, 50, 30, 10, 5, 4, 'MAL',
                'tipo3: valor bajo R4 es MAL'),
    check_refs4(tipo3, kpi_t3, 50, 30, 10, 5, 60, 'MAL',
                'tipo3: valor muy alto es MAL'),

    check_refs4(tipo4, kpi_t4, 50, 30, 10, 5, 60, 'BIEN',
                'tipo4: valor sobre R1 es BIEN'),
    check_refs4(tipo4, kpi_t4, 50, 30, 10, 5, 4, 'BIEN',
                'tipo4: valor bajo R4 es BIEN'),
    check_refs4(tipo4, kpi_t4, 50, 30, 10, 5, 40, 'REGULAR',
                'tipo4: valor entre R1 y R2 es REGULAR'),
    check_refs4(tipo4, kpi_t4, 50, 30, 10, 5, 7, 'REGULAR',
                'tipo4: valor entre R3 y R4 es REGULAR'),
    check_refs4(tipo4, kpi_t4, 50, 30, 10, 5, 20, 'MAL',
                'tipo4: valor fuera de franjas es MAL'),

    check_eq('Evaluar KPI ventas_totales norte mes 1',
             evaluar_kpi(ventas_totales, norte, 1), 'REGULAR'),
    check_eq('Evaluar KPI ventas_totales norte mes 5',
             evaluar_kpi(ventas_totales, norte, 5), 'BIEN'),
    check_eq('Evaluar KPI margen_ganancia norte mes 1',
             evaluar_kpi(margen_ganancia, norte, 1), 'BIEN'),
    check_eq('Evaluar KPI margen_ganancia norte mes 3',
             evaluar_kpi(margen_ganancia, norte, 3), 'REGULAR'),
    check_eq('Evaluar KPI costos_operativos norte mes 1',
             evaluar_kpi(costos_operativos, norte, 1), 'REGULAR'),
    check_eq('Evaluar KPI costos_operativos norte mes 4',
             evaluar_kpi(costos_operativos, norte, 4), 'MAL'),
    check_eq('Evaluar KPI flujo_caja norte mes 6',
             evaluar_kpi(flujo_caja, norte, 6), 'REGULAR'),
    check_eq('Evaluar KPI retencion_clientes norte mes 6',
             evaluar_kpi(retencion_clientes, norte, 6), 'BIEN'),
    check_eq('Evaluar KPI cumplimiento_sla norte mes 1',
             evaluar_kpi(cumplimiento_sla, norte, 1), 'BIEN'),
    check_eq('Evaluar KPI cumplimiento_sla norte mes 2',
             evaluar_kpi(cumplimiento_sla, norte, 2), 'REGULAR'),
    check_eq('Evaluar KPI capacitacion_personal rrhh mes 1',
             evaluar_kpi(capacitacion_personal, rrhh, 1), 'REGULAR'),
    check_eq('Evaluar KPI capacitacion_personal rrhh mes 5',
             evaluar_kpi(capacitacion_personal, rrhh, 5), 'BIEN'),
    check_eq('Evaluar KPI rotacion_personal rrhh mes 1',
             evaluar_kpi(rotacion_personal, rrhh, 1), 'MAL'),
    check_eq('Evaluar KPI rotacion_personal rrhh mes 6',
             evaluar_kpi(rotacion_personal, rrhh, 6), 'BIEN'),
    check_eq('Evaluar KPI incidentes_seguridad norte mes 1',
             evaluar_kpi(incidentes_seguridad, norte, 1), 'MAL'),
    check_eq('Evaluar KPI incidentes_seguridad norte mes 3',
             evaluar_kpi(incidentes_seguridad, norte, 3), 'BIEN'),
    check_eq('Evaluar KPI quejas_recibidas norte mes 4',
             evaluar_kpi(quejas_recibidas, norte, 4), 'BIEN'),
    check_eq('Evaluar KPI nuevos_clientes norte mes 5',
             evaluar_kpi(nuevos_clientes, norte, 5), 'BIEN'),
    check_eq('Evaluar KPI satisfaccion_cliente norte mes 6',
             evaluar_kpi(satisfaccion_cliente, norte, 6), 'BIEN'),
    check_eq('Evaluar KPI ideas_innovadoras norte mes 6',
             evaluar_kpi(ideas_innovadoras, norte, 6), 'BIEN'),
    check_falla('Evaluar KPI inexistente falla',
                evaluar_kpi(no_existe, norte, 1, _)),
    check_falla('Evaluar KPI en mes sin datos falla',
                evaluar_kpi(ventas_totales, sur, 6, _)),
    check_falla('Evaluar KPI en área desconocida falla',
                evaluar_kpi(ventas_totales, centro, 1, _)),

    check_eq('Evaluar valor directo ventas_totales',
             evaluar_valor(ventas_totales, 600, 1), 'REGULAR'),
    check_eq('Evaluar valor directo margen_ganancia',
             evaluar_valor(margen_ganancia, 25, 1), 'BIEN'),
    check_eq('Evaluar valor directo costos_operativos',
             evaluar_valor(costos_operativos, 310, 1), 'REGULAR'),
    check('Evaluar KPI es determinista',
          (evaluar_kpi(ventas_totales, norte, 1, A),
           evaluar_kpi(ventas_totales, norte, 1, B), A == B)),

    check_eq('Estado global ventas_totales mes 1 agrega todas las áreas',
             evaluar_kpi_global(ventas_totales, 1), 'MAL'),
    check_eq('Estado global margen_ganancia mes 1 agrega todas las áreas',
             evaluar_kpi_global(margen_ganancia, 1), 'BIEN'),
    check_eq('Estado global de KPI sin datos es SIN_DATOS',
             evaluar_kpi_global(ventas_totales, 7), 'SIN_DATOS').


% ============================================================
% 4. EVALUACIÓN JERÁRQUICA DE OBJETIVOS
% ============================================================

pruebas_objetivos :-
    seccion('EVALUACIÓN JERÁRQUICA (ÁRBOL CMI)'),
    check_eq('Objetivo oa1 mes 1 es FALLIDO',
             evaluar_objetivo_anual(oa1, 1), 'FALLIDO'),
    check_eq('Objetivo oa3 mes 1 es FALLIDO',
             evaluar_objetivo_anual(oa3, 1), 'FALLIDO'),
    check_eq('Objetivo oa5 mes 1 es FALLIDO',
             evaluar_objetivo_anual(oa5, 1), 'FALLIDO'),
    check_eq('Objetivo oa8 mes 1 es FALLIDO',
             evaluar_objetivo_anual(oa8, 1), 'FALLIDO'),
    check_eq('Objetivo oa2 mes 1 es EN_RIESGO',
             evaluar_objetivo_anual(oa2, 1), 'EN_RIESGO'),
    check_eq('Objetivo oa7 mes 1 es EN_RIESGO',
             evaluar_objetivo_anual(oa7, 1), 'EN_RIESGO'),
    check_eq('Objetivo oa7 mes 6 es CUMPLIDO',
             evaluar_objetivo_anual(oa7, 6), 'CUMPLIDO'),
    check_eq('Objetivo oa12 mes 6 es CUMPLIDO',
             evaluar_objetivo_anual(oa12, 6), 'CUMPLIDO'),
    check_eq('Objetivo oa1 mes 6 es EN_RIESGO',
             evaluar_objetivo_anual(oa1, 6), 'EN_RIESGO'),
    check_eq('Objetivo oa2 mes 4 es FALLIDO',
             evaluar_objetivo_anual(oa2, 4), 'FALLIDO'),
    check_eq('Objetivo oa2 sin datos es SIN_DATOS',
             evaluar_objetivo_anual(oa2, 7), 'SIN_DATOS'),
    check_falla('Objetivo inexistente falla',
                evaluar_objetivo_anual(no_existe, 1, _)),
    check('Evaluación de objetivo es determinista',
          (evaluar_objetivo_anual(oa1, 1, A),
           evaluar_objetivo_anual(oa1, 1, B), A == B)).


% ============================================================
% 5. REPORTES Y NAVEGACIÓN
% ============================================================

pruebas_reportes :-
    seccion('REPORTES Y NAVEGACIÓN'),
    check_eq('Tablero norte mes 1 completo',
             tablero_area(1, norte),
             [estado(costos_operativos, 'REGULAR'),
              estado(cumplimiento_sla, 'BIEN'),
              estado(eficiencia_procesos, 'REGULAR'),
              estado(flujo_caja, 'BIEN'),
              estado(ideas_innovadoras, 'REGULAR'),
              estado(incidentes_seguridad, 'MAL'),
              estado(margen_ganancia, 'BIEN'),
              estado(nuevos_clientes, 'REGULAR'),
              estado(quejas_recibidas, 'REGULAR'),
              estado(retencion_clientes, 'REGULAR'),
              estado(roi, 'REGULAR'),
              estado(satisfaccion_cliente, 'REGULAR'),
              estado(tasa_errores, 'REGULAR'),
              estado(tiempo_ciclo, 'REGULAR'),
              estado(tiempo_espera, 'REGULAR'),
              estado(ventas_totales, 'REGULAR')]),
    check_eq('Tablero sur mes 1 completo',
             tablero_area(1, sur),
             [estado(costos_operativos, 'BIEN'),
              estado(eficiencia_procesos, 'REGULAR'),
              estado(margen_ganancia, 'BIEN'),
              estado(nuevos_clientes, 'MAL'),
              estado(quejas_recibidas, 'REGULAR'),
              estado(satisfaccion_cliente, 'REGULAR'),
              estado(tiempo_espera, 'REGULAR'),
              estado(ventas_totales, 'MAL')]),
    check_eq('Tablero rrhh mes 1 completo',
             tablero_area(1, rrhh),
             [estado(ausentismo, 'REGULAR'),
              estado(capacitacion_personal, 'REGULAR'),
              estado(rotacion_personal, 'MAL'),
              estado(satisfaccion_empleados, 'REGULAR')]),
    check('Tablero norte mes 6 tiene 16 KPIs y estados esperados',
          ( tablero_area(6, norte, T),
            length(T, 16),
            member(estado(ventas_totales, 'BIEN'), T),
            member(estado(costos_operativos, 'MAL'), T),
            member(estado(flujo_caja, 'REGULAR'), T) )),
    check_eq('Tablero de mes sin datos es vacío',
             tablero_area(7, norte), []),
    check_eq('Tablero de área inexistente es vacío',
             tablero_area(1, no_existe), []),
    check_eq('KPIs financieros mes 1',
             kpis_por_perspectiva(financiera, 1),
             [costos_operativos, flujo_caja, margen_ganancia, roi,
              ventas_totales]),
    check_eq('KPIs de clientes mes 1',
             kpis_por_perspectiva(clientes, 1),
             [nuevos_clientes, quejas_recibidas, retencion_clientes,
              satisfaccion_cliente, tiempo_espera]),
    check_eq('KPIs de procesos mes 1',
             kpis_por_perspectiva(procesos, 1),
             [cumplimiento_sla, eficiencia_procesos, incidentes_seguridad,
              tasa_errores, tiempo_ciclo]),
    check_eq('KPIs de aprendizaje mes 1',
             kpis_por_perspectiva(aprendizaje, 1),
             [ausentismo, capacitacion_personal, ideas_innovadoras,
              rotacion_personal, satisfaccion_empleados]),
    check_eq('KPIs de perspectiva sin datos es vacío',
             kpis_por_perspectiva(no_existe, 1), []),
    check_eq('Objetivos fallidos mes 1',
             objetivos_fallidos(1), [oa1, oa3, oa5, oa8, oa10, oa11]),
    check_eq('Objetivos fallidos mes 2',
             objetivos_fallidos(2), [oa1, oa10, oa11]),
    check_eq('Objetivos fallidos mes 3',
             objetivos_fallidos(3), [oa1, oa10]),
    check_eq('Objetivos fallidos mes 4',
             objetivos_fallidos(4), [oa2]),
    check_eq('Objetivos fallidos mes 5',
             objetivos_fallidos(5), [oa2, oa11]),
    check_eq('Objetivos fallidos mes 6',
             objetivos_fallidos(6), [oa2]),
    check('Exportar CSV genera encabezado y fila esperada',
          con_archivo_preservado('reporte_kpis.csv', (
              exportar_csv,
              exists_file('reporte_kpis.csv'),
              read_file_to_string('reporte_kpis.csv', CSV, []),
              sub_string(CSV, _, _, _, 'KPI,Area,Mes,Estado'),
              sub_string(CSV, _, _, _, 'ventas_totales,norte,1,REGULAR')
          ))).


% ============================================================
% 6. VALIDADOR DE INTEGRIDAD
% ============================================================

pruebas_validador :-
    seccion('VALIDADOR DE INTEGRIDAD'),
    check_salida('Validar KPI correcto',
                 validar_kpi(ventas_totales), ['[OK]', 'ventas_totales']),
    check_salida('Integridad global sin errores',
                 validar_integridad, ['[OK]']),
    check_salida('Diagnóstico global del CMI',
                 diagnosticar_cmi, ['DIAGN', '[OK]']),
    check_salida('Validador detecta referencias desordenadas tipo1/tipo2',
                 con_kpi(kpi_invalido2,
                     [ kpis:kpi(kpi_invalido2, financiera, suma, lineal),
                       kpis:naturaleza_kpi(kpi_invalido2, acumulable),
                       kpis:tipo_comparacion(kpi_invalido2, tipo2),
                       kpis:referencias(kpi_invalido2, 100, 50),
                       kpis:meta_anual(kpi_invalido2, 1200),
                       kpis:unidad_kpi(kpi_invalido2, 'u') ],
                     validar_kpi(kpi_invalido2)),
                 ['[ERROR]', 'referencias desordenadas']),
    check_salida('Validador detecta referencias desordenadas tipo3/tipo4',
                 con_kpi(kpi_invalido4,
                     [ kpis:kpi(kpi_invalido4, financiera, promedio, lineal),
                       kpis:naturaleza_kpi(kpi_invalido4, nivel),
                       kpis:tipo_comparacion(kpi_invalido4, tipo3),
                       kpis:referencias_4(kpi_invalido4, 10, 20, 30, 40),
                       kpis:meta_anual(kpi_invalido4, 50),
                       kpis:unidad_kpi(kpi_invalido4, 'u') ],
                     validar_kpi(kpi_invalido4)),
                 ['[ERROR]', 'referencias desordenadas']),
    check_salida('Validador detecta falta de tipo de comparación',
                 con_kpi(kpi_sin_tipo,
                     [ kpis:kpi(kpi_sin_tipo, financiera, suma, lineal),
                       kpis:naturaleza_kpi(kpi_sin_tipo, acumulable),
                       kpis:referencias(kpi_sin_tipo, 1, 2),
                       kpis:meta_anual(kpi_sin_tipo, 1200),
                       kpis:unidad_kpi(kpi_sin_tipo, 'u') ],
                     validar_kpi(kpi_sin_tipo)),
                 ['[ERROR]', 'falta tipo de comparación']),
    check_salida('Validador detecta falta de meta periódica',
                 con_kpi(kpi_plan_sin_meta,
                     [ kpis:kpi(kpi_plan_sin_meta, financiera, suma, planificada),
                       kpis:naturaleza_kpi(kpi_plan_sin_meta, acumulable),
                       kpis:tipo_comparacion(kpi_plan_sin_meta, tipo1),
                       kpis:referencias(kpi_plan_sin_meta, 1, 2),
                       kpis:meta_anual(kpi_plan_sin_meta, 1200),
                       kpis:unidad_kpi(kpi_plan_sin_meta, 'u'),
                       registros:registro(kpi_plan_sin_meta, norte, 1, 5) ],
                     validar_kpi(kpi_plan_sin_meta)),
                 ['[ERROR]', 'metas periódicas']),
    check_salida_siempre('Integridad detecta KPI sin objetivo',
                 con_kpi(kpi_huerfano,
                     [ kpis:kpi(kpi_huerfano, financiera, suma, lineal) ],
                     validar_integridad),
                 ['[ERROR]', 'KPI sin objetivo anual']),
    check_falla('Validar KPI inexistente falla',
                validar_kpi(no_existe)).


% ============================================================
% 7. METAPROGRAMACIÓN (EXPLICADOR)
% ============================================================

pruebas_explicador :-
    seccion('METAPROGRAMACIÓN (EXPLICADOR)'),
    check_salida('Explicar evaluación de KPI acumulable',
                 explicar_evaluacion(ventas_totales, norte, 1),
                 ['EXPLICACIÓN', 'ventas_totales', 'norte', 'REGULAR',
                  'Valor real', 'Meta del periodo', 'Meta acumulada',
                  'Factor de ajuste', 'Referencias ajustadas']),
    check_salida('Explicar evaluación de KPI de nivel',
                 explicar_evaluacion(margen_ganancia, norte, 1),
                 ['EXPLICACIÓN', 'margen_ganancia', 'nivel', 'BIEN',
                  'Valor real', 'Meta del periodo']),
    check('Explicador omite meta acumulada para KPI de nivel',
          ( with_output_to(string(S), explicar_evaluacion(margen_ganancia, norte, 1)),
            sub_string(S, _, _, _, 'nivel'),
            \+ sub_string(S, _, _, _, 'Meta acumulada') )),
    check_salida('Explicar objetivo anual',
                 explicar_objetivo(oa1, 1),
                 ['EXPLICACIÓN OBJETIVO', 'Aumentar ingresos por ventas',
                  'Responsable: Dir. Comercial', 'FALLIDO',
                  'ventas_totales', 'margen_ganancia']),
    check_salida('Explicar objetivo usa el estado agregado de todas las áreas',
                 explicar_objetivo(oa1, 1),
                 ['FALLIDO', 'ventas_totales: MAL', 'margen_ganancia: BIEN']),
    check_falla('Explicar KPI inexistente falla',
                explicar_evaluacion(no_existe, norte, 1)).


% ============================================================
% 8. SIMULACIÓN DECLARATIVA (SIN MUTAR LA BASE)
% ============================================================

pruebas_simulador :-
    seccion('SIMULACIÓN DECLARATIVA (SIN MUTAR LA BASE)'),
    retractall(simulador:historial_sim(_, _, _, _, _, _)),
    check_salida('Historial vacío informa correctamente',
                 ver_historial_simulaciones, ['No hay simulaciones']),
    check_salida('Simular ventas bajas produce MAL',
                 simular(ventas_totales, norte, 1, 10),
                 ['[SIM]', 'Estado:', 'MAL', '[FIN]']),
    check_eq('La simulación no altera el dato original',
             evaluar_kpi(ventas_totales, norte, 1), 'REGULAR'),
    check_eq('Evaluar KPI con overrides vacíos usa el real',
             motor:evaluar_kpi_con(ventas_totales, norte, 1, []), 'REGULAR'),
    check_salida('Simular satisfacción alta produce BIEN',
                 simular(satisfaccion_cliente, norte, 2, 99),
                 ['[SIM]', 'Estado:', 'BIEN', '[FIN]']),
    check_salida('El historial conserva las simulaciones',
                 ver_historial_simulaciones,
                 ['ventas_totales', 'norte', 'MAL',
                  'satisfaccion_cliente', 'BIEN']),
    check_eq('El override produce MAL sin tocar la base',
             motor:evaluar_kpi_con(ventas_totales, norte, 1,
                                   [override(ventas_totales, norte, 1, 10)]),
             'MAL'),
    check_falla('KPI con overrides vacíos y sin datos falla',
                motor:evaluar_kpi_con(ventas_totales, sur, 6, [], _)),
    check_salida_siempre('Simular con KPI inexistente informa ERROR',
                 simular(no_existe, norte, 1, 10),
                 ['[ERROR]', 'KPI inexistente', 'Simulación no realizada']),
    check_salida_siempre('Simular con área inválida informa ERROR',
                 simular(ventas_totales, centro, 1, 10),
                 ['[ERROR]', 'Área inválida', 'Simulación no realizada']),
    check_salida_siempre('Simular con mes inválido informa ERROR',
                 simular(ventas_totales, norte, 13, 10),
                 ['[ERROR]', 'Mes inválido', 'Simulación no realizada']),
    check_salida_siempre('Simular con valor no numérico informa ERROR',
                 simular(ventas_totales, norte, 1, 'abc'),
                 ['[ERROR]', 'Valor no numérico', 'Simulación no realizada']),
    check_falla('Simular con KPI inexistente devuelve fallo',
                with_output_to(string(_), simular(no_existe, norte, 1, 10))),
    check_falla('Simular con área inválida devuelve fallo',
                with_output_to(string(_), simular(ventas_totales, centro, 1, 10))),
    check_falla('Simular con mes inválido devuelve fallo',
                with_output_to(string(_), simular(ventas_totales, norte, 13, 10))),
    check_falla('Simular con valor no numérico devuelve fallo',
                with_output_to(string(_), simular(ventas_totales, norte, 1, 'abc'))),
    retractall(simulador:historial_sim(_, _, _, _, _, _)).


% ============================================================
% 9. GESTIÓN DE REGISTROS (CRUD)
% ============================================================

pruebas_gestion :-
    seccion('GESTIÓN DE REGISTROS (CRUD)'),
    check_salida('Agregar registro informa OK',
                 con_registros_preservados(ventas_totales, norte, 7,
                     agregar_registro(ventas_totales, norte, 7, 1000)),
                 ['[OK]']),
    check('Agregar registro crea el hecho',
          con_registros_preservados(ventas_totales, norte, 7,
              ( agregar_registro(ventas_totales, norte, 7, 1000),
                registro(ventas_totales, norte, 7, 1000) ))),
    check_salida_siempre('Agregar registro con KPI inexistente falla',
                 agregar_registro(no_existe, norte, 1, 10),
                 ['[ERROR]', 'KPI inexistente']),
    check_falla('Agregar registro con KPI inexistente devuelve fallo',
                agregar_registro(no_existe, norte, 1, 10)),
    check_salida_siempre('Agregar registro con área inválida falla',
                 agregar_registro(ventas_totales, centro, 1, 10),
                 ['[ERROR]', 'Área inválida']),
    check_salida_siempre('Agregar registro con mes inválido falla',
                 agregar_registro(ventas_totales, norte, 13, 10),
                 ['[ERROR]', 'Mes inválido']),
    check_salida_siempre('Agregar registro con valor no numérico falla',
                 agregar_registro(ventas_totales, norte, 1, 'abc'),
                 ['[ERROR]', 'Valor no numérico']),
    check_salida('Reemplazar registro informa OK y cantidad',
                 con_registros_preservados(ventas_totales, norte, 1,
                     reemplazar_registro(ventas_totales, norte, 1, 1111)),
                 ['[OK]', 'Registros reemplazados']),
    check('Reemplazar registro sustituye los valores anteriores',
          con_registros_preservados(ventas_totales, norte, 1,
              ( reemplazar_registro(ventas_totales, norte, 1, 1111),
                findall(V, registro(ventas_totales, norte, 1, V), [1111]) ))),
    check_salida('Eliminar registros informa OK y cantidad',
                 con_registros_preservados(ventas_totales, norte, 7,
                     ( agregar_registro(ventas_totales, norte, 7, 888),
                       eliminar_registros(ventas_totales, norte, 7) )),
                 ['[OK]', 'Registros eliminados']),
    check('Eliminar registros borra los hechos',
          con_registros_preservados(ventas_totales, norte, 7,
              ( agregar_registro(ventas_totales, norte, 7, 888),
                eliminar_registros(ventas_totales, norte, 7),
                \+ registro(ventas_totales, norte, 7, _) ))),
    check_salida_siempre('Eliminar registros inexistentes informa INFO',
                 con_registros_preservados(ventas_totales, norte, 7,
                     eliminar_registros(ventas_totales, norte, 7)),
                 ['[INFO]', 'No había registros']),
    check_salida('Listar todos los registros muestra datos',
                 listar_registros,
                 ['KPI', 'Área', 'Mes', 'Valor', 'ventas_totales', 'norte']),
    check_salida('Listar registros filtrados muestra el valor',
                 listar_registros(ventas_totales, norte, 1),
                 ['ventas_totales', 'norte', '1', '600']),
    check_salida('Listar registros filtrados vacíos informa INFO',
                 listar_registros(ventas_totales, norte, 7),
                 ['[INFO]', 'No hay registros']).


% ============================================================
% 10. PERSISTENCIA DE ESTADO
% ============================================================

pruebas_persistencia :-
    seccion('PERSISTENCIA DE ESTADO'),
    check('Guardar estado incluye configuración y datos',
          con_archivo_preservado('estado_cmi.pl', (
              guardar_estado,
              exists_file('estado_cmi.pl'),
              read_file_to_string('estado_cmi.pl', Contenido, []),
              sub_string(Contenido, _, _, _, 'kpi('),
              sub_string(Contenido, _, _, _, 'naturaleza_kpi('),
              sub_string(Contenido, _, _, _, 'referencias('),
              sub_string(Contenido, _, _, _, 'meta_periodica('),
              sub_string(Contenido, _, _, _, 'unidad_kpi('),
              sub_string(Contenido, _, _, _, 'registro(')
          ))),
    check('Guardar/cargar conserva toda la configuración de un KPI temporal',
          con_archivo_preservado('estado_cmi.pl', (
              limpiar_kpi_sintetico(kpi_roundtrip),
              assertz(kpis:kpi(kpi_roundtrip, financiera, suma, planificada)),
              assertz(kpis:naturaleza_kpi(kpi_roundtrip, acumulable)),
              assertz(kpis:tipo_comparacion(kpi_roundtrip, tipo1)),
              assertz(kpis:referencias(kpi_roundtrip, 1, 2)),
              assertz(kpis:meta_anual(kpi_roundtrip, 1200)),
              assertz(kpis:meta_periodica(kpi_roundtrip, 1, 100)),
              assertz(kpis:unidad_kpi(kpi_roundtrip, 'u')),
              assertz(registros:registro(kpi_roundtrip, norte, 1, 50)),
              assertz(simulador:historial_sim(1.0, kpi_roundtrip, norte, 1, 50, 'BIEN')),
              guardar_estado,
              limpiar_kpi_sintetico(kpi_roundtrip),
              retractall(simulador:historial_sim(_, kpi_roundtrip, _, _, _, _)),
              \+ kpi(kpi_roundtrip, _, _, _),
              cargar_estado,
              kpi(kpi_roundtrip, _, _, planificada),
              naturaleza_kpi(kpi_roundtrip, acumulable),
              tipo_comparacion(kpi_roundtrip, tipo1),
              referencias(kpi_roundtrip, 1, 2),
              meta_anual(kpi_roundtrip, 1200),
              meta_periodica(kpi_roundtrip, 1, 100),
              unidad_kpi(kpi_roundtrip, 'u'),
              registro(kpi_roundtrip, norte, 1, 50),
              simulador:historial_sim(1.0, kpi_roundtrip, norte, 1, 50, 'BIEN'),
              limpiar_kpi_sintetico(kpi_roundtrip),
              retractall(simulador:historial_sim(_, kpi_roundtrip, _, _, _, _))
          ))),
    check_salida('Guardar y cargar estado informa OK',
                 con_archivo_preservado('estado_cmi.pl',
                     (guardar_estado, cargar_estado)),
                 ['[OK]']),
    check_salida('Cargar sin estado previo informa INFO',
                 con_archivo_preservado('estado_cmi.pl',
                     (limpiar_archivo('estado_cmi.pl'), cargar_estado)),
                 ['[INFO]', 'No hay estado']),
    check_salida('Cargar estado incompatible informa ERROR',
                 con_archivo_preservado('estado_cmi.pl',
                     (escribir_archivo('estado_cmi.pl',
                          'kpi(ventas_totales, financiera, suma, lineal).\n'),
                      cargar_estado)),
                 ['[ERROR]', 'incompatible']).


% ============================================================
% 11. INTERFAZ DE CONSOLA
% ============================================================

pruebas_interfaz :-
    seccion('INTERFAZ DE CONSOLA'),
    check_salida('write_color imprime el mensaje',
                 write_color('mensaje de prueba', cyan),
                 ['mensaje de prueba']),
    check_salida('imprimir_estado BIEN',
                 imprimir_estado(ventas_totales, 'BIEN'),
                 ['ventas_totales', 'BIEN']),
    check_salida('imprimir_estado REGULAR',
                 imprimir_estado(ventas_totales, 'REGULAR'),
                 ['ventas_totales', 'REGULAR']),
    check_salida('imprimir_estado MAL',
                 imprimir_estado(ventas_totales, 'MAL'),
                 ['ventas_totales', 'MAL']),
    check_salida('imprimir_estado desconocido',
                 imprimir_estado(ventas_totales, 'OTRO'),
                 ['ventas_totales', 'SIN ESTADO']).


% ============================================================
% 12. ENTRADA ROBUSTA DEL MENÚ
% ============================================================

pruebas_menu :-
    seccion('ENTRADA ROBUSTA DEL MENÚ'),
    check_salida('menú: rechaza mes inválido y luego acepta 3',
                 con_entrada([13, 3],
                     ( menu:leer_mes(Mes), Mes == 3 )),
                 ['[ERROR]', 'entre 1 y 12']),
    check_salida('menú: rechaza área inválida y luego acepta norte',
                 con_entrada([centro, norte],
                     ( menu:leer_area(Area), Area == norte )),
                 ['[ERROR]', 'Área inválida']),
    check_salida('menú: rechaza KPI inexistente y luego acepta uno válido',
                 con_entrada([no_existe, ventas_totales],
                     ( menu:leer_kpi(KPI), KPI == ventas_totales )),
                 ['[ERROR]', 'KPI inexistente']),
    check_salida('menú: rechaza texto donde se espera un entero',
                 con_entrada([abc, 5],
                     ( menu:leer_entero('Número: ', N), N == 5 )),
                 ['[ERROR]', 'número entero']),
    check_salida('menú: rechaza texto donde se espera un número',
                 con_entrada([abc, 12.5],
                     ( menu:leer_numero('Valor: ', N2), N2 =:= 12.5 )),
                 ['[ERROR]', 'valor numérico']),
    check('menú: ante EOF cancela la entrada con excepción controlada',
          con_entrada([],
              catch(menu:leer_entero('Número: ', _), entrada_cancelada, true))).
