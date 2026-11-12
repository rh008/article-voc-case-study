# Read identifiers and text literally; convert numeric fields explicitly.
stopifnot(file.exists("Article_VoC.Rproj"))
read_raw <- function(name) {
  read.csv(file.path("data", "raw", paste0(name, ".csv")),
           colClasses = "character", stringsAsFactors = FALSE,
           na.strings = "", fileEncoding = "UTF-8", check.names = FALSE)
}
tables <- c("feedback", "orders", "customers", "products", "contacts", "claims",
            "financial_events", "cost_assumptions")
voc <- setNames(lapply(tables, read_raw), tables)
numeric_fields <- list(
  feedback = c("rating", "rating_scale_max"),
  orders = c("item_subtotal_cad", "discount_cad", "delivery_fee_cad", "product_cogs_cad", "original_fulfillment_cost_cad"),
  products = "list_price_cad", contacts = "handling_minutes",
  financial_events = "amount_cad", cost_assumptions = "value")
for (tbl in names(numeric_fields)) {
  for (field in numeric_fields[[tbl]]) voc[[tbl]][[field]] <- as.numeric(voc[[tbl]][[field]])
}
stopifnot(!anyDuplicated(voc$feedback$feedback_id),
          !anyDuplicated(voc$orders$order_id))
linked <- na.omit(voc$feedback$order_id)
stopifnot(all(linked %in% voc$orders$order_id))
cat("Loaded discovery tables into voc. No future data opened.\n")
print(data.frame(table = names(voc), rows = vapply(voc, nrow, integer(1))))
# Example access: voc$feedback. No cleaning, labels, or joins have been applied.
