# Sistema Experto CMI (Cuadro de Mando Integral)

Sistema experto desarrollado en **SWI-Prolog** para la asignatura de
Programación Declarativa. Evalúa indicadores (KPIs), objetivos anuales y
tableros por área y mes, explica las evaluaciones, simula escenarios What-If,
valida la calidad de los datos y genera reportes CSV.

## Características

- Base de conocimiento con 4 perspectivas, 12 objetivos anuales y 20 KPIs.
- Datos operativos de 4 áreas (norte, sur, este, rrhh) en varios meses.
- Modelo de metas que distingue KPIs **acumulables** y de **nivel**.
- Planes de meta **lineal** y **planificada**.
- Cuatro tipos de comparación: más es mejor, menos es mejor, franja central y
  dos extremos.
- Evaluación jerárquica: KPI -> objetivo anual -> tablero.
- Explicación detallada de cada evaluación (metaprogramación).
- Simulador What-If con historial, sin alterar los datos originales.
- CRUD de registros desde el menú (agregar, reemplazar, eliminar, listar).
- Validación integral de configuración y de integridad referencial.
- Persistencia versionada del estado (`estado_cmi.pl`).
- 220 pruebas automatizadas.

## Requisitos

- SWI-Prolog 10.x (probado con 10.0.2).
- Ejecutar siempre desde la raíz del proyecto.

## Ejecución

En Windows, activa UTF-8 antes de iniciar para que las tildes se vean
correctamente:

```powershell
chcp 65001
swipl main.pl
# luego:
?- inicio.
```

En Linux/macOS basta con `swipl main.pl` si la terminal usa UTF-8.

## Pruebas

```powershell
swipl -q -g "consult('run_tests.pl'), main"
```

El runner termina con código `0` si todas las pruebas pasan y `1` si hay
fallos, por lo que sirve para integración continua.

## Estructura

```
data/                 Base de conocimiento (hechos)
  perspectivas.pl     perspectiva/1
  objetivos.pl        objetivo_estrategico/3, objetivo_anual/4,
                      kpi_objetivo/2, responsable_objetivo/2
  kpis.pl             kpi/4, naturaleza_kpi/2, tipo_comparacion/2,
                      referencias/3, referencias_4/5, meta_anual/2,
                      meta_periodica/3, unidad_kpi/2
  registros.pl        registro/4 (dinámico)
core/                 Motor de inferencia y reglas de negocio
  motor.pl            evaluación de KPIs y objetivos
  reportes.pl         tableros, navegación de perspectivas, CSV
  validador.pl        validación de configuración e integridad
  explicador.pl       explicación de evaluaciones
  simulador.pl        simulador What-If e historial
  persistencia.pl     guardar/cargar estado dinámico
  gestion.pl          CRUD de registros
users/                Interfaces de usuario
  interfaz.pl         salida con colores
  menu.pl             menú de consola
tests/tester.pl       batería automatizada de pruebas
main.pl               carga de módulos y punto de entrada inicio/0
run_tests.pl          runner de pruebas con código de salida
docs/MANUAL_USUARIO.md  manual de uso detallado
```

## Modelo de evaluación (resumen)

- **Acumulable**: el valor del periodo se compara con una meta mensual
  (`MetaAnual / 12` en plan lineal) y las referencias son bandas anuales que se
  ajustan por un factor.
- **Nivel**: porcentajes, tasas o promedios que se comparan directamente con la
  meta anual; el factor de ajuste es `1` en plan lineal.
- **Planificada**: la meta del periodo se toma de `meta_periodica/3` y el
  factor es `MetaPeriodo / MetaAnual`.
- Un objetivo anual es `FALLIDO` si algún KPI está `MAL`, `EN_RIESGO` si hay
  `REGULAR` sin `MAL`, `CUMPLIDO` si todos los KPIs con datos están `BIEN`, y
  `SIN_DATOS` si ningún KPI tiene datos.

Consulte `docs/MANUAL_USUARIO.md` para el detalle completo, ejemplos y
recomendaciones de uso.
