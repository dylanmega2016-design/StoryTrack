# StoryTrack

Proyecto grupal — Herramientas de Ciencia de Datos I

Universidad de Costa Rica — Escuela de Matemática

## Descripción general

StoryTrack es una aplicación interactiva desarrollada en R y Shiny que permite registrar el progreso de los usuarios en series de televisión, generar resúmenes y responder preguntas sobre personajes y acontecimientos mediante inteligencia artificial.

El proyecto utiliza como caso de estudio los subtítulos de los 17 episodios de la primera temporada de The Big Bang Theory.

## Objetivo general

Desarrollar y evaluar una aplicación interactiva mediante R y Shiny que permita registrar el progreso del usuario, generar resúmenes y responder preguntas sobre la primera temporada de The Big Bang Theory, utilizando subtítulos procesados y un sistema de filtrado destinado a evitar spoilers.

## Funcionalidades

- Registro del progreso por temporada, episodio y minuto.
- Generación de resúmenes personalizados.
- Consultas sobre personajes, relaciones y acontecimientos.
- Localización temporal de escenas.
- Filtrado de información mediante SpoilerGuard.

## Estructura del proyecto

StoryTrack se organiza en las siguientes carpetas:

- `cod/`: scripts de R, aplicación Shiny y documentos Quarto.
- `data/`: subtítulos originales, subtítulos procesados y resultados de validación.
- `info/`: fuentes, documentación e información metodológica.
- `config/`: carpeta reservada para configuraciones.
- `res/`: capturas de pantalla e informes generados.

### Scripts principales

| Archivo | Función |
|---|---|
| `01_leer.subtitulos.R` | Lee los subtítulos SRT y los transforma en datos estructurados. |
| `02_filtrar.historia.R` | Filtra los subtítulos según el progreso del usuario. |
| `03_crear.contexto.R` | Construye el texto que se proporciona a la inteligencia artificial. |
| `04_chatgpt.local.R` | Gestiona la autenticación y la comunicación con ChatGPT. |
| `05_validar.storytrack.R` | Prepara y presenta las pruebas de validación del proyecto. |
| `app.R` | Ejecuta la interfaz interactiva desarrollada con Shiny. |

Los scripts 01, 02, 03 y 04 son utilizados por la aplicación.
El script 05 se utiliza para la validación del proyecto
y puede ejecutarse de forma independiente.

## Requisitos

- R.
- RStudio.
- Quarto.
- Una distribución de LaTeX para generar el informe PDF.
- Conexión a Internet.
- Una cuenta de ChatGPT con acceso autorizado compatible con la aplicación.

## Instalación de paquetes

Ejecutar en la consola de RStudio:

```r
install.packages(c(
  "shiny",
  "tidyverse",
  "purrr",
  "tinytable",
  "httr2",
  "openssl",
  "curl",
  "jsonlite",
  "httpuv",
  "knitr",
  "rmarkdown"
))
```

## Ejecución de la aplicación

1. Abrir el archivo `StoryTrack.Rproj` en RStudio.
2. Instalar los paquetes necesarios.
3. Abrir el archivo `cod/app.R`.
4. Presionar Run App.

También se puede ejecutar desde la consola de R, ubicada en la raíz del proyecto:

```r
shiny::runApp("cod")
```

## Conexión con ChatGPT

1. Presionar Conectar con ChatGPT dentro de la aplicación.
2. Iniciar sesión y conceder la autorización desde el navegador.
3. Regresar a StoryTrack.
4. Seleccionar el progreso alcanzado en la serie.
5. Generar un recap o realizar una pregunta.

Las credenciales de autorización se almacenan localmente y no deben incorporarse al repositorio.

## Generación del informe

Abrir el archivo `cod/Grupo_4_HerramientasDatosI_2026.qmd` y presionar Render en RStudio. Quarto genera el PDF en `cod/`; la versión final del informe se guarda en `res/`.

El informe utiliza los resultados de validación previamente almacenados en los archivos CSV de la carpeta `data/`, por lo que no es necesario generar nuevamente las consultas.

## Limitaciones

El prototipo funcional se limita a la primera temporada de The Big Bang Theory. Las respuestas dependen de la calidad de los subtítulos y del servicio de inteligencia artificial utilizado.

SpoilerGuard restringe la información disponible según el progreso del usuario, pero no garantiza completamente la ausencia de errores o spoilers.