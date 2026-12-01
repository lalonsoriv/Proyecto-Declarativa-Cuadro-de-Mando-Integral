:- module(simulador, [simular/4, ver_historial_simulaciones/0, evaluar_kpi_simulado/4]).
:- dynamic historial_sim/6.
:- dynamic registro_simulado/4.
:- use_module('../data/kpis').
:- use_module('../data/objetivos').
:- use_module('../data/registros').
:- use_module('motor').
:- use_module('gestion').
:- use_module('../users/interfaz').

simular(KPI, Area, Mes, NuevoValor) :-
    (   validar_registro(KPI, Area, Mes, NuevoValor) ->
        simular_valido(KPI, Area, Mes, NuevoValor)
    ;   write_color('[ERROR] Simulacion no realizada.', red),
        fail ).

simular_valido(KPI, Area, Mes, NuevoValor) :-
    write_color('[SIM] Simulando nuevo valor...', cyan),
    asserta(registro_simulado(KPI, Area, Mes, NuevoValor)),
    (   evaluar_kpi_simulado(KPI, Area, Mes, Estado) ->
        write_color('[RESULTADO] Estado: ', green), write_color(Estado, yellow),
        get_time(T), assertz(historial_sim(T, KPI, Area, Mes, NuevoValor, Estado))
    ;   write_color('No se pudo evaluar.', red) ),
    retractall(registro_simulado(KPI, Area, Mes, _)),
    write_color('[LIMPIEZA] Simulacion terminada.', cyan).

evaluar_kpi_simulado(KPI, Area, Mes, Estado) :-
    (   registro_simulado(KPI, Area, Mes, ValorSimulado) -> ValorReal = ValorSimulado
    ;   recalcular_valor_real(KPI, Area, Mes, ValorReal) ),
    evaluar_valor(KPI, ValorReal, Mes, Estado).

ver_historial_simulaciones :-
    write_color('--- HISTORIAL DE SIMULACIONES ---', blue),
    (   findall(h(T, K, A, M, V, E), historial_sim(T, K, A, M, V, E), Historial),
        Historial \== [] ->
        forall(member(h(_, K, A, M, V, E), Historial),
               format('KPI: ~w | Area: ~w | Mes: ~w | Valor: ~w -> ~w~n', [K, A, M, V, E]))
    ;   write_color('No hay simulaciones registradas.', yellow) ).