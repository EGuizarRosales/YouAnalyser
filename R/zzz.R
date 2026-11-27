.onLoad <- function(libname, pkgname) {
  # Load haven's namespace so that its vctrs methods for haven_labelled
  # vectors are registered. Otherwise, once vctrs is loaded (e.g. by dplyr),
  # arithmetic on haven-labelled data (e.g. in lm() or performance::r2() on
  # the bkw_ data) fails with "<haven_labelled> - <haven_labelled> is not
  # permitted".
  loadNamespace("haven")
  invisible()
}

.onAttach <- function(libname, pkgname) {
  cli::cli_inform(
    cli::cli({
      cli::cli_h1("Welcome to {.pkg {pkgname}}!")
      cli::cli_alert_success("Package loaded successfully!")
      cli::cli_text("Type {.code ?{pkgname}} to see the documentation.")
      cli::cli_text(
        "Visit the package's website for more information: {.url https://eguizarrosales.github.io/YouAnalyser/}"
      )
    }),
    class = "packageStartupMessage"
  )
}
