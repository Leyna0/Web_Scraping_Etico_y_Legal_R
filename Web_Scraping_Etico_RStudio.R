# ============================================================
# ACTIVIDAD: Web Scraping Ético y Legal con R y polite
# Asignatura: Ciencia de Datos
# Objetivo: extraer títulos y precios de libros y guardarlos
#           localmente como un tibble y un archivo CSV.
#Estudiante: Leyna Pérez
# ============================================================


pak::pak("cran::polite@0.1.4")

paquetes <- c("rvest", "dplyr", "tibble",
              "httr", "magrittr", "memoise",
              "ratelimitr", "robotstxt", "usethis")

faltantes <- paquetes[
  !vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)
]

if (length(faltantes) > 0) {
  install.packages(faltantes, repos = "https://cloud.r-project.org")
}

if (!requireNamespace("polite", quietly = TRUE)) {
  install.packages(
    "https://cran.r-project.org/bin/windows/contrib/4.6/polite_0.1.4.zip",
    repos = NULL,
    type = "win.binary"
  )
}

# PASO 2. CARGAR LIBRERÍAS
library(polite)
library(rvest)
library(dplyr)
library(tibble)

# PASO 3. DEFINIR LA PÁGINA WEB
url_base <- "https://books.toscrape.com/"

# PASO 4. CREAR UNA SESIÓN RESPETUOSA
# Usar una identificación descriptiva; no afirmar afiliación
# institucional ni incluir correos que no estén autorizados.
session <- bow(
  url = url_base,
  user_agent = "Estudiante de Ciencia de Datos - proyecto academico",
  delay = 5
)

# Mostrar la información de la sesión y revisar robots.txt.
print(session)

# PASO 5. NAVEGAR AL CATÁLOGO DE LIBROS
session_libros <- nod(
  session,
  path = "catalogue/category/books_1/index.html"
)

# PASO 6. EXTRAER EL CONTENIDO HTML
html_content <- scrape(session_libros)

# PASO 7. EXTRAER LOS TÍTULOS
titulos <- html_content %>%
  html_elements("h3 a") %>%
  html_attr("title")

# PASO 8. EXTRAER LOS PRECIOS
precios <- html_content %>%
  html_elements(".price_color") %>%
  html_text2()

# PASO 9. ORGANIZAR LOS RESULTADOS EN UN TIBBLE
# Comprobar que ambas columnas tengan la misma cantidad de datos.
if (length(titulos) != length(precios)) {
  stop("La cantidad de títulos y precios no coincide. Revise los selectores HTML.")
}

datos_libros <- tibble(
  Titulo = titulos,
  Precio = precios
)

# Mostrar los primeros registros y la estructura.
print(head(datos_libros))
glimpse(datos_libros)

# PASO 10. GUARDAR LOS DATOS EN LOCAL
write.csv(
  datos_libros,
  file = "datos_extraidos.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

# PASO 11. CONFIRMAR DÓNDE SE GUARDÓ EL ARCHIVO
cat("Archivo guardado en:\n")
cat(file.path(getwd(), "datos_extraidos.csv"), "\n")

# FIN DEL SCRIPT
