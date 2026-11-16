:- module(explicador, [explicar_evaluacion/3, explicar_objetivo/2]).
:- use_module('../data/kpis').
:- use_module('../data/objetivos').
:- use_module('motor').

explicar_evaluacion(KPI, Area, Mes) :-
    evaluar_kpi(KPI, Area, Mes, Estado),
    recalcular_valor_real(KPI, Area, Mes, ValorReal),
    calcular_meta_periodo(KPI, Mes, MetaPeriodo),
    meta_anual(KPI, MetaAnual),
    factor_ajuste(KPI, Mes, Factor),
    naturaleza_kpi(KPI, Naturaleza),
    tipo_comparacion(KPI, Tipo),
    (   unidad_kpi(KPI, Unidad) -> true
    ;   Unidad = '' ),
    nl, writeln('--- EXPLICACION ---'),
    format('El KPI ~w en ~w (Mes ~w) fue evaluado como: ~w~n', [KPI, Area, Mes, Estado]),
    format('Naturaleza del KPI: ~w~n', [Naturaleza]),
    format('Valor real calculado: ~2f ~w~n', [ValorReal, Unidad]),
    format('Meta del periodo: ~2f (Meta anual: ~w)~n', [MetaPeriodo, MetaAnual]),
    (   Naturaleza == acumulable ->
        calcular_meta_acumulada(KPI, Mes, MetaAcumulada),
        format('Meta acumulada: ~2f~n', [MetaAcumulada])
    ;   true ),
    format('Factor de ajuste: ~3f~n', [Factor]),
    (   (Tipo == tipo1 ; Tipo == tipo2) ->
        referencias(KPI, RMenor, RMayor),
        format('Referencias ajustadas: Menor=~2f, Mayor=~2f~n',
               [RMenor*Factor, RMayor*Factor])
    ;   referencias_4(KPI, R1, R2, R3, R4),
        format('Referencias ajustadas: R1=~2f, R2=~2f, R3=~2f, R4=~2f~n',
               [R1*Factor, R2*Factor, R3*Factor, R4*Factor])
    ).

explicar_objetivo(IdObj, Mes) :-
    evaluar_objetivo_anual(IdObj, Mes, EstadoObj),
    objetivo_anual(IdObj, _, _, Desc),
    (   responsable_objetivo(IdObj, Responsable) -> true
    ;   Responsable = 'Sin responsable' ),
    nl, format('--- EXPLICACION OBJETIVO: ~w ---~n', [Desc]),
    format('Responsable: ~w~n', [Responsable]),
    format('Estado del objetivo: ~w~n', [EstadoObj]),
    format('Desglose de KPIs:~n'),
    forall(kpi_objetivo(KPI, IdObj),
           ( (evaluar_kpi(KPI, _, Mes, EstKPI) -> true ; EstKPI = 'SIN DATOS'),
             format('  - ~w: ~w~n', [KPI, EstKPI]))).
