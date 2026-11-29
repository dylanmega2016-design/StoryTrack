# =============================================================================
# Lectura y estructuración de subtítulos
#
# Función: leer.subtitulos()
#
# Objetivo:
# Leer un archivo de subtítulos en formato SRT y transformar sus
# diálogos en un data frame para facilitar su procesamiento.
#
# Entrada:
# ruta.archivo: ubicación del archivo SRT que se desea leer.
#
# Salida:
# Data frame con las variables serie, temporada, episodio,
# bloque, inicio, fin, personaje, texto y archivo.
#
# La función intenta identificar al personaje cuando existe
# una etiqueta en el diálogo. Un mismo bloque puede generar
# varios registros si contiene distintas intervenciones.
# =============================================================================

leer.subtitulos <- function(ruta.archivo) {

  # Se leen las líneas del archivo SRT y se identifican las líneas
  # vacías que separan los bloques de subtítulos.
  # Los bordes permiten determinar dónde inicia y termina cada bloque.
  lineas <- readLines (ruta.archivo, encoding = "UTF-8")
  separadores <- which(lineas== "")
  bordes <- c(0, separadores, length(lineas)+1)

  # Se inicializa un data frame vacío donde se almacenarán
  # los registros de diálogo extraídos de cada bloque.
  subtitulos <- data.frame()

  # Se obtiene el nombre del archivo y se utilizan expresiones
  # regulares para identificar la temporada (S01) y el episodio (E01).
  # Posteriormente se convierten estos valores a números enteros.
  nombre.archivo <- basename(ruta.archivo)
  temporada <- regmatches(nombre.archivo, regexpr("S[0-9]{2}", nombre.archivo))
  episodio <- regmatches(nombre.archivo, regexpr("E[0-9]{2}", nombre.archivo))
  temporada <- as.integer(substr(temporada, 2, 3))
  episodio <- as.integer(substr(episodio, 2, 3))
  serie <- sub(" S[0-9]{2}E[0-9]{2}.*", "", nombre.archivo)

  # Se recorre cada bloque del archivo y se extraen su número,
  # los tiempos de inicio y fin y las líneas correspondientes
  # a los diálogos.
  for (i in 1: (length(bordes)-1)){
    bloque.actual <- lineas[(bordes[i]+1):(bordes[i+1]-1)] #Todos los bloques mantienen el mismo formato
    numero.bloque <- as.integer(bloque.actual[1])
    tiempo <- bloque.actual[2]
    tiempos <- strsplit(tiempo, " --> ")[[1]]
    inicio.sub <- tiempos[1]
    fin.sub <- tiempos[2]
    lineas.dialogo <- bloque.actual[3:length(bloque.actual)]
    personaje.actual <- NA_character_
    texto.actual <- ""

    # Se recorre cada línea de diálogo para determinar si comienza
    # con una etiqueta de personaje seguida de dos puntos.
    # Esto permite distinguir intervenciones dentro de un mismo bloque.
    for (linea in lineas.dialogo) {
      nuevo.personaje <- grepl(
        "^[[:space:]]*-?[[:space:]]*[^:]+:[[:space:]]*",
        linea
      )

      if (nuevo.personaje) {

        # Si comienza una nueva intervención y existe texto acumulado,
        # se guarda el diálogo anterior como un registro independiente.
        if (nzchar(trimws(texto.actual))) {

          fila.sub <- data.frame(
            serie = serie,
            temporada = temporada,
            episodio = episodio,
            bloque = numero.bloque,
            inicio = inicio.sub,
            fin = fin.sub,
            personaje = personaje.actual,
            texto = trimws(texto.actual),
            archivo = nombre.archivo
          )

          subtitulos <- rbind(subtitulos, fila.sub)
        }

        # Se extrae el nombre del nuevo personaje y se elimina
        # su etiqueta para conservar únicamente el texto del diálogo.
        personaje.actual <- sub(
          "^[[:space:]]*-?[[:space:]]*([^:]+):.*$",
          "\\1",
          linea
        )

        personaje.actual <- trimws(personaje.actual)

        texto.actual <- sub(
          "^[[:space:]]*-?[[:space:]]*[^:]+:[[:space:]]*",
          "",
          linea
        )

      } else {

        # Si la línea no contiene una nueva etiqueta de personaje,
        # su contenido se agrega al diálogo que se está acumulando.
        texto.actual <- paste(
          texto.actual,
          linea
        )
      }
    }

    # Al finalizar el bloque, se guarda la última intervención
    # si contiene texto, ya que no habrá otra etiqueta que active
    # su almacenamiento.
    if (nzchar(trimws(texto.actual))) {

      fila.sub <- data.frame(
        serie = serie,
        temporada = temporada,
        episodio = episodio,
        bloque = numero.bloque,
        inicio = inicio.sub,
        fin = fin.sub,
        personaje = personaje.actual,
        texto = trimws(texto.actual),
        archivo = nombre.archivo
      )

      subtitulos <- rbind(subtitulos, fila.sub)
    }
  }
  # Se devuelve el data frame con todos los registros recuperados.
  subtitulos
}
