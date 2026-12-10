:- encoding(utf8).
:- module(validador, [diagnosticar_cmi/0, validar_kpi/1, validar_integridad/0]).
:- use_module('../data/kpis').
:- use_module('../data/objetivos').
:- use_module('../data/registros').
:- use_module('../data/perspectivas').

validar_kpi(KPI) :-
    (   kpi(KPI, _, _, _) ->
        findall(Error, error_kpi(KPI, Error), Errores),
        (   Errores == [] ->
            format('[OK] ~w: configuración válida.~n', [KPI])
        ;   forall(member(Error, Errores),
                   format('[ERROR] ~w: ~w~n', [KPI, Error]))
        )
    ;   format('[ERROR] KPI inexistente: ~w~n', [KPI]),
        fail
    ).

error_kpi(KPI, 'falta tipo de comparación') :-
    \+ tipo_comparacion(KPI, _).
error_kpi(KPI, 'tipo de comparación inválido') :-
    tipo_comparacion(KPI, Tipo),
    \+ member(Tipo, [tipo1, tipo2, tipo3, tipo4]).
error_kpi(KPI, 'falta naturaleza del KPI') :-
    \+ naturaleza_kpi(KPI, _).
error_kpi(KPI, 'naturaleza inválida') :-
    naturaleza_kpi(KPI, Naturaleza),
    \+ member(Naturaleza, [acumulable, nivel]).
error_kpi(KPI, 'falta meta anual') :-
    \+ meta_anual(KPI, _).
error_kpi(KPI, 'meta anual no positiva') :-
    meta_anual(KPI, Meta),
    ( \+ number(Meta) ; Meta =< 0 ).
error_kpi(KPI, 'método de cálculo inválido') :-
    kpi(KPI, _, Metodo, _),
    \+ member(Metodo, [suma, promedio, ultimo]).
error_kpi(KPI, 'plan inválido') :-
    kpi(KPI, _, _, Plan),
    \+ member(Plan, [lineal, planificada]).
error_kpi(KPI, 'faltan referencias') :-
    tipo_comparacion(KPI, Tipo),
    member(Tipo, [tipo1, tipo2]),
    \+ referencias(KPI, _, _).
error_kpi(KPI, 'referencias desordenadas (menor < mayor)') :-
    tipo_comparacion(KPI, Tipo),
    member(Tipo, [tipo1, tipo2]),
    referencias(KPI, Menor, Mayor),
    ( \+ number(Menor) ; \+ number(Mayor) ; Menor >= Mayor ).
error_kpi(KPI, 'faltan referencias de cuatro niveles') :-
    tipo_comparacion(KPI, Tipo),
    member(Tipo, [tipo3, tipo4]),
    \+ referencias_4(KPI, _, _, _, _).
error_kpi(KPI, 'referencias desordenadas (R1>R2>R3>R4)') :-
    tipo_comparacion(KPI, Tipo),
    member(Tipo, [tipo3, tipo4]),
    referencias_4(KPI, R1, R2, R3, R4),
    ( \+ number(R1) ; \+ number(R2) ; \+ number(R3) ; \+ number(R4) ;
      \+ ( R1 > R2, R2 > R3, R3 > R4 ) ).
error_kpi(KPI, 'falta unidad de medida') :-
    \+ unidad_kpi(KPI, _).
error_kpi(KPI, Error) :-
    kpi(KPI, _, _, planificada),
    findall(Mes, (registro(KPI, _, Mes, _), \+ meta_periodica(KPI, Mes, _)), Meses0),
    sort(Meses0, Meses),
    Meses \== [],
    format(atom(Error), 'faltan metas periódicas para los meses ~w', [Meses]).

validar_integridad :-
    findall(Error, error_integridad(Error), Errores),
    (   Errores == [] ->
        format('[OK] Integridad global correcta.~n', [])
    ;   forall(member(Error, Errores),
               format('[ERROR] ~w~n', [Error])) ),
    Errores == [].

error_integridad(Error) :-
    objetivo_estrategico(Id, _, Perspectiva),
    \+ perspectiva(Perspectiva),
    format(atom(Error), 'objetivo estratégico ~w con perspectiva inválida: ~w',
           [Id, Perspectiva]).
error_integridad(Error) :-
    objetivo_anual(Id, OE, _, _),
    \+ objetivo_estrategico(OE, _, _),
    format(atom(Error), 'objetivo anual ~w referencia objetivo estratégico inexistente: ~w',
           [Id, OE]).
error_integridad(Error) :-
    kpi_objetivo(KPI, Id),
    \+ kpi(KPI, _, _, _),
    format(atom(Error), 'asociación KPI-objetivo con KPI inexistente: ~w -> ~w',
           [KPI, Id]).
error_integridad(Error) :-
    kpi_objetivo(KPI, Id),
    \+ objetivo_anual(Id, _, _, _),
    format(atom(Error), 'asociación KPI-objetivo con objetivo inexistente: ~w -> ~w',
           [KPI, Id]).
error_integridad(Error) :-
    kpi(KPI, _, _, _),
    \+ kpi_objetivo(KPI, _),
    format(atom(Error), 'KPI sin objetivo anual: ~w', [KPI]).
error_integridad(Error) :-
    objetivo_anual(Id, _, _, _),
    \+ responsable_objetivo(Id, _),
    format(atom(Error), 'objetivo anual sin responsable: ~w', [Id]).
error_integridad(Error) :-
    registro(KPI, _, _, _),
    \+ kpi(KPI, _, _, _),
    format(atom(Error), 'registro con KPI inexistente: ~w', [KPI]).
error_integridad(Error) :-
    registro(_, Area, _, _),
    \+ member(Area, [norte, sur, este, rrhh]),
    format(atom(Error), 'registro con área inválida: ~w', [Area]).
error_integridad(Error) :-
    registro(_, _, Mes, _),
    \+ ( integer(Mes), Mes >= 1, Mes =< 12 ),
    format(atom(Error), 'registro con mes inválido: ~w', [Mes]).
error_integridad(Error) :-
    registro(_, _, _, Valor),
    \+ number(Valor),
    format(atom(Error), 'registro con valor no numérico: ~w', [Valor]).
error_integridad(Error) :-
    referencias(KPI, _, _),
    \+ kpi(KPI, _, _, _),
    format(atom(Error), 'referencias de KPI inexistente: ~w', [KPI]).
error_integridad(Error) :-
    referencias_4(KPI, _, _, _, _),
    \+ kpi(KPI, _, _, _),
    format(atom(Error), 'referencias_4 de KPI inexistente: ~w', [KPI]).
error_integridad(Error) :-
    meta_anual(KPI, _),
    \+ kpi(KPI, _, _, _),
    format(atom(Error), 'meta anual de KPI inexistente: ~w', [KPI]).
error_integridad(Error) :-
    meta_periodica(KPI, _, _),
    \+ kpi(KPI, _, _, _),
    format(atom(Error), 'meta periódica de KPI inexistente: ~w', [KPI]).
error_integridad('hay KPIs duplicados') :-
    findall(KPI, kpi(KPI, _, _, _), Lista),
    sort(Lista, Unicos),
    length(Lista, N),
    length(Unicos, M),
    N \== M.
error_integridad('hay objetivos anuales duplicados') :-
    findall(Id, objetivo_anual(Id, _, _, _), Lista),
    sort(Lista, Unicos),
    length(Lista, N),
    length(Unicos, M),
    N \== M.

diagnosticar_cmi :-
    writeln('--- DIAGNÓSTICO DEL CMI ---'),
    findall(KPI, kpi(KPI, _, _, _), KPIs),
    forall(member(KPI, KPIs), validar_kpi(KPI)),
    validar_integridad.
