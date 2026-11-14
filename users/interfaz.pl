:- module(interfaz, [write_color/2, imprimir_estado/2]).

write_color(Mensaje, Color) :-
    ansi_format([fg(Color), bold], '~w', [Mensaje]), nl.

imprimir_estado(KPI, 'BIEN')    :- format('~w: ', [KPI]), write_color('BIEN', green).
imprimir_estado(KPI, 'REGULAR') :- format('~w: ', [KPI]), write_color('REGULAR', yellow).
imprimir_estado(KPI, 'MAL')     :- format('~w: ', [KPI]), write_color('MAL', red).
imprimir_estado(KPI, _)         :- format('~w: ', [KPI]), write_color('SIN ESTADO', cyan).