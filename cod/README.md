# StoryTrack Código 

**Proyecto grupal-Herramientas de Ciencia de Datos I**  
Universidad de Costa Rica-Escuela de Matemática

## Descripción

Esta carpeta contiene los scripts de R utilizados para procesar los subtítulos, controlar la información disponible mediante SpoilerGuard, comunicarse con ChatGPT y ejecutar la aplicación interactiva desarrollada con Shiny.

También contiene los archivos Quarto empleados para documentar los avances y presentar los resultados del proyecto.

## Organización de los scripts

| Script | Descripción |
|---|---|
| `01_leer.subtitulos.R` | Importa archivos SRT y organiza su contenido en un data frame. |
| `02_filtrar.historia.R` | Restringe los subtítulos según la serie, temporada, episodio y tiempo seleccionado. |
| `03_crear.contexto.R` | Convierte los subtítulos filtrados en un texto estructurado para las consultas. |
| `04_chatgpt.local.R` | Gestiona la autenticación, las credenciales locales y las solicitudes a ChatGPT. |
| `05_validar.storytrack.R` | Contiene funciones para cargar los datos, formular preguntas y presentar tablas de validación. |
| `app.R` | Contiene la interfaz de usuario y la lógica de la aplicación Shiny. |

## Funcionamiento general

Los subtítulos se leen y estructuran mediante el primer script. Posteriormente, SpoilerGuard filtra la información disponible según el progreso del usuario.

El contexto resultante se prepara para su utilización en las consultas a ChatGPT, que permiten generar resúmenes y responder preguntas relacionadas con la historia.

La aplicación Shiny integra estas funcionalidades en una interfaz interactiva.

## Validación

El script `05_validar.storytrack.R` permite preparar consultas de validación y organizar los resultados para su presentación mediante tablas.

Los resultados previamente obtenidos se encuentran almacenados en la carpeta `data/`.

## Indicaciones

Los archivos de código fuente y los documentos Quarto deben mantenerse en esta carpeta.

Los subtítulos se almacenan en `data/`, mientras que las capturas y los informes finales se conservan en `res/`.

Las credenciales de autenticación no deben incluirse en el repositorio de GitHub.