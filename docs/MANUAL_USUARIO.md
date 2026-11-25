# Manual de Usuario - Sistema Experto CMI

## 1. Que hace el sistema

El Sistema Experto CMI evalua el desempeno de una organizacion a partir de
indicadores (KPIs) agrupados en objetivos anuales y perspectivas del Cuadro de
Mando Integral. Para cada KPI calcula un estado:

- `BIEN`: el indicador cumple la meta del periodo.
- `REGULAR`: el indicador esta en una zona intermedia.
- `MAL`: el indicador no cumple la meta.

Luego agrega los estados de los KPIs de cada objetivo anual y produce un estado
del objetivo: `CUMPLIDO`, `EN_RIESGO`, `FALLIDO` o `SIN_DATOS`.

## 2. Requisitos e inicio

1. Instalar SWI-Prolog 10.x.
2. Abrir una terminal en la raiz del proyecto.
3. Ejecutar:

```powershell
swipl main.pl
```

4. En el interprete Prolog escribir:

```prolog
?- inicio.
```

El sistema carga el estado guardado (si existe) y muestra el menu principal.

## 3. Menu principal

```
1.  Ver Tablero de un Area
2.  Explicar Evaluacion de un KPI
3.  Simulador What-If
4.  Ver Historial de Simulaciones
5.  Diagnosticar calidad de datos
6.  Exportar Reporte a CSV
7.  Guardar Estado Actual
8.  Agregar Registro
9. Reemplazar Registros
10. Eliminar Registros
11. Listar Registros
0.  Salir
```

### 3.1 Ver tablero

Solicita un mes (1-12) y un area (`norte`, `sur`, `este` o `rrhh`). Muestra el
estado de cada KPI con datos para esa area y mes.

### 3.2 Explicar evaluacion

Solicita KPI, area y mes. Muestra:

- estado del KPI,
- naturaleza (`acumulable` o `nivel`),
- valor real calculado,
- meta del periodo y meta anual,
- factor de ajuste,
- referencias ajustadas.

Para KPIs acumulables tambien muestra la meta acumulada.

### 3.3 Simulador What-If

Solicita KPI, area, mes y un valor hipotetico. Evalua el valor sin modificar los
registros reales. Cada simulacion se guarda en un historial en memoria.

### 3.4 Diagnostico

Recorre todos los KPIs y verifica:

- tipo de comparacion y naturaleza,
- referencias ordenadas,
- meta anual y unidad de medida,
- metas periodicas cuando el plan es `planificada`,
- integridad entre objetivos, KPIs y registros,
- duplicados y hechos huerfanos.

### 3.5 Exportar CSV

Genera `reporte_kpis.csv` con columnas `KPI,Area,Mes,Estado`, utilizable en
Excel o Google Sheets.

### 3.6 Guardar estado

Guarda en `estado_cmi.pl` toda la configuracion de KPIs, los registros y el
historial de simulaciones. El archivo incluye una version; si se intenta cargar
un estado incompatible, el sistema lo rechaza e informa del problema.

## 4. CRUD de registros

### Agregar

Pide KPI, area, mes y valor. Valida que el KPI exista, que el area sea valida,
que el mes este entre 1 y 12 y que el valor sea numerico.

### Reemplazar

Borra todos los registros existentes para ese KPI, area y mes, e inserta el
nuevo valor. Informa cuantos registros se reemplazaron.

### Eliminar

Borra todos los registros de ese KPI, area y mes. Si no habia registros informa
`[INFO]`.

### Listar

- Opcion 11: lista todos los registros.
- Desde Prolog: `listar_registros(KPI, Area, Mes).`

## 5. Modelo de evaluacion

### 5.1 Naturaleza del KPI

- `acumulable`: los valores se acumulan en el tiempo (ventas, costos, horas de
  capacitacion, etc.).
- `nivel`: el valor es un porcentaje, tasa o promedio que se compara
  directamente (margen, satisfaccion, rotacion, etc.).

### 5.2 Planes de meta

- `lineal`:
  - KPI acumulable: `MetaPeriodo = MetaAnual / 12`, `Factor = 1/12`.
  - KPI de nivel: `MetaPeriodo = MetaAnual`, `Factor = 1`.
- `planificada`: `MetaPeriodo = meta_periodica(KPI, Mes)` y
  `Factor = MetaPeriodo / MetaAnual`.

La meta acumulada de un KPI acumulable es la suma de las metas de los meses
transcurridos. Para un KPI de nivel, la meta acumulada coincide con la meta del
periodo consultado.

### 5.3 Tipos de comparacion

Sea `F` el factor de ajuste y `V` el valor real:

- `tipo1` (mas es mejor):
  - `V >= mayor*F` -> `BIEN`
  - `V =< menor*F` -> `MAL`
  - resto -> `REGULAR`
- `tipo2` (menos es mejor):
  - `V =< menor*F` -> `BIEN`
  - `V >= mayor*F` -> `MAL`
  - resto -> `REGULAR`
- `tipo3` (franja central), con `R1 > R2 > R3 > R4`:
  - `R3*F =< V =< R2*F` -> `BIEN`
  - `R2*F < V =< R1*F` o `R4*F =< V < R3*F` -> `REGULAR`
  - resto -> `MAL`
- `tipo4` (dos extremos):
  - `V >= R1*F` o `V =< R4*F` -> `BIEN`
  - `R2*F < V =< R1*F` o `R4*F =< V < R3*F` -> `REGULAR`
  - resto -> `MAL`

### 5.4 Agregacion de objetivos

Para cada KPI del objetivo se reunen los estados de todas las areas con datos en
el mes consultado:

- si algun estado es `MAL` -> objetivo `FALLIDO`,
- si no hay `MAL` pero hay `REGULAR` -> `EN_RIESGO`,
- si todos los estados con datos son `BIEN` -> `CUMPLIDO`,
- si ningun KPI tiene datos -> `SIN_DATOS`.

## 6. Consultas utiles desde Prolog

```prolog
% Estado de un KPI
evaluar_kpi(ventas_totales, norte, 1, Estado).

% Estado de un objetivo anual
evaluar_objetivo_anual(oa1, 1, Estado).

% Tablero completo de un area y mes
tablero_area(1, norte, Tablero).

% KPIs de una perspectiva en un mes
kpis_por_perspectiva(financiera, 1, KPIs).

% Objetivos fallidos en un mes
objetivos_fallidos(1, Objetivos).

% Explicacion detallada
explicar_evaluacion(ventas_totales, norte, 1).
explicar_objetivo(oa1, 1).

% Simulacion What-If
simular(ventas_totales, norte, 1, 1500).

% CRUD
agregar_registro(ventas_totales, norte, 7, 1200).
reemplazar_registro(ventas_totales, norte, 7, 1300).
eliminar_registros(ventas_totales, norte, 7).
listar_registros(ventas_totales, norte, 7).

% Validacion
validar_kpi(ventas_totales).
validar_integridad.
diagnosticar_cmi.

% Persistencia
guardar_estado.
cargar_estado.
```

## 7. Pruebas automatizadas

```powershell
swipl -q -g "consult('run_tests.pl'), main"
```

La bateria cubre integridad de datos, carga de modulos, motor de evaluacion,
objetivos, reportes, validador, explicador, simulador, CRUD, persistencia e interfaz. El comando devuelve codigo `0` si todo pasa.

## 8. Archivos generados

- `reporte_kpis.csv`: exportacion de resultados.
- `estado_cmi.pl`: estado persistido.

Estos archivos se generan en tiempo de ejecucion y estan ignorados por Git.

## 9. Solucion de problemas

- **`Unknown procedure`**: verifique que ejecuta desde la raiz del proyecto.
- **Estado incompatible**: borre `estado_cmi.pl` o guarde un estado nuevo.
- **Un KPI no aparece en el tablero**: no tiene registros para esa area y mes.
- **Un objetivo aparece `SIN_DATOS`**: ninguno de sus KPIs tiene registros en el
  mes consultado.
