"""
clean_data.py - ShopSmart data cleaning script.

Usage:
    python clean_data.py --input ../data --output cleaned

Steps (each is logged to cleaning_log.txt):
  1. Load the four core CSVs with proper dtypes.
  2. Drop duplicate order_ids / order_item_ids.
  3. Compute line-item order_value (quantity * unit_price).
  4. Fill missing order regions from the customers table.
  5. Flag orders whose total_amount disagrees with their line items.
  6. Flag high-value outliers (IQR rule) on completed orders - flagged, not deleted.
  7. Write cleaned_orders.csv, cleaned_order_items.csv and cleaning_log.txt.
"""
import argparse
import os
import pandas as pd


def load(folder):
    orders = pd.read_csv(os.path.join(folder, "transactions.csv"), parse_dates=["order_date"])
    items = pd.read_csv(os.path.join(folder, "order_items.csv"))
    customers = pd.read_csv(os.path.join(folder, "customers.csv"), parse_dates=["registration_date"])
    return orders, items, customers


def clean(orders, items, customers, log):
    n = len(orders)
    orders = orders.drop_duplicates("order_id")
    log.append(f"Duplicate order_ids removed: {n - len(orders)}")
    n = len(items)
    items = items.drop_duplicates("order_item_id")
    log.append(f"Duplicate order_item_ids removed: {n - len(items)}")

    items = items.assign(line_revenue=items["quantity"] * items["unit_price"])
    order_value = (items.groupby("order_id", as_index=False)["line_revenue"].sum()
                        .rename(columns={"line_revenue": "order_value"}))
    orders = orders.merge(order_value, on="order_id", how="left")
    log.append(f"Orders with no line items: {int(orders['order_value'].isna().sum())}")

    cust_region = customers.set_index("customer_id")["region"]
    missing = orders["region"].isna()
    orders.loc[missing, "region"] = orders.loc[missing, "customer_id"].map(cust_region)
    log.append(f"Missing regions found: {int(missing.sum())} | still missing after fill: "
               f"{int(orders['region'].isna().sum())}")

    mismatch = (orders["total_amount"] - orders["order_value"]).abs() > 0.05
    orders["total_mismatch"] = mismatch
    log.append(f"Orders where total_amount != sum of line items: {int(mismatch.sum())} "
               f"(excess {orders.loc[mismatch, 'total_amount'].sum() - orders.loc[mismatch, 'order_value'].sum():,.2f})")

    done = orders["status"] == "Completed"
    q1, q3 = orders.loc[done, "order_value"].quantile([0.25, 0.75])
    fence = q3 + 1.5 * (q3 - q1)
    orders["is_outlier"] = done & (orders["order_value"] > fence)
    log.append(f"Completed orders: {int(done.sum())} | IQR upper fence: {fence:,.2f} | "
               f"outliers flagged (kept): {int(orders['is_outlier'].sum())}")
    log.append(f"Completed revenue (line-item basis): {orders.loc[done, 'order_value'].sum():,.2f}")
    return orders, items


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", default=".")
    ap.add_argument("--output", default="cleaned")
    args = ap.parse_args()
    os.makedirs(args.output, exist_ok=True)

    log = []
    orders, items, customers = load(args.input)
    orders, items = clean(orders, items, customers, log)
    orders.to_csv(os.path.join(args.output, "cleaned_orders.csv"), index=False)
    items.to_csv(os.path.join(args.output, "cleaned_order_items.csv"), index=False)
    with open(os.path.join(args.output, "cleaning_log.txt"), "w") as fh:
        fh.write("\n".join(log))
    print("\n".join(log))


if __name__ == "__main__":
    main()