# StoryTrack  Datos

**Proyecto grupal-Herramientas de Ciencia de Datos I**  
Universidad de Costa Rica-Escuela de Matemática

## Descripción

Esta carpeta contiene los datos utilizados por StoryTrack para procesar los subtítulos, realizar consultas mediante inteligencia artificial y evaluar las respuestas generadas por la aplicación.

Los archivos originales se conservan sin modificaciones manuales. El procesamiento y la limpieza se realizan mediante los scripts de R ubicados en la carpeta `cod/`.

## Organización de los datos

### SubtitulosOriginales/

Contiene los 17 archivos de subtítulos en formato SRT correspondientes a la primera temporada de *The Big Bang Theory*.

Estos archivos constituyen la fuente inicial de información del proyecto y se conservan para garantizar la trazabilidad del procesamiento.

### SubtitulosProcesados/

Contiene los 17 archivos SRT utilizados por la aplicación después de la etapa de preparación de datos.

Estos archivos incluyen información de los personajes asociada con los diálogos, lo que facilita la construcción del contexto que posteriormente se proporciona a ChatGPT.

El script `01_leer.subtitulos.R` permite leer estos archivos y estructurarlos en un data frame.

### portadas/

Contiene las imágenes que utiliza la interfaz Shiny para representar visualmente las series del catálogo.

Estas imágenes son recursos gráficos de la aplicación y no forman parte de los datos utilizados para generar respuestas.

### Archivos de validación

**`validacion_concretas.csv`**

Contiene 10 preguntas concretas y sus respectivas respuestas, utilizadas para evaluar la capacidad de StoryTrack de recuperar información sobre personajes y acontecimientos.

**`validacion_temporales.csv`**

Contiene 10 preguntas relacionadas con la ubicación temporal de escenas, junto con las respuestas obtenidas, para evaluar la identificación de episodios y minutos.

Ambos archivos tienen las columnas `Pregunta` y `Respuesta` y permiten incorporar los resultados al informe Quarto sin repetir las consultas a ChatGPT.

## Procesamiento de los datos

El flujo de procesamiento se realiza mediante tres scripts principales:

1. `01_leer.subtitulos.R`: lee los subtítulos y los organiza en una estructura tabular.
2. `02_filtrar.historia.R`: selecciona los registros permitidos según la serie, temporada, episodio y tiempo.
3. `03_crear.contexto.R`: transforma los registros filtrados en texto para las consultas de inteligencia artificial.

Este procedimiento permite aplicar SpoilerGuard antes de enviar la información a ChatGPT.

## Consideraciones

- Conservar los subtítulos originales sin modificaciones manuales.
- Realizar las transformaciones de datos mediante código reproducible.
- Mantener los resultados de validación separados de los subtítulos utilizados por la aplicación.
- Consultar la carpeta `info/` para conocer las fuentes de información y las decisiones metodológicas.
- No incorporar al repositorio archivos privados o información que no se tenga autorización para distribuir.