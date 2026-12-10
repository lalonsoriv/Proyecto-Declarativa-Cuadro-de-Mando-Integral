:- encoding(utf8).
:- module(menu, [menu/0]).
:- use_module(library(readutil)).
:- use_module('../data/kpis').
:- use_module('../core/reportes').
:- use_module('../core/validador').
:- use_module('../core/explicador').
:- use_module('../core/simulador').
:- use_module('../core/persistencia').
:- use_module('../core/gestion').
:- use_module('interfaz').


menu :-
    catch(menu_principal, entrada_cancelada,
          ( nl, write_color('Entrada cancelada. Saliendo del sistema...', red), nl )).

menu_principal :-
    nl, write_color('=========================================', blue),
    write_color('   SISTEMA EXPERTO CMI - MENÚ PRINCIPAL ', blue),
    write_color('=========================================', blue),
    write_color('1. Ver Tablero de un Área', cyan),
    write_color('2. Explicar Evaluación de un KPI', cyan),
    write_color('3. Simulador What-If', cyan),
    write_color('4. Ver Historial de Simulaciones', cyan),
    write_color('5. Diagnosticar calidad de datos', cyan),
    write_color('6. Exportar Reporte a CSV', cyan),
    write_color('7. Guardar Estado Actual', cyan),
    write_color('8. Agregar Registro', cyan),
    write_color('9. Reemplazar Registros', cyan),
    write_color('10. Eliminar Registros', cyan),
    write_color('11. Listar Registros', cyan),
    write_color('0. Salir', red),
    leer_entero('Elige una opción (0-11): ', Opcion),
    ejecutar_opcion(Opcion).

ejecutar_opcion(1) :-
    leer_mes(Mes),
    leer_area(Area),
    (   tablero_area(Mes, Area, Tablero) ->
        write_color('Resultados:', green), nl,
        forall(member(estado(K, E), Tablero), imprimir_estado(K, E))
    ;   write_color('No hay datos para esa área y mes.', red) ),
    menu.

ejecutar_opcion(2) :-
    leer_kpi(KPI),
    leer_area(Area),
    leer_mes(Mes),
    (   explicar_evaluacion(KPI, Area, Mes) ->
        true
    ;   write_color('No se pudo generar la explicación (verifica los datos).', red) ),
    menu.

ejecutar_opcion(3) :-
    leer_kpi(KPI),
    leer_area(Area),
    leer_mes(Mes),
    leer_numero('Ingresa el nuevo valor simulado: ', Val),
    simular(KPI, Area, Mes, Val),
    menu.

ejecutar_opcion(4) :- ver_historial_simulaciones, menu.
ejecutar_opcion(5) :- diagnosticar_cmi, menu.
ejecutar_opcion(6) :- exportar_csv, menu.
ejecutar_opcion(7) :- guardar_estado, menu.
ejecutar_opcion(8) :-
    leer_kpi(KPI),
    leer_area(Area),
    leer_mes(Mes),
    leer_numero('Ingresa el valor: ', Valor),
    agregar_registro(KPI, Area, Mes, Valor),
    menu.
ejecutar_opcion(9) :-
    leer_kpi(KPI),
    leer_area(Area),
    leer_mes(Mes),
    leer_numero('Ingresa el nuevo valor: ', Valor),
    reemplazar_registro(KPI, Area, Mes, Valor),
    menu.
ejecutar_opcion(10) :-
    leer_kpi(KPI),
    leer_area(Area),
    leer_mes(Mes),
    eliminar_registros(KPI, Area, Mes),
    menu.
ejecutar_opcion(11) :- listar_registros, menu.
ejecutar_opcion(0) :- write_color('Saliendo del sistema...', green), nl.
ejecutar_opcion(_) :- write_color('Opción no válida (0-11).', red), nl, menu.

% ---------- Lectura robusta de entrada ----------

leer_termino(Mensaje, Termino) :-
    write(Mensaje), flush_output(user_output),
    current_input(Entrada),
    (   catch(read_line_to_string(Entrada, Linea), _, fail) ->
        true
    ;   Linea = end_of_file
    ),
    (   Linea == end_of_file ->
        throw(entrada_cancelada)
    ;   catch(term_string(Termino, Linea, []), _, fail) ->
        true
    ;   Termino = invalido
    ).

leer_entero(Mensaje, Numero) :-
    leer_termino(Mensaje, Termino),
    (   integer(Termino) ->
        Numero = Termino
    ;   write_color('[ERROR] Debes ingresar un número entero.', red), nl,
        leer_entero(Mensaje, Numero)
    ).

leer_numero(Mensaje, Numero) :-
    leer_termino(Mensaje, Termino),
    (   number(Termino) ->
        Numero = Termino
    ;   write_color('[ERROR] Debes ingresar un valor numérico.', red), nl,
        leer_numero(Mensaje, Numero)
    ).

leer_atom(Mensaje, Atomo) :-
    leer_termino(Mensaje, Termino),
    (   atom(Termino), Termino \== invalido ->
        Atomo = Termino
    ;   write_color('[ERROR] Debes ingresar un nombre válido.', red), nl,
        leer_atom(Mensaje, Atomo)
    ).

leer_area(Area) :-
    leer_atom('Ingresa el área (norte/sur/este/rrhh): ', Valor),
    (   member(Valor, [norte, sur, este, rrhh]) ->
        Area = Valor
    ;   write_color('[ERROR] Área inválida. Usa norte, sur, este o rrhh.', red), nl,
        leer_area(Area)
    ).

leer_mes(Mes) :-
    leer_entero('Ingresa el mes (1-12): ', Valor),
    (   Valor >= 1, Valor =< 12 ->
        Mes = Valor
    ;   write_color('[ERROR] El mes debe estar entre 1 y 12.', red), nl,
        leer_mes(Mes)
    ).

leer_kpi(KPI) :-
    leer_atom('Ingresa el KPI: ', Valor),
    (   kpi(Valor, _, _, _) ->
        KPI = Valor
    ;   write_color('[ERROR] KPI inexistente. Consulta data/kpis.pl.', red), nl,
        leer_kpi(KPI)
    ).
