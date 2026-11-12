# Optional. Install DBI and RSQLite yourself if you choose this SQL route.
if (!requireNamespace("DBI", quietly = TRUE) || !requireNamespace("RSQLite", quietly = TRUE)) {
  stop('Optional SQL route needs DBI and RSQLite. In R: install.packages(c("DBI", "RSQLite"))')
}
con <- DBI::dbConnect(RSQLite::SQLite(), "data/discovery.sqlite", flags = RSQLite::SQLITE_RO)
print(DBI::dbListTables(con))
print(DBI::dbGetQuery(con, "SELECT source, COUNT(*) AS exported_rows FROM feedback GROUP BY source"))
DBI::dbDisconnect(con)
# Reconnect read-only for your own queries; keep the starter database unchanged.
