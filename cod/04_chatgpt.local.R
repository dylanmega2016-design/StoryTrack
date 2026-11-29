# =============================================================================
# Conexión local de StoryTrack con ChatGPT
#
# Objetivo:
# Gestionar la autenticación de usuarios mediante ChatGPT y realizar
# consultas al modelo de inteligencia artificial desde StoryTrack.
#
# Funcionalidades:
# - Verificar las dependencias necesarias para la conexión.
# - Gestionar el inicio de sesión y la autenticación del usuario.
# - Guardar y recuperar las credenciales en el equipo local.
# - Renovar los tokens de acceso cuando sea necesario.
# - Enviar consultas al modelo y recuperar sus respuestas.
#
# Seguridad:
# Los tokens de autenticación se almacenan fuera del repositorio,
# en el perfil local del usuario, para evitar incluirlos en GitHub.
# =============================================================================
paquetes.necesarios <- c("httr2", "openssl", "curl")

verificar.paquetes.chatgpt <- function() {
  all(vapply(paquetes.necesarios, requireNamespace, logical(1), quietly = TRUE))
}

obtener.carpeta.sesion <- function() {
  base <- Sys.getenv("LOCALAPPDATA", unset = "")
  if (!nzchar(base)) base <- path.expand("~")
  dir <- file.path(base, "StoryTrack", "chatgpt")
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  dir
}

ruta.archivo.sesion <- function() file.path(obtener.carpeta.sesion(), "profile.json")
ruta.identificador.equipo <- function() file.path(obtener.carpeta.sesion(), "host_id.txt")
ruta.identificador.aplicacion <- function() file.path(obtener.carpeta.sesion(), "client_id.txt")

leer.archivo.json <- function(path) {
  if (!file.exists(path)) return(NULL)
  tryCatch(jsonlite::fromJSON(path, simplifyVector = FALSE), error = function(e) NULL)
}

guardar.archivo.json <- function(value, path) {
  temp <- tempfile(pattern = "storytrack-", tmpdir = dirname(path))
  on.exit(unlink(temp), add = TRUE)
  jsonlite::write_json(value, temp, auto_unbox = TRUE, pretty = FALSE, null = "null")
  if (file.exists(path)) unlink(path)
  if (!file.rename(temp, path)) stop("No pude guardar la sesión local de ChatGPT.")
  invisible(path)
}

codificar.base64url <- function(raw) {
  x <- openssl::base64_encode(raw, linebreaks = FALSE)
  gsub("=+$", "", chartr("+/", "-_", x))
}

decodificar.base64url <- function(x) {
  x <- chartr("-_", "+/", x)
  pad <- (4 - nchar(x) %% 4) %% 4
  openssl::base64_decode(paste0(x, strrep("=", pad)))
}

generar.codigo.seguro <- function(n = 32L) {
  codificar.base64url(openssl::rand_bytes(n))
}

obtener.identificador.equipo <- function() {
  path <- ruta.identificador.equipo()
  if (file.exists(path)) {
    old <- trimws(readLines(path, warn = FALSE, n = 1L))
    if (grepl("^urn:uuid:[0-9a-f-]{36}$", old)) return(old)
  }
  b <- as.integer(openssl::rand_bytes(16L))
  b[7] <- bitwOr(bitwAnd(b[7], 15L), 64L)
  b[9] <- bitwOr(bitwAnd(b[9], 63L), 128L)
  h <- sprintf("%02x", b)
  uuid <- paste0(paste0(h[1:4], collapse = ""), "-",
                 paste0(h[5:6], collapse = ""), "-",
                 paste0(h[7:8], collapse = ""), "-",
                 paste0(h[9:10], collapse = ""), "-",
                 paste0(h[11:16], collapse = ""))
  value <- paste0("urn:uuid:", uuid)
  writeLines(value, path, useBytes = TRUE)
  value
}

codificar.texto.url <- function(x) utils::URLencode(enc2utf8(x), reserved = TRUE)

construir.parametros.url <- function(values) {
  paste(paste0(names(values), "=", vapply(values, codificar.texto.url, character(1))),
        collapse = "&")
}

leer.parametros.url <- function(query) {
  if (is.null(query) || !nzchar(query)) return(list())
  # httpuv entrega la consulta con el prefijo "?" en este callback.
  query <- sub("^\\?", "", query)
  pieces <- strsplit(query, "&", fixed = TRUE)[[1]]
  out <- list()
  for (piece in pieces) {
    # Dividir solo en el primer "="; el valor OAuth puede contener otros.
    pos <- regexpr("=", piece, fixed = TRUE)[1]
    key <- if (pos < 0L) piece else substr(piece, 1L, pos - 1L)
    value <- if (pos < 0L) "" else substr(piece, pos + 1L, nchar(piece))
    key <- utils::URLdecode(key)
    value <- utils::URLdecode(gsub("+", " ", value, fixed = TRUE))
    out[[key]] <- value
  }
  out
}

codificar.longitud.der <- function(n) {
  if (n < 128L) return(as.raw(n))
  bytes <- integer()
  while (n > 0) {
    bytes <- c(n %% 256L, bytes)
    n <- n %/% 256L
  }
  c(as.raw(128L + length(bytes)), as.raw(bytes))
}

construir.elemento.der <- function(tag, content) {
  c(as.raw(tag), codificar.longitud.der(length(content)), content)
}

convertir.clave.jwk.a.pem <- function(jwk) {
  if (!identical(jwk$kty, "RSA") || is.null(jwk$n) || is.null(jwk$e)) {
    stop("OpenAI devolvió una llave de firma que StoryTrack no reconoce.")
  }
  codificar.numero.der <- function(value) {
    bytes <- decodificar.base64url(value)
    bytes <- bytes[which(c(as.integer(bytes) != 0L, TRUE))[1]:length(bytes)]
    if (length(bytes) == 0L) bytes <- as.raw(0L)
    if (as.integer(bytes[1]) >= 128L) bytes <- c(as.raw(0L), bytes)
    construir.elemento.der(2L, bytes)
  }
  clave.rsa <- construir.elemento.der(48L, c(codificar.numero.der(jwk$n), codificar.numero.der(jwk$e)))
  algorithm <- as.raw(c(48, 13, 6, 9, 42, 134, 72, 134, 247, 13, 1, 1, 1, 5, 0))
  spki <- construir.elemento.der(48L, c(algorithm, construir.elemento.der(3L, c(as.raw(0L), clave.rsa))))
  b64 <- openssl::base64_encode(spki, linebreaks = FALSE)
  lines <- substring(b64, seq.int(1L, nchar(b64), by = 64L),
                     pmin(seq.int(64L, nchar(b64) + 63L, by = 64L), nchar(b64)))
  paste(c("-----BEGIN PUBLIC KEY-----", lines, "-----END PUBLIC KEY-----"), collapse = "\n")
}

verificar.identidad.chatgpt <- function(token, client_id, codigo.verificacion.esperado) {
  parts <- strsplit(token, ".", fixed = TRUE)[[1]]
  if (length(parts) != 3L) stop("El inicio de sesión devolvió un ID token inválido.")
  header <- jsonlite::fromJSON(rawToChar(decodificar.base64url(parts[1])), simplifyVector = FALSE)
  claims <- jsonlite::fromJSON(rawToChar(decodificar.base64url(parts[2])), simplifyVector = FALSE)
  if (!identical(header$alg, "RS256") || is.null(header$kid)) {
    stop("El ID token usa un método de firma no reconocido.")
  }

  discovery <- httr2::request("https://auth.openai.com/.well-known/openid-configuration") |>
    httr2::req_perform() |>
    httr2::resp_body_json(simplifyVector = FALSE)
  jwks <- httr2::request(discovery$jwks_uri) |>
    httr2::req_perform() |>
    httr2::resp_body_json(simplifyVector = FALSE)
  key <- Filter(function(item) identical(item$kid, header$kid), jwks$keys)[[1]]
  pem <- convertir.clave.jwk.a.pem(key)
  ruta.clave.temporal <- tempfile(fileext = ".pem")
  on.exit(unlink(ruta.clave.temporal), add = TRUE)
  writeLines(pem, ruta.clave.temporal, useBytes = TRUE)
  clave.publica <- openssl::read_pubkey(ruta.clave.temporal)
  signed <- charToRaw(paste(parts[1], parts[2], sep = "."))
  signature <- decodificar.base64url(parts[3])
  if (!isTRUE(openssl::signature_verify(
    signed, signature, hash = openssl::sha256, pubkey = clave.publica
  ))) {
    stop("No pude verificar la firma de la respuesta de inicio de sesión.")
  }

  audience <- claims$aud
  if (is.list(audience)) audience <- unlist(audience, use.names = FALSE)
  if (!identical(claims$iss, "https://auth.openai.com") ||
      !(client_id %in% audience) ||
      is.null(claims$exp) || as.numeric(claims$exp) <= as.numeric(Sys.time()) ||
      !identical(claims$nonce, codigo.verificacion.esperado)) {
    stop("La identidad o nonce de ChatGPT no pasó la validación de seguridad.")
  }
  claims
}

iniciar.sesion.chatgpt <- function(flow) {
  if (!verificar.paquetes.chatgpt()) {
    stop("Faltan paquetes de R. En la consola ejecuta: install.packages(c('httr2', 'openssl', 'curl'))")
  }
  if (!is.null(flow$server)) stop("Ya hay un inicio de sesión esperando autorización.")

  profile <- leer.archivo.json(ruta.archivo.sesion())
  identificador.aplicacion.guardado <- if (!is.null(profile$client_id)) profile$client_id else if (file.exists(ruta.identificador.aplicacion())) {
    trimws(readLines(ruta.identificador.aplicacion(), warn = FALSE, n = 1L))
  } else {
    NULL
  }
  port <- 1455L
  redirect_uri <- sprintf("http://127.0.0.1:%d/auth/callback", port)
  state <- generar.codigo.seguro(24L)
  nonce <- generar.codigo.seguro(24L)
  verifier <- generar.codigo.seguro(48L)
  challenge <- codificar.base64url(openssl::sha256(charToRaw(verifier)))
  flow$pending <- list(
    client_id = if (is.null(identificador.aplicacion.guardado) || !nzchar(identificador.aplicacion.guardado)) "dynamic_agent_client" else identificador.aplicacion.guardado,
    redirect_uri = redirect_uri,
    state = state,
    nonce = nonce,
    verifier = verifier
  )
  flow$result <- NULL

  aplicacion.retorno <- list(call = function(req) {
    # El navegador también puede pedir /favicon.ico; nunca tratar esas
    # solicitudes secundarias como si fueran el retorno de OAuth.
    if (!identical(req$PATH_INFO, "/auth/callback")) {
      return(list(status = 404L,
                  headers = list("Content-Type" = "text/plain; charset=utf-8"),
                  body = "Ruta no encontrada."))
    }
    query <- leer.parametros.url(req$QUERY_STRING)
    pending <- flow$pending
    body <- "StoryTrack recibió la respuesta. Puedes volver a la aplicación."
    if (!is.null(flow$result)) {
      body <- "StoryTrack ya recibió esta respuesta. Puedes volver a la aplicación."
    } else if (is.null(query$state)) {
      body <- "La respuesta no incluyó los datos de autorización esperados. Regresa a StoryTrack y vuelve a conectar."
    } else if (is.null(pending) || !identical(query$state, pending$state)) {
      flow$result <- list(error = "La verificación de seguridad falló. Intenta conectar de nuevo.")
      body <- "No pude validar este intento. Regresa a StoryTrack y vuelve a conectar."
    } else if (!is.null(query$error)) {
      flow$result <- list(error = paste("ChatGPT no autorizó la conexión:", query$error))
      body <- "La autorización no se completó. Regresa a StoryTrack."
    } else if (is.null(query$code) || !nzchar(query$code)) {
      campos <- paste(names(query), collapse = ", ")
      flow$result <- list(error = paste0(
        "ChatGPT devolvió una respuesta sin código de autorización. Parámetros recibidos: ",
        if (nzchar(campos)) campos else "ninguno", ". Intenta conectar de nuevo."
      ))
      body <- "La respuesta no incluyó un código de autorización. Regresa a StoryTrack."
    } else {
      flow$result <- query
    }
    list(status = 200L,
         headers = list("Content-Type" = "text/plain; charset=utf-8"),
         body = body)
  })
  flow$server <- httpuv::startServer("127.0.0.1", port, aplicacion.retorno)

  params <- list(
    client_id = flow$pending$client_id,
    response_type = "code",
    redirect_uri = redirect_uri,
    scope = "openid profile email offline_access resource.invoke chatgpt.tokens.use.direct",
    resource = "https://api.openai.com/v1",
    state = state,
    nonce = nonce,
    code_challenge_method = "S256",
    code_challenge = challenge
  )
  if (identical(flow$pending$client_id, "dynamic_agent_client")) {
    params$agent_name_hint <- "StoryTrack"
    params$ext_agent_host_id <- obtener.identificador.equipo()
  } else if (!is.null(profile$id_token)) {
    params$id_token_hint <- profile$id_token
  }
  url.autorizacion <- paste0("https://auth.openai.com/api/accounts/authorize?", construir.parametros.url(params))
  utils::browseURL(url.autorizacion)
  invisible(TRUE)
}

completar.sesion.chatgpt <- function(flow, callback) {
  pending <- flow$pending
  if (!is.null(callback$error)) stop(callback$error)
  if (is.null(callback$code)) stop("ChatGPT no devolvió un código de autorización.")
  client_id <- if (identical(pending$client_id, "dynamic_agent_client")) callback$client_id else pending$client_id
  if (is.null(client_id) || !nzchar(client_id) || identical(client_id, "dynamic_agent_client")) {
    stop("No recibí el identificador de registro de StoryTrack.")
  }
  # OpenAI crea el registro antes de intercambiar el código. Conservar su ID
  # permite reintentar la autorización si el código vence o falla el intercambio.
  writeLines(client_id, ruta.identificador.aplicacion(), useBytes = TRUE)

  respuesta.autenticacion <- httr2::request("https://auth.openai.com/api/accounts/oauth/token") |>
    httr2::req_method("POST") |>
    httr2::req_body_form(
      grant_type = "authorization_code",
      client_id = client_id,
      code = callback$code,
      code_verifier = pending$verifier,
      redirect_uri = pending$redirect_uri,
      resource = "https://api.openai.com/v1"
    ) |>
    httr2::req_perform() |>
    httr2::resp_body_json(simplifyVector = FALSE)
  if (is.null(respuesta.autenticacion$id_token) || is.null(respuesta.autenticacion$access_token)) {
    stop("ChatGPT no devolvió los permisos necesarios. Vuelve a conectar y autoriza el uso del plan.")
  }
  claims <- verificar.identidad.chatgpt(respuesta.autenticacion$id_token, client_id, pending$nonce)
  scopes <- strsplit(respuesta.autenticacion$scope %||% "", "\\s+")[[1]]
  if (!("chatgpt.tokens.use.direct" %in% scopes)) {
    stop("La sesión inició, pero no se autorizó el uso del plan de ChatGPT para StoryTrack.")
  }
  profile <- list(
    client_id = client_id,
    subject = claims$sub,
    email = claims$email %||% "Cuenta de ChatGPT",
    id_token = respuesta.autenticacion$id_token,
    access_token = respuesta.autenticacion$access_token,
    refresh_token = respuesta.autenticacion$refresh_token,
    expires_at = as.numeric(Sys.time()) + as.numeric(respuesta.autenticacion$expires_in %||% 3600),
    scope = respuesta.autenticacion$scope %||% ""
  )
  guardar.archivo.json(profile, ruta.archivo.sesion())
  profile
}

`%||%` <- function(x, y) if (is.null(x) || length(x) == 0L) y else x

renovar.sesion.chatgpt <- function(profile) {
  if (is.null(profile$access_token) ||
      as.numeric(profile$expires_at %||% 0) < as.numeric(Sys.time()) + 60) {
    if (is.null(profile$refresh_token)) stop("La conexión de ChatGPT venció. Pulsa Conectar con ChatGPT de nuevo.")
    refreshed <- httr2::request("https://auth.openai.com/api/accounts/oauth/token") |>
      httr2::req_method("POST") |>
      httr2::req_body_form(
        grant_type = "refresh_token",
        client_id = profile$client_id,
        refresh_token = profile$refresh_token,
        resource = "https://api.openai.com/v1"
      ) |>
      httr2::req_perform() |>
      httr2::resp_body_json(simplifyVector = FALSE)
    profile$access_token <- refreshed$access_token
    profile$refresh_token <- refreshed$refresh_token %||% profile$refresh_token
    profile$expires_at <- as.numeric(Sys.time()) + as.numeric(refreshed$expires_in %||% 3600)
    profile$scope <- refreshed$scope %||% profile$scope
    guardar.archivo.json(profile, ruta.archivo.sesion())
  }
  if (!grepl("(^|\\s)chatgpt.tokens.use.direct(\\s|$)", profile$scope %||% "")) {
    stop("La cuenta conectada no autorizó el uso del plan de ChatGPT para StoryTrack.")
  }
  profile
}

seleccionar.primer.modelo <- function(profile) {
  profile <- renovar.sesion.chatgpt(profile)
  response <- httr2::request("https://api.openai.com/v1/models") |>
    httr2::req_headers(Authorization = paste("Bearer", profile$access_token)) |>
    httr2::req_perform() |>
    httr2::resp_body_json(simplifyVector = FALSE)
  models <- Filter(function(m) identical(m$visibility, "list"), response$models)
  if (!length(models)) stop("No hay modelos disponibles para esta cuenta en este momento.")
  list(profile = profile, model = models[[1]]$slug)
}

explicar.error.api <- function(err) {
  if (is.null(err)) return("OpenAI no incluyó un código ni un mensaje de error.")
  if (is.character(err)) return(paste(err, collapse = " "))
  parts <- c(
    err$code %||% NULL,
    if (!is.null(err$param)) paste0("parámetro ", err$param),
    err$message %||% NULL
  )
  parts <- unlist(parts, use.names = FALSE)
  parts <- parts[!is.na(parts) & nzchar(parts)]
  if (length(parts)) paste(parts, collapse = ": ") else "OpenAI devolvió un error sin detalles."
}

generar.respuesta.chatgpt <- function(profile, instructions, input) {
  if (!verificar.paquetes.chatgpt()) {
    stop("Faltan paquetes de R. En la consola ejecuta: install.packages(c('httr2', 'openssl', 'curl'))")
  }
  selected <- seleccionar.primer.modelo(profile)
  profile <- selected$profile
  payload <- jsonlite::toJSON(
    list(model = selected$model, instructions = instructions,
         input = list(list(role = "user", content = input)),
         store = FALSE, stream = TRUE),
    auto_unbox = TRUE, null = "null"
  )
  handle <- curl::new_handle()
  curl::handle_setheaders(
    handle,
    Authorization = paste("Bearer", profile$access_token),
    `Content-Type` = "application/json"
  )
  curl::handle_setopt(handle, customrequest = "POST", postfields = payload, failonerror = FALSE)

  buffer <- raw()
  cuerpo.respuesta <- raw()
  answer <- ""
  completed <- FALSE
  error.transmision <- NULL
  procesar.fragmento.respuesta <- function(chunk) {
    cuerpo.respuesta <<- c(cuerpo.respuesta, chunk)
    buffer <<- c(buffer, chunk)
    txt <- rawToChar(buffer)
    lines <- strsplit(txt, "\n", fixed = TRUE)[[1]]
    termina.en.salto <- grepl("\n$", txt)
    if (termina.en.salto) {
      buffer <<- raw()
    } else if (length(lines)) {
      buffer <<- charToRaw(tail(lines, 1L))
      lines <- head(lines, -1L)
    }
    for (line in lines) {
      if (!startsWith(line, "data: ")) next
      data <- substring(line, 7L)
      if (identical(data, "[DONE]")) next
      event <- tryCatch(jsonlite::fromJSON(data, simplifyVector = FALSE), error = function(e) NULL)
      if (is.null(event$type)) next
      if (identical(event$type, "response.output_text.delta")) {
        answer <<- paste0(answer, event$delta %||% "")
      } else if (identical(event$type, "response.completed")) {
        completed <<- TRUE
      } else if (identical(event$type, "response.failed")) {
        err <- event$response$error %||% event$error
        error.transmision <<- explicar.error.api(err)
      } else if (identical(event$type, "error")) {
        err <- event$error %||% event
        error.transmision <<- explicar.error.api(err)
      }
    }
  }
  response <- curl::curl_fetch_stream(
    "https://api.openai.com/v1/responses", procesar.fragmento.respuesta, handle = handle
  )
  if (response$status_code < 200L || response$status_code >= 300L) {
    respuesta.texto <- if (length(cuerpo.respuesta)) rawToChar(cuerpo.respuesta) else ""
    body_json <- tryCatch(jsonlite::fromJSON(respuesta.texto, simplifyVector = FALSE), error = function(e) NULL)
    err <- body_json$error %||% NULL
    if (is.null(err) && !is.null(body_json$detail)) {
      detail <- body_json$detail
    } else if (!is.null(err)) {
      detail <- explicar.error.api(err)
    } else {
      detail <- if (nzchar(respuesta.texto)) respuesta.texto else "OpenAI no incluyó detalles en el cuerpo de la respuesta."
    }
    stop(paste0("OpenAI respondió HTTP ", response$status_code, ": ", detail))
  }
  if (!is.null(error.transmision)) stop(error.transmision)
  if (!completed) stop("La respuesta se interrumpió antes de completarse; vuelve a intentarlo.")
  if (!nzchar(trimws(answer))) stop("ChatGPT devolvió una respuesta vacía.")
  answer
}
