# Sistema Experto CMI (Cuadro de Mando Integral)

Sistema experto desarrollado en **SWI-Prolog** para la asignatura de
Programacion Declarativa. Evalua indicadores (KPIs), objetivos anuales y
tableros por area y mes, explica las evaluaciones, simula escenarios What-If,
valida la calidad de los datos y genera reportes CSV.

## Caracteristicas

- Base de conocimiento con 4 perspectivas, 12 objetivos anuales y 20 KPIs.
- Datos operativos de 4 areas (norte, sur, este, rrhh) en varios meses.
- Modelo de metas que distingue KPIs **acumulables** y de **nivel**.
- Planes de meta **lineal** y **planificada**.
- Cuatro tipos de comparacion: mas es mejor, menos es mejor, franja central y
  dos extremos.
- Evaluacion jerarquica: KPI -> objetivo anual -> tablero.
- Explicacion detallada de cada evaluacion (metaprogramacion).
- Simulador What-If con historial, sin alterar los datos originales.
- CRUD de registros desde el menu (agregar, reemplazar, eliminar, listar).
- Validacion integral de configuracion y de integridad referencial.
- Persistencia versionada del estado (`estado_cmi.pl`).
- 220 pruebas automatizadas.

## Requisitos

- SWI-Prolog 10.x (probado con 10.0.2).
- Ejecutar siempre desde la raiz del proyecto.

## Ejecucion

```powershell
# Cargar el sistema sin iniciar el menu
swipl -q -g "consult('main.pl')" -t halt

# Iniciar la aplicacion interactiva
swipl main.pl
# luego:
?- inicio.
```

## Pruebas

```powershell
swipl -q -g "consult('run_tests.pl'), main"
```

El runner termina con codigo `0` si todas las pruebas pasan y `1` si hay
fallos, por lo que sirve para integracion continua.

## Estructura

```
data/                 Base de conocimiento (hechos)
  perspectivas.pl     perspectiva/1
  objetivos.pl        objetivo_estrategico/3, objetivo_anual/4,
                      kpi_objetivo/2, responsable_objetivo/2
  kpis.pl             kpi/4, naturaleza_kpi/2, tipo_comparacion/2,
                      referencias/3, referencias_4/5, meta_anual/2,
                      meta_periodica/3, unidad_kpi/2
  registros.pl        registro/4 (dinamico)
core/                 Motor de inferencia y reglas de negocio
  motor.pl            evaluacion de KPIs y objetivos
  reportes.pl         tableros, navegacion de perspectivas, CSV
  validador.pl        validacion de configuracion e integridad
  explicador.pl       explicacion de evaluaciones
  simulador.pl        simulador What-If e historial
  persistencia.pl     guardar/cargar estado dinamico
  gestion.pl          CRUD de registros
users/                Interfaces de usuario
  interfaz.pl         salida con colores
  menu.pl             menu de consola
tests/tester.pl       bateria automatizada de pruebas
main.pl               carga de modulos y punto de entrada inicio/0
run_tests.pl          runner de pruebas con codigo de salida
docs/MANUAL_USUARIO.md  manual de uso detallado
```

## Modelo de evaluacion (resumen)

- **Acumulable**: el valor del periodo se compara con una meta mensual
  (`MetaAnual / 12` en plan lineal) y las referencias son bandas anuales que se
  ajustan por un factor.
- **Nivel**: porcentajes, tasas o promedios que se comparan directamente con la
  meta anual; el factor de ajuste es `1` en plan lineal.
- **Planificada**: la meta del periodo se toma de `meta_periodica/3` y el
  factor es `MetaPeriodo / MetaAnual`.
- Un objetivo anual es `FALLIDO` si algun KPI esta `MAL`, `EN_RIESGO` si hay
  `REGULAR` sin `MAL`, `CUMPLIDO` si todos los KPIs con datos estan `BIEN`, y
  `SIN_DATOS` si ningun KPI tiene datos.

Consulte `docs/MANUAL_USUARIO.md` para el detalle completo, ejemplos y
recomendaciones de uso.
