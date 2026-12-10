:- encoding(utf8).
:- module(motor, [evaluar_kpi/4, evaluar_kpi_con/5, evaluar_kpi_global/3,
                  evaluar_objetivo_anual/3, recalcular_valor_real/4,
                  calcular_meta_acumulada/3, calcular_meta_periodo/3,
                  factor_ajuste/3, evaluar_segun_tipo/5, evaluar_valor/4]).
:- use_module('../data/kpis').
:- use_module('../data/objetivos').
:- use_module('../data/registros').

evaluar_kpi(KPI, Area, Mes, Estado) :-
    evaluar_kpi_con(KPI, Area, Mes, [], Estado).

evaluar_kpi_con(KPI, Area, Mes, Overrides, Estado) :-
    recalcular_valor_real_con(KPI, Area, Mes, Overrides, ValorReal),
    evaluar_valor(KPI, ValorReal, Mes, Estado).

evaluar_valor(KPI, Valor, Mes, Estado) :-
    factor_ajuste(KPI, Mes, Factor),
    tipo_comparacion(KPI, Tipo),
    evaluar_segun_tipo(Tipo, KPI, Valor, Factor, Estado).

calcular_meta_periodo(KPI, Mes, MetaPeriodo) :-
    kpi(KPI, _, _, TipoPlan),
    naturaleza_kpi(KPI, Naturaleza),
    meta_anual(KPI, MetaAnual),
    (   TipoPlan == lineal ->
        (   Naturaleza == acumulable -> MetaPeriodo is MetaAnual / 12
        ;   MetaPeriodo = MetaAnual )
    ;   meta_periodica(KPI, Mes, MetaPeriodo) ).

factor_ajuste(KPI, Mes, Factor) :-
    calcular_meta_periodo(KPI, Mes, MetaPeriodo),
    meta_anual(KPI, MetaAnual),
    MetaAnual =\= 0,
    Factor is MetaPeriodo / MetaAnual.

calcular_meta_acumulada(KPI, Mes, MetaAcumulada) :-
    kpi(KPI, _, _, TipoPlan),
    naturaleza_kpi(KPI, Naturaleza),
    meta_anual(KPI, MetaAnual),
    (   TipoPlan == lineal ->
        (   Naturaleza == acumulable -> MetaAcumulada is (MetaAnual / 12) * Mes
        ;   MetaAcumulada = MetaAnual )
    ;   (   Naturaleza == acumulable ->
            findall(Meta, (between(1, Mes, M), meta_periodica(KPI, M, Meta)), Metas),
            sum_list(Metas, MetaAcumulada)
        ;   calcular_meta_periodo(KPI, Mes, MetaAcumulada)
        )
    ).

recalcular_valor_real(KPI, Area, Mes, ValorReal) :-
    recalcular_valor_real_con(KPI, Area, Mes, [], ValorReal).

recalcular_valor_real_con(KPI, Area, Mes, Overrides, ValorReal) :-
    (   memberchk(override(KPI, Area, Mes, Valor), Overrides)
    ->  Valores = [Valor]
    ;   findall(V, registro(KPI, Area, Mes, V), Valores)
    ),
    Valores \== [],
    kpi(KPI, _, Metodo, _),
    calcular_metodo(Metodo, Valores, ValorReal).

calcular_metodo(suma, Valores, ValorReal) :-
    sum_list(Valores, ValorReal).

calcular_metodo(promedio, Valores, ValorReal) :-
    sum_list(Valores, Suma),
    length(Valores, N),
    ValorReal is Suma / N.

calcular_metodo(ultimo, Valores, ValorReal) :-
    last(Valores, ValorReal).

evaluar_segun_tipo(tipo1, KPI, V, Factor, Estado) :-
    referencias(KPI, RMenor, RMayor),
    RMenor_Esc is RMenor * Factor, RMayor_Esc is RMayor * Factor,
    ( V >= RMayor_Esc -> Estado = 'BIEN' ; V =< RMenor_Esc -> Estado = 'MAL' ; Estado = 'REGULAR' ).

evaluar_segun_tipo(tipo2, KPI, V, Factor, Estado) :-
    referencias(KPI, RMenor, RMayor),
    RMenor_Esc is RMenor * Factor, RMayor_Esc is RMayor * Factor,
    ( V =< RMenor_Esc -> Estado = 'BIEN' ; V >= RMayor_Esc -> Estado = 'MAL' ; Estado = 'REGULAR' ).

evaluar_segun_tipo(tipo3, KPI, V, Factor, Estado) :-
    referencias_4(KPI, R1, R2, R3, R4),
    R1_Esc is R1 * Factor, R2_Esc is R2 * Factor,
    R3_Esc is R3 * Factor, R4_Esc is R4 * Factor,
    ( V =< R2_Esc, V >= R3_Esc -> Estado = 'BIEN'
    ; V =< R1_Esc, V > R2_Esc  -> Estado = 'REGULAR'
    ; V < R3_Esc,  V >= R4_Esc -> Estado = 'REGULAR'
    ; Estado = 'MAL' ).

evaluar_segun_tipo(tipo4, KPI, V, Factor, Estado) :-
    referencias_4(KPI, R1, R2, R3, R4),
    R1_Esc is R1 * Factor, R2_Esc is R2 * Factor,
    R3_Esc is R3 * Factor, R4_Esc is R4 * Factor,
    ( V >= R1_Esc -> Estado = 'BIEN'
    ; V =< R4_Esc -> Estado = 'BIEN'
    ; V =< R1_Esc, V > R2_Esc -> Estado = 'REGULAR'
    ; V < R3_Esc,  V >= R4_Esc -> Estado = 'REGULAR'
    ; Estado = 'MAL' ).

% Estado de un KPI agregando todas las áreas con datos en el mes.
evaluar_kpi_global(KPI, Mes, Estado) :-
    findall(Est, (registro(KPI, Area, Mes, _), evaluar_kpi(KPI, Area, Mes, Est)), ListaEstados),
    (   ListaEstados == [] -> Estado = 'SIN_DATOS'
    ;   member('MAL', ListaEstados) -> Estado = 'MAL'
    ;   member('REGULAR', ListaEstados) -> Estado = 'REGULAR'
    ;   Estado = 'BIEN' ).

evaluar_objetivo_anual(IdObjetivo, Mes, Estado) :-
    objetivo_anual(IdObjetivo, _, _, _),
    findall(KPI, kpi_objetivo(KPI, IdObjetivo), ListaKPIs),
    ListaKPIs \== [],
    evaluar_lista_kpis(ListaKPIs, Mes, EstadosKPIs),
    ( member('MAL', EstadosKPIs) -> Estado = 'FALLIDO'
    ; member('REGULAR', EstadosKPIs) -> Estado = 'EN_RIESGO'
    ; member('BIEN', EstadosKPIs) -> Estado = 'CUMPLIDO'
    ; Estado = 'SIN_DATOS' ).

evaluar_lista_kpis([], _, []).
evaluar_lista_kpis([KPI|Resto], Mes, [EstadoFinal|EstadosResto]) :-
    evaluar_kpi_global(KPI, Mes, EstadoFinal),
    evaluar_lista_kpis(Resto, Mes, EstadosResto).
