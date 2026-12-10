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

configurar_consola :-
    (   current_prolog_flag(windows, true) ->
        catch(process_create(path('cmd'), ['/c', 'chcp', '65001'],
                             [process(P), stdout(null), stderr(null)]), _, true),
        catch(process_wait(P, _), _, true)
    ;   true ),
    catch(set_stream(user_output, encoding(utf8)), _, true),
    catch(set_stream(user_error, encoding(utf8)), _, true).

:- initialization(configurar_consola, now).