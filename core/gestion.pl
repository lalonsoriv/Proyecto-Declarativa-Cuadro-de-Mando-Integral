:- encoding(utf8).
:- module(gestion, [agregar_registro/4, reemplazar_registro/4,
                    eliminar_registros/3, listar_registros/0,
                    listar_registros/3, validar_registro/4]).
:- use_module('../data/kpis').
:- use_module('../data/registros').
:- use_module('../users/interfaz').

agregar_registro(KPI, Area, Mes, Valor) :-
    (   validar_registro(KPI, Area, Mes, Valor) ->
        assertz(registros:registro(KPI, Area, Mes, Valor)),
        write_color('[OK] Registro agregado.', green)
    ;   write_color('[ERROR] No se agregó el registro.', red),
        fail
    ).

reemplazar_registro(KPI, Area, Mes, Valor) :-
    validar_registro(KPI, Area, Mes, Valor),
    findall(V, registro(KPI, Area, Mes, V), Anteriores),
    retractall(registros:registro(KPI, Area, Mes, _)),
    assertz(registros:registro(KPI, Area, Mes, Valor)),
    length(Anteriores, Cantidad),
    format('[OK] Registros reemplazados en ~w/~w mes ~w: ~w.~n',
           [KPI, Area, Mes, Cantidad]).

eliminar_registros(KPI, Area, Mes) :-
    findall(V, registro(KPI, Area, Mes, V), Anteriores),
    retractall(registros:registro(KPI, Area, Mes, _)),
    length(Anteriores, Cantidad),
    (   Cantidad > 0 ->
        format('[OK] Registros eliminados en ~w/~w mes ~w: ~w.~n',
               [KPI, Area, Mes, Cantidad])
    ;   format('[INFO] No había registros en ~w/~w mes ~w.~n',
               [KPI, Area, Mes]) ).

listar_registros :-
    format('KPI | Área | Mes | Valor~n'),
    forall(registro(KPI, Area, Mes, Valor),
           format('~w | ~w | ~w | ~w~n', [KPI, Area, Mes, Valor])).

listar_registros(KPI, Area, Mes) :-
    findall(V, registro(KPI, Area, Mes, V), Valores),
    (   Valores == [] ->
        format('[INFO] No hay registros para ~w/~w mes ~w.~n', [KPI, Area, Mes])
    ;   forall(member(Valor, Valores),
               format('~w | ~w | ~w | ~w~n', [KPI, Area, Mes, Valor])) ).

validar_registro(KPI, Area, Mes, Valor) :-
    (   kpi(KPI, _, _, _) -> true
    ;   format('[ERROR] KPI inexistente: ~w~n', [KPI]), fail ),
    (   member(Area, [norte, sur, este, rrhh]) -> true
    ;   format('[ERROR] Área inválida: ~w~n', [Area]), fail ),
    (   integer(Mes), Mes >= 1, Mes =< 12 -> true
    ;   format('[ERROR] Mes inválido (1-12): ~w~n', [Mes]), fail ),
    (   number(Valor) -> true
    ;   format('[ERROR] Valor no numérico: ~w~n', [Valor]), fail ).
