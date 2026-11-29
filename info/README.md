# StoryTrack Información y metodología

**Proyecto grupal-Herramientas de Ciencia de Datos I**  
Universidad de Costa Rica-Escuela de Matemática

## Descripción

Esta carpeta reúne la documentación que permite comprender las fuentes de información, las variables utilizadas y las principales decisiones metodológicas del proyecto StoryTrack.

Su propósito es facilitar la interpretación del procesamiento de datos y explicar las condiciones bajo las cuales se desarrolló y validó la aplicación.

## Documentación del proyecto

**Avance_3_Instrucciones.pdf**

Contiene las instrucciones y la rúbrica correspondientes al tercer avance del proyecto grupal.

## Fuentes de información

### Subtítulos originales

Los subtítulos en español de la primera temporada de *The Big Bang Theory* se obtuvieron de OpenSubtitles.

Estos archivos constituyen la principal fuente de datos utilizada para reconstruir los acontecimientos de la serie.

### Identificación de personajes

Para complementar los subtítulos se utilizaron transcripciones en inglés disponibles en `bigbangtrans.wordpress.com`.

La información se combinó con los subtítulos en español mediante ChatGPT, con el objetivo de incorporar identificaciones de personajes a los diálogos.

Los archivos resultantes se almacenan en `data/SubtitulosProcesados/`.

## Variables de la base de datos

El procesamiento mediante `01_leer.subtitulos.R` genera las siguientes variables:

| Variable | Descripción |
|---|---|
| `serie` | Nombre de la serie de televisión. |
| `temporada` | Número de temporada a la que pertenece el subtítulo. |
| `episodio` | Número de episodio correspondiente. |
| `bloque` | Identificador del bloque dentro del archivo SRT. |
| `inicio` | Tiempo de inicio del subtítulo. |
| `fin` | Tiempo de finalización del subtítulo. |
| `personaje` | Personaje asociado con el diálogo. |
| `texto` | Contenido textual del diálogo o subtítulo. |
| `archivo` | Nombre del archivo SRT de origen. |

Los tiempos originales se expresan en formato `hh:mm:ss,mmm`.

La variable `personaje` puede contener valores `NA` cuando no se dispone de una identificación del personaje dentro del subtítulo.

## Metodología de procesamiento

El procesamiento de StoryTrack comprende tres etapas principales:

**1. Lectura y estructuración**

Se importan los archivos SRT y se organiza su información en una estructura tabular mediante R.

**2. Filtrado de información**

Se utiliza SpoilerGuard para restringir los subtítulos según la serie, temporada, episodio y tiempo alcanzado por el usuario.

**3. Construcción del contexto**

Los subtítulos permitidos se transforman en texto estructurado y se utilizan como contexto para generar resúmenes o responder preguntas mediante ChatGPT.

## Validación del proyecto

Se diseñó una evaluación de 20 preguntas, divididas en dos grupos:

- **10 preguntas concretas:** relacionadas con personajes, relaciones y acontecimientos.
- **10 preguntas temporales:** relacionadas con la identificación de episodios y momentos específicos.

Cada pregunta se consulta individualmente y las respuestas se almacenan en archivos CSV dentro de `data/`.

Este procedimiento permite conservar los resultados obtenidos y utilizarlos posteriormente en el informe Quarto sin necesidad de repetir las consultas.

## Decisiones metodológicas

- Se seleccionó la primera temporada de *The Big Bang Theory* como caso de estudio.
- Se utilizaron subtítulos como fuente principal para construir el contexto.
- Se aplicó un filtrado previo a las consultas para limitar la información disponible.
- Se conservaron los archivos originales y procesados en carpetas separadas.
- Por acuerdo con el profesor, se utilizaron capturas de pantalla de la aplicación en lugar de gráficos estadísticos para mostrar su funcionamiento.

## Limitaciones

Las respuestas dependen de la calidad de los subtítulos, la identificación de los personajes y la información disponible dentro del contexto.

Aunque SpoilerGuard restringe los datos proporcionados a ChatGPT, esto no garantiza que todas las respuestas sean correctas o que el modelo esté completamente libre de errores.