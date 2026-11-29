
# =============================================================================
# Construcción del contexto para la inteligencia artificial
#
# Función: crear.contexto()
#
# Objetivo:
# Convertir los subtítulos filtrados en un único texto estructurado
# que pueda enviarse al modelo de inteligencia artificial.
#
# Entrada:
# datos.filtrados: data frame con los subtítulos permitidos
# según el progreso del usuario.
#
# Salida:
# Cadena de caracteres que reúne los subtítulos filtrados,
# indicando temporada, episodio, tiempos, personaje y diálogo.
#
# La función conserva el orden de los registros recibidos
# y no realiza resúmenes ni nuevas verificaciones de spoilers.
# =============================================================================

crear.contexto <- function(datos.filtrados) {
  
  
  # Se construye una línea de contexto por cada registro filtrado.
  # Se combinan la temporada, el episodio y las marcas temporales
  # para identificar dónde ocurre cada intervención.
  lineas.contexto <- paste0(
    "[T",
    datos.filtrados$temporada,
    "E",
    datos.filtrados$episodio,
    " | ",
    datos.filtrados$inicio,
    " - ",
    datos.filtrados$fin,
    "] ",
    
    
    # Se añade el nombre del personaje cuando está identificado.
    # Si el personaje es NA, se omite su etiqueta y se conserva
    # únicamente el texto del diálogo.
    ifelse(
      is.na(datos.filtrados$personaje),
      "",
      paste0(datos.filtrados$personaje, ": ")
    ),
    datos.filtrados$texto
  )
  
  
  # Se unen todas las intervenciones en una única cadena de texto.
  # El salto de línea "\n" permite separar visualmente cada registro
  # y conservar una estructura legible para el modelo.
  contexto <- paste(
    lineas.contexto,
    collapse = "\n"
  )
  
  
  # Se devuelve el texto completo que utilizará la aplicación
  # como contexto para las consultas a la inteligencia artificial.
  contexto
}
