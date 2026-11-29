# StoryTrack Configuración

**Proyecto grupal-Herramientas de Ciencia de Datos I**  
Universidad de Costa Rica-Escuela de Matemática

## Descripción

Esta carpeta está reservada para almacenar archivos de configuración y parámetros que puedan utilizarse en futuras versiones de StoryTrack.

Su objetivo es facilitar la organización del proyecto y permitir que ciertos ajustes se administren de manera independiente del código principal.

## Estado actual

En la versión actual del proyecto, esta carpeta no contiene archivos adicionales de configuración.

La aplicación utiliza principalmente los scripts ubicados en `cod/` y los datos almacenados en `data/`.

## Uso previsto

En futuras versiones, esta carpeta podría utilizarse para almacenar:

- Parámetros generales de procesamiento de subtítulos.
- Rutas relativas para la lectura y escritura de archivos.
- Archivos de configuración de ejemplo.
- Parámetros ajustables de la aplicación.
- Opciones de funcionamiento que no requieran modificar directamente los scripts.

## Seguridad de las credenciales

StoryTrack utiliza un procedimiento de autenticación local para comunicarse con ChatGPT.

Los archivos de sesión y las credenciales de autenticación se almacenan fuera del repositorio, en el perfil local del usuario.

Por razones de seguridad, no deben guardarse en esta carpeta:

- Contraseñas personales.
- Tokens de acceso o renovación.
- Claves de API.
- Archivos con credenciales privadas.

## Consideraciones

Los archivos de configuración que se incorporen en el futuro deberán documentarse para facilitar la ejecución del proyecto por otros integrantes del grupo.

Se recomienda mantener separados los parámetros generales de la aplicación y la información privada de cada usuario.