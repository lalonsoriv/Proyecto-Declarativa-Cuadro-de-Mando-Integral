:- encoding(utf8).
:- module(reportes, [tablero_area/3, kpis_por_perspectiva/3, objetivos_fallidos/2, exportar_csv/0]).
:- use_module('../data/kpis').
:- use_module('../data/objetivos').
:- use_module('../data/registros').
:- use_module('motor').

% Reporte 1: Tablero de un área específica en un mes
tablero_area(Mes, Area, Tablero) :-
    findall(estado(KPI, Estado),
            (kpi(KPI, _, _, _), evaluar_kpi(KPI, Area, Mes, Estado)), 
            TableroSinOrdenar),
    sort(TableroSinOrdenar, Tablero).

% Reporte 2: Navegación del árbol. KPIs asociados a una perspectiva
kpis_por_perspectiva(Perspectiva, Mes, ListaKPIs) :-
    findall(KPI, 
            (objetivo_estrategico(IdOE, _, Perspectiva),
             objetivo_anual(IdOA, IdOE, _, _),
             kpi_objetivo(KPI, IdOA),
             registro(KPI, _, Mes, _)),
            ListaSinOrdenar),
    sort(ListaSinOrdenar, ListaKPIs).

% Reporte 3: Objetivos Anuales Fallidos en un mes
objetivos_fallidos(Mes, ListaObjetivos) :-
    findall(IdObj, 
            (objetivo_anual(IdObj, _, _, _), 
             evaluar_objetivo_anual(IdObj, Mes, 'FALLIDO')), 
            ListaObjetivos).

% Reporte 4: Exportar los resultados a un CSV para Excel
exportar_csv :-
    setup_call_cleanup(
        open('reporte_kpis.csv', write, Flujo),
        exportar_csv_flujo(Flujo),
        close(Flujo)),
    writeln('[OK] Archivo reporte_kpis.csv generado.').

exportar_csv_flujo(Flujo) :-
    format(Flujo, 'KPI,Area,Mes,Estado~n', []),
    forall((kpi(KPI,_,_,_), registro(KPI, Area, Mes, _), evaluar_kpi(KPI, Area, Mes, Estado)),
           format(Flujo, '~w,~w,~w,~w~n', [KPI, Area, Mes, Estado])).