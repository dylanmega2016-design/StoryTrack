
# =============================================================================
# Filtrado de subtítulos según el progreso del usuario (SpoilerGuard)
#
# Función principal: filtrar.historia()
#
# Objetivo:
# Seleccionar los subtítulos que se encuentran dentro del límite
# de temporada, episodio y tiempo alcanzado por el usuario.
#
# Entradas:
# datos: data frame que contiene los subtítulos de la serie.
# serie.seleccionada: nombre de la serie que se desea consultar.
# temporada.seleccionada: última temporada alcanzada.
# episodio.seleccionado: último episodio alcanzado.
# tiempo.seleccionado: tiempo máximo permitido en ese episodio,
# expresado en formato minutos:segundos.
#
# Salida:
# Data frame con los registros que cumplen el límite temporal.
# Se conservan las columnas originales de los subtítulos.
#
# Nota:
# La función filtra registros, pero no verifica directamente
# el contenido de las respuestas generadas por la IA.
# =============================================================================


filtrar.historia <- function(
    datos,
    serie.seleccionada,
    temporada.seleccionada,
    episodio.seleccionado,
    tiempo.seleccionado
) {
  
  
  # Se convierten la temporada y el episodio seleccionados a
  # números enteros para realizar comparaciones cronológicas.
  temporada.seleccionada <- as.integer(temporada.seleccionada)
  episodio.seleccionado <- as.integer(episodio.seleccionado)
  
  
  # Función auxiliar: convertir.segundos()
  #
  # Objetivo:
  # Convertir marcas temporales a segundos para poder compararlas.
  #
  # Entrada:
  # tiempo: vector de cadenas con tiempos provenientes de archivos
  # SRT o de la interfaz de Shiny.
  #
  # Salida:
  # Vector numérico con los tiempos expresados en segundos.
  #
  # Se admiten dos formatos:
  # HH:MM:SS,mmm para subtítulos y MM:SS para Shiny.
  convertir.segundos <- function(tiempo) {
    
    partes <- strsplit(tiempo, "[:,]")
    
    sapply(partes, function(x) {
      
      # Si el tiempo tiene cuatro componentes, se interpreta como
      # horas, minutos, segundos y milisegundos de un subtítulo SRT.
      if (length(x) == 4) {
        
        horas <- as.numeric(x[1])
        minutos <- as.numeric(x[2])
        segundos <- as.numeric(x[3])
        milisegundos <- as.numeric(x[4])
        
        horas * 3600 +
          minutos * 60 +
          segundos +
          milisegundos / 1000
        
        # Si el tiempo no tiene cuatro componentes, se interpreta
        # como minutos y segundos provenientes de la interfaz.
      } else {
        
        minutos <- as.numeric(x[1])
        segundos <- as.numeric(x[2])
        
        minutos * 60 + segundos
      }
    })
  }
  
  
  # Se convierten a segundos los tiempos de finalización de los
  # subtítulos y el límite temporal establecido por el usuario.
  # Esto permite comparar ambos valores en una misma unidad.
  datos$fin.segundos <- convertir.segundos(datos$fin)
  
  limite.segundos <- convertir.segundos(tiempo.seleccionado)
  
  
  datos.filtrados <- datos[
    datos$serie == serie.seleccionada &
      (
        datos$temporada < temporada.seleccionada |
          
          (
            datos$temporada == temporada.seleccionada &
              datos$episodio < episodio.seleccionado
          ) |
          
          (
            datos$temporada == temporada.seleccionada &
              datos$episodio == episodio.seleccionado &
              datos$fin.segundos <= limite.segundos
          )
      ),
  ]
  
  
  # Se elimina la columna temporal utilizada para las
  # comparaciones, conservando la estructura original de los datos.
  datos.filtrados$fin.segundos <- NULL
  
  # Se reinician los nombres de fila para evitar conservar
  # los índices originales de los registros descartados.
  rownames(datos.filtrados) <- NULL
  
  # Se devuelve el data frame con los subtítulos permitidos.
  datos.filtrados
}
