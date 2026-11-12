# Run from the extracted project root. No external packages required.
stopifnot(file.exists("Article_VoC.Rproj"))
required <- c("feedback", "orders", "customers", "products", "contacts", "claims",
              "financial_events", "cost_assumptions")
paths <- file.path("data", "raw", paste0(required, ".csv"))
stopifnot(all(file.exists(paths)), file.exists("data/discovery.sqlite"))
cat("Project files found. R:", R.version.string, "\n")
cat("Optional SQL packages installed:",
    all(vapply(c("DBI", "RSQLite"), requireNamespace, logical(1), quietly = TRUE)), "\n")
cat("No packages installed or network calls made.\n")
