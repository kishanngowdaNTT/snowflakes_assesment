# Online Shopping Analytics – Assessment CSV Guide

## Files
- `Batch_01_Online_Shopping.csv`: 25 physical data rows, 19 columns.
- `Batch_02_Online_Shopping.csv`: 10 physical data rows, 20 columns.
- Batch 02 adds `shipping_method` to demonstrate source schema evolution.

## Important ingestion rule
The CSVs contain business/source columns only. Add `batch_id`, `source_file`, and `ingestion_timestamp` in Snowflake during ingestion. Do not add those metadata columns manually to the CSVs.

## Batch 01 scenarios
- 18 distinct valid order IDs (`ORD01001`–`ORD01018`).
- Two additional older versions: `ORD01003` and `ORD01007`. Use `order_updated_at` to select the latest version per `order_id`.
- Five intentionally invalid rows:
  - `ORD01901`: missing `customer_id`.
  - `ORD01902`: quantity is zero.
  - `ORD01903`: negative unit price.
  - `ORD01904`: discount exceeds gross line amount.
  - `ORD01905`: unsupported `order_status` (`UNKNOWN_STATUS`).

Expected after business validation and latest-version deduplication:
- 20 valid physical rows before deduplication (18 distinct order IDs plus 2 older versions).
- 18 accepted current orders after deduplication.
- 5 rejected physical rows.
- 18 current accepted orders remain after excluding the 2 older duplicate versions and 5 invalid rows from the 25 physical rows.

## Batch 02 scenarios
- New orders: `ORD02001`–`ORD02005`.
- SCD Type 1: customer `CUST505` changes name from `Kabir Mehta` to `Kabir M. Mehta` in `ORD02001`; city/state remain unchanged.
- SCD Type 2: customer `CUST506` changes from Kochi, Kerala to Bengaluru, Karnataka in `ORD02002`; customer name remains unchanged.
- Valid updates to existing orders: `ORD01005` and `ORD01006` with later `order_updated_at` values.
- Stale version: `ORD01005` with `order_updated_at = 2026-01-23 07:00:00`; this must not overwrite the newer version.
- Exact duplicate incoming row: `ORD02003` appears twice with the same values and timestamp.
- Invalid row: `ORD02006` has a discount greater than its gross line amount.

## Important SCD execution requirement
To demonstrate dbt snapshot history, run the customer snapshot after Batch 01 has been loaded and processed, then load Batch 02 and run the snapshot again. If both batches are loaded before the first snapshot run, the intermediate customer state will not be captured.

For customer snapshots, build a deduplicated customer relation with one current row per `customer_id` and a meaningful `updated_at` value. Do not snapshot raw order rows directly because one customer can have multiple orders.

## Schema evolution
- Batch 01 has 19 columns.
- Batch 02 has the same 19 columns plus `shipping_method`.
- Before loading Batch 02 into the existing Bronze target, explicitly alter the Bronze table to add `SHIPPING_METHOD VARCHAR`.
- Map the new CSV field explicitly during `COPY INTO` (or use a controlled file-format/load pattern). Do not assume positional loading into the old 19-column table will automatically handle the new field.
- Update only downstream models that need `shipping_method`.
- Demonstrate the dbt incremental model's `on_schema_change` behaviour separately from Snowflake's CSV/table schema handling.

## Suggested validation rules
- `order_id`, `order_date`, `order_status`, `order_updated_at`, `customer_id`, `product_id`, `quantity`, and `unit_price` should be present.
- `quantity > 0`.
- `unit_price >= 0`.
- `discount >= 0` and `discount <= quantity * unit_price`.
- `order_status` should be one of: Delivered, Shipped, Processing, Cancelled, Returned.
- Deduplicate by `order_id`, ordering by `order_updated_at` descending; add a deterministic tie-breaker if timestamps tie.
- Validate payment and product/customer references against their respective dimensions/reference data.

## Notes
These files are deliberately small teaching datasets, not production data. Monetary amounts are in INR (₹), and the dates are synthetic.
