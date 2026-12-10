:- encoding(utf8).
:- module(persistencia, [guardar_estado/0, cargar_estado/0]).
:- use_module('../data/kpis').
:- use_module('../data/registros').
:- use_module('simulador').
:- use_module('../users/interfaz').

guardar_estado :-
    setup_call_cleanup(
        open('estado_cmi.pl', write, Flujo),
        guardar_estado_flujo(Flujo),
        close(Flujo)),
    write_color('[OK] Estado guardado en estado_cmi.pl', green).

guardar_estado_flujo(Flujo) :-
    format(Flujo, '% --- ESTADO GUARDADO DINÁMICAMENTE ---~n', []),
    guardar_hecho(Flujo, estado_version(2)),
    forall(kpis:kpi(A, B, C, D), guardar_hecho(Flujo, kpi(A, B, C, D))),
    forall(kpis:naturaleza_kpi(A, B), guardar_hecho(Flujo, naturaleza_kpi(A, B))),
    forall(kpis:tipo_comparacion(A, B), guardar_hecho(Flujo, tipo_comparacion(A, B))),
    forall(kpis:referencias(A, B, C), guardar_hecho(Flujo, referencias(A, B, C))),
    forall(kpis:referencias_4(A, B, C, D, E), guardar_hecho(Flujo, referencias_4(A, B, C, D, E))),
    forall(kpis:meta_anual(A, B), guardar_hecho(Flujo, meta_anual(A, B))),
    forall(kpis:meta_periodica(A, B, C), guardar_hecho(Flujo, meta_periodica(A, B, C))),
    forall(kpis:unidad_kpi(A, B), guardar_hecho(Flujo, unidad_kpi(A, B))),
    forall(registros:registro(A, B, C, D), guardar_hecho(Flujo, registro(A, B, C, D))),
    forall(simulador:historial_sim(A, B, C, D, E, F),
           guardar_hecho(Flujo, historial_sim(A, B, C, D, E, F))).

guardar_hecho(Flujo, Hecho) :-
    format(Flujo, '~q.~n', [Hecho]).

cargar_estado :-
    (   exists_file('estado_cmi.pl') ->
        setup_call_cleanup(
            open('estado_cmi.pl', read, Flujo),
            cargar_estado_flujo(Flujo),
            close(Flujo))
    ;   write_color('[INFO] No hay estado guardado previo.', yellow) ).

cargar_estado_flujo(Flujo) :-
    read(Flujo, Primer),
    (   Primer == estado_version(2) ->
        cargar_hechos(Flujo),
        write_color('[OK] Estado cargado desde estado_cmi.pl', green)
    ;   write_color('[ERROR] Estado incompatible o corrupto; no se cargó.', red)
    ).

cargar_hechos(Flujo) :-
    read(Flujo, Hecho),
    (   Hecho == end_of_file ->
        true
    ;   cargar_hecho(Hecho),
        cargar_hechos(Flujo)
    ).

cargar_hecho(kpi(A, B, C, D)) :-
    !, retractall(kpis:kpi(A, B, C, D)), assertz(kpis:kpi(A, B, C, D)).
cargar_hecho(naturaleza_kpi(A, B)) :-
    !, retractall(kpis:naturaleza_kpi(A, B)), assertz(kpis:naturaleza_kpi(A, B)).
cargar_hecho(tipo_comparacion(A, B)) :-
    !, retractall(kpis:tipo_comparacion(A, B)), assertz(kpis:tipo_comparacion(A, B)).
cargar_hecho(referencias(A, B, C)) :-
    !, retractall(kpis:referencias(A, B, C)), assertz(kpis:referencias(A, B, C)).
cargar_hecho(referencias_4(A, B, C, D, E)) :-
    !, retractall(kpis:referencias_4(A, B, C, D, E)),
       assertz(kpis:referencias_4(A, B, C, D, E)).
cargar_hecho(meta_anual(A, B)) :-
    !, retractall(kpis:meta_anual(A, B)), assertz(kpis:meta_anual(A, B)).
cargar_hecho(meta_periodica(A, B, C)) :-
    !, retractall(kpis:meta_periodica(A, B, C)), assertz(kpis:meta_periodica(A, B, C)).
cargar_hecho(unidad_kpi(A, B)) :-
    !, retractall(kpis:unidad_kpi(A, B)), assertz(kpis:unidad_kpi(A, B)).
cargar_hecho(registro(A, B, C, D)) :-
    !, retractall(registros:registro(A, B, C, D)),
       assertz(registros:registro(A, B, C, D)).
cargar_hecho(historial_sim(A, B, C, D, E, F)) :-
    !, retractall(simulador:historial_sim(A, B, C, D, E, F)),
       assertz(simulador:historial_sim(A, B, C, D, E, F)).
cargar_hecho(_).
