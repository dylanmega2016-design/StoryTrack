# Se crea la función para validar calidad del programa
library(tidyverse)
library(tinytable)
source("chatgpt_local.R")
source("01_leer.subtitulos.R")
source("02_filtrar.historia.R")
source("03_crear.contexto.R")
# Función para crear tablas de validación
# Recibe un vector de preguntas y otro de respuestas
# Devuelve la tabla con formato personalizado 

crear.tabla <- function(preguntas, respuestas,
                        ancho = c(0.40, 0.60)){
  
  tabla <- data.frame(
    Pregunta = preguntas,
    Respuesta = gsub("**", "", respuestas, fixed = TRUE),
    row.names = NULL
  )
  
  AZUL <- "#1F4E79"
  CLARO <- "#EAF1F8"
  
  tabla |>
    tt(
      notes = "Fuente: elaboración propia mediante StoryTrack.",
      escape = TRUE,
      theme = "striped",
      width = ancho
    ) |>
    style_tt(
      i = 0,
      bold = TRUE,
      color = "white",
      background = AZUL
    ) |>
    style_tt(
      j = 1,
      bold = TRUE
    ) |>
    style_tt(
      j = 1:2,
      align = "l"
    ) |>
    style_tt(
      i = 1,
      background = CLARO
    )
}

# Lee los archivos SRT procesados y los integra en un único data frame
  
cargar.subtitulos <- function(){
  archivos <- list.files(
    path = "../data/SubtitulosProcesados",
    pattern = "\\.srt$",
    full.names = TRUE
  )
  
  datos <- lapply(archivos, leer.subtitulos)
  
  do.call(rbind, datos)
}

# Cargar los subtítulos.
subtitulos <- cargar.subtitulos()

# Limita la información disponible según el progreso del usuario dentro de la seie.
# Para esta validación se considera la temporada 1 completa.

subtitulos.filtrados <- filtrar.historia(
  datos = subtitulos,
  serie.seleccionada = "The Big Bang Theory", 
  temporada.seleccionada = 1,
  episodio.seleccionado = 17,
  tiempo.seleccionado = "30:00"
)
# Transforma los subtítulos filtrados en un texto estructurado que puede ser interpretado por la IA
contexto <- crear.contexto(subtitulos.filtrados)

# Instrucciones específicas para esta validación.
instrucciones <- paste(
  "Eres StoryTrack, un asistente de series sin spoilers.",
  "Responde exclusivamente con la información de los subtítulos proporcionados.",
  "Responde en español de manera muy breve, directa y precisa.",
  "Utiliza como máximo dos oraciones.",
  "Si se solicita un episodio y minuto, indica la temporada, el episodio y el tiempo en formato MM:SS.",
  "Si no encuentras la información, indícalo.",
  "No inventes información ni reveles spoilers."
)

# Recupera el perfil de conexión local utilizado por StoryTrack para comunicarse con la IA, ChatGptt.

perfil <- storytrack_read_json(storytrack_profile_path())

# Recibe un vector de preguntas y consultarle individualmente a StoryTrack.
# Devuelve un vector con las respuestas generadas.

generar.respuestas <- function(preguntas) {
  
  map_chr(preguntas, function(pregunta) {
    
    storytrack_chatgpt_response(
      profile = perfil,
      instructions = instrucciones,
      input = paste0(
        "Serie: The Big Bang Theory",
        "\nLímite visto: Temporada 1, episodio 17 completo",
        "\nPregunta: ", pregunta,
        "\n\nSubtítulos permitidos:\n", contexto
      )
    )
    
  })
}

