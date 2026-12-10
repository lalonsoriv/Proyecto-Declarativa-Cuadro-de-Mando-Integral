:- encoding(utf8).
:- ensure_loaded('main.pl').
:- ensure_loaded('tests/tester.pl').

main :-
    writeln('Iniciando batería de pruebas automatizadas...'),
    correr_pruebas,
    pruebas_fallidas(Fallos),
    (   Fallos =:= 0 -> halt(0)
    ;   halt(1) ).
