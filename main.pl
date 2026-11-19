:- ensure_loaded('data/perspectivas.pl').
:- ensure_loaded('data/objetivos.pl').
:- ensure_loaded('data/kpis.pl').
:- ensure_loaded('data/registros.pl').

:- ensure_loaded('core/motor.pl').
:- ensure_loaded('core/reportes.pl').
:- ensure_loaded('core/validador.pl').
:- ensure_loaded('core/explicador.pl').
:- ensure_loaded('core/simulador.pl').
:- ensure_loaded('core/persistencia.pl').
:- ensure_loaded('core/gestion.pl').


:- ensure_loaded('users/interfaz.pl').
:- ensure_loaded('users/menu.pl').

inicio :-
    writeln('Cargando Sistema Experto CMI...'),
    cargar_estado,
    menu.