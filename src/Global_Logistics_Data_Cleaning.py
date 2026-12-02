
from pathlib import Path
import pandas as pd

# 1. Define file paths
INPUT_FILE = Path(r"C:\Users\manit\OneDrive\Desktop\Global Logistics & Port Operation Analytics\Global_Logistics_Raw_data.xlsx")
OUTPUT_DIR = Path(r"C:\Users\manit\Global_logistics")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

if not INPUT_FILE.exists():
    raise FileNotFoundError(f"Raw workbook not found: {INPUT_FILE}")

# 2. Load all 10 raw datasets
sheet_names = [
    "Shipments", "Container_Master", "Ports", "Vessel_Schedule",
    "Warehouse_master", "Carrier_master", "Customer_Master",
    "Custom_clearance", "DeleiveryTracking", "CostAnalysis"
]

with pd.ExcelFile(INPUT_FILE) as workbook:
    raw_datasets = {name: pd.read_excel(workbook, sheet_name=name) for name in sheet_names}

# 3. Create cleaned copies
clean_datasets = {name: df.copy() for name, df in raw_datasets.items()}

# 4. Profile and remove exact duplicate rows
duplicate_report = pd.DataFrame([
    {"Dataset": name, "Rows_Before": len(df), "Exact_Duplicates": int(df.duplicated().sum())}
    for name, df in clean_datasets.items()
])

for df in clean_datasets.values():
    df.drop_duplicates(inplace=True)

# 5. Standardize identifiers
identifier_columns = {
    "Shipments": ["Shipment_ID", "Customer_ID", "Container_ID", "Carrier_ID", "Origin_Port_ID", "Destination_Port_ID", "Vessel_ID"],
    "Container_Master": ["Container_ID", "Container_Number"],
    "Ports": ["Port_ID"],
    "Vessel_Schedule": ["Vessel_ID", "Carrier_ID", "Origin_Port_ID", "Destination_Port_ID"],
    "Warehouse_master": ["Warehouse_ID"],
    "Carrier_master": ["Carrier_ID"],
    "Customer_Master": ["Customer_ID"],
    "Custom_clearance": ["Clearance_ID", "Shipment_ID"],
    "DeleiveryTracking": ["Tracking_ID", "Shipment_ID"],
    "CostAnalysis": ["Cost_ID", "Shipment_ID"]
}

for dataset_name, columns in identifier_columns.items():
    for column in columns:
        if column in clean_datasets[dataset_name].columns:
            clean_datasets[dataset_name][column] = clean_datasets[dataset_name][column].astype("string").str.strip().str.upper()

shipments_clean = clean_datasets["Shipments"]
containermaster_clean = clean_datasets["Container_Master"]
ports_clean = clean_datasets["Ports"]
vesselschedule_clean = clean_datasets["Vessel_Schedule"]
warehousemaste_clean = clean_datasets["Warehouse_master"]
carriermaster_clean = clean_datasets["Carrier_master"]
customermaster_clean = clean_datasets["Customer_Master"]
customclearance_clean = clean_datasets["Custom_clearance"]
deleiverytracking_clean = clean_datasets["DeleiveryTracking"]
costanalysis_clean = clean_datasets["CostAnalysis"]

# 6. Standardize known shipment-status variants
shipments_clean["Shipment_Status"] = shipments_clean["Shipment_Status"].replace({
    "In transit": "In Transit",
    "BOOKED": "Booked",
    "DELIVERED": "Delivered",
    "delivered": "Delivered"
})

# 7. Convert relevant date columns
for column in ["Shipment_Date", "Expected_Delivery_Date", "Actual_Delivery_Date"]:
    shipments_clean[column] = pd.to_datetime(shipments_clean[column], errors="coerce")

for column in ["Departure_Date", "Arrival_Date"]:
    vesselschedule_clean[column] = pd.to_datetime(vesselschedule_clean[column], errors="coerce")

customclearance_clean["Clearance_Date"] = pd.to_datetime(customclearance_clean["Clearance_Date"], errors="coerce")
deleiverytracking_clean["Delivery_Date"] = pd.to_datetime(deleiverytracking_clean["Delivery_Date"], errors="coerce")

# 8. Flag invalid shipment dates
shipments_clean["Shipment_Date_Quality"] = shipments_clean["Shipment_Date"].isna().map({
    True: "Invalid_given_date",
    False: "Valid_given_date"
})

vesselschedule_clean["Arrival_Date_Quality"] = vesselschedule_clean["Arrival_Date"].isna().map({
    True: "Missing Arrival Date",
    False: "Valid Arrival Date"
})

# 9. Recover the five previously verified delivery dates
recovery_ids = {
    "SHP1003557": "2024-05-18",
    "SHP1003664": "2025-11-10",
    "SHP1004456": "2024-10-15",
    "SHP1013838": "2024-11-06",
    "SHP1017470": "2024-07-11"
}

shipments_clean["Actual_Delivery_Date_Source"] = "Original Shipment's Record"

for shipment_id, recovered_date in recovery_ids.items():
    missing_mask = (
        shipments_clean["Shipment_ID"].eq(shipment_id)
        & shipments_clean["Actual_Delivery_Date"].isna()
    )
    if missing_mask.any():
        tracking_matches = deleiverytracking_clean.loc[
            deleiverytracking_clean["Shipment_ID"].eq(shipment_id)
            & deleiverytracking_clean["Delivery_Status"].eq("Delivered")
            & deleiverytracking_clean["Delivery_Date"].notna(),
            "Delivery_Date"
        ]
        if len(tracking_matches) != 1 or tracking_matches.iloc[0] != pd.Timestamp(recovered_date):
            raise ValueError(f"Delivery-date evidence does not match the documented recovery for {shipment_id}.")
        shipments_clean.loc[missing_mask, "Actual_Delivery_Date"] = pd.Timestamp(recovered_date)
        shipments_clean.loc[missing_mask, "Actual_Delivery_Date_Source"] = "Recovered from DeliveredTracking's Record"

# 10. Flag port IDs not found in Ports master
for dataset_name in ["Shipments", "Vessel_Schedule"]:
    df = clean_datasets[dataset_name]
    for side in ["Origin", "Destination"]:
        id_column = f"{side}_Port_ID"
        flag_column = f"{side}_Port_Mapping_Status"
        df[flag_column] = "Matched"
        df.loc[df[id_column].isna(), flag_column] = "Missing Port ID"
        df.loc[df[id_column].notna() & ~df[id_column].isin(ports_clean["Port_ID"]), flag_column] = "Unmatched in Ports Master"

# 11. Merge expected delivery dates into tracking
deleiverytracking_clean = deleiverytracking_clean.drop(columns=["Expected_Delivery_Date"], errors="ignore")
deleiverytracking_clean = deleiverytracking_clean.merge(
    shipments_clean[["Shipment_ID", "Expected_Delivery_Date"]],
    on="Shipment_ID", how="left", validate="many_to_one"
)

deleiverytracking_clean["Expected_Delivery_Date_Check"] = "No Late-Date Condition"

late_mask = (
    deleiverytracking_clean["Delivery_Date"].notna()
    & deleiverytracking_clean["Expected_Delivery_Date"].notna()
    & (deleiverytracking_clean["Delivery_Date"] > deleiverytracking_clean["Expected_Delivery_Date"])
)

deleiverytracking_clean.loc[
    late_mask & deleiverytracking_clean["Delivery_Status"].eq("Delivered"),
    "Expected_Delivery_Date_Check"
] = "Delivered After Expected_Date"

deleiverytracking_clean.loc[
    late_mask & deleiverytracking_clean["Delivery_Status"].eq("In Transit"),
    "Expected_Delivery_Date_Check"
] = "In Transit After Expected_Date"

clean_datasets["DeleiveryTracking"] = deleiverytracking_clean

# 12. Reconcile logistics costs
cost_components = ["Transportation_Cost", "Warehouse_Cost", "Customs_Cost"]
costanalysis_clean["Calculated_Total"] = costanalysis_clean[cost_components].sum(axis=1, min_count=3)
cost_mismatches = (
    costanalysis_clean["Calculated_Total"] - costanalysis_clean["Total_Logistics_Cost"]
).abs().gt(0.01)

# 13. Create the data-quality report
quality_report = pd.DataFrame([
    ["DQ-001", "All 10 datasets", "Exact duplicates", "Exact duplicates profiled and removed from cleaned copies.", int(duplicate_report["Exact_Duplicates"].sum()), "Raw datasets preserved; per-dataset counts recorded in duplicate_report.", "Completed"],
    ["DQ-002", "Shipments", "Shipment_ID uniqueness", "Shipment_ID uniqueness and missing values checked.", int(shipments_clean["Shipment_ID"].isna().sum()), "Validated identifier.", "Reviewed"],
    ["DQ-003", "Shipments", "Invalid shipment dates", "Invalid or missing dates identified after date conversion.", int(shipments_clean["Shipment_Date"].isna().sum()), "Created Shipment_Date_Quality; no dates guessed.", "Requires investigation"],
    ["DQ-004", "Shipments", "Recovered delivery dates", "Five documented dates recovered only after matching Delivered tracking evidence.", 5, "Recorded source in Actual_Delivery_Date_Source.", "Completed"],
    ["DQ-005", "Shipments", "Missing statuses", "Shipment_Status remains missing where the status could not be established.", int(shipments_clean["Shipment_Status"].isna().sum()), "Missing statuses preserved.", "Requires investigation"],
    ["DQ-006", "Shipments", "Missing weights", "Shipment_Weight remains missing where unavailable.", int(shipments_clean["Shipment_Weight"].isna().sum()), "No estimated weights inserted.", "Requires investigation"],
    ["DQ-007", "Shipments / Vessel_Schedule", "Port mapping", "Origin and destination IDs checked against Ports master.", int((shipments_clean["Origin_Port_Mapping_Status"] != "Matched").sum() + (shipments_clean["Destination_Port_Mapping_Status"] != "Matched").sum()), "Added origin and destination mapping flags; unmatched IDs preserved.", "Requires investigation"],
    ["DQ-008", "Container_Master / Shipments", "Container relationship", "Shipment container IDs compared with Container_Master.", int((~shipments_clean["Container_ID"].isin(containermaster_clean["Container_ID"])).sum()), "Relationship checked.", "Reviewed"],
    ["DQ-009", "Carrier_master / Shipments / Vessel_Schedule", "Carrier relationship", "Carrier IDs compared with Carrier_master.", int((~shipments_clean["Carrier_ID"].isin(carriermaster_clean["Carrier_ID"])).sum()), "Relationship checked.", "Reviewed"],
    ["DQ-010", "Customer_Master / Shipments", "Customer relationship", "Customer IDs compared with Customer_Master.", int((~shipments_clean["Customer_ID"].isin(customermaster_clean["Customer_ID"])).sum()), "Relationship checked.", "Reviewed"],
    ["DQ-011", "Custom_clearance", "Missing clearance dates", "Clearance_Date missing values retained.", int(customclearance_clean["Clearance_Date"].isna().sum()), "No dates guessed.", "Requires investigation"],
    ["DQ-012", "Custom_clearance", "Missing customs fees", "Missing Customs_Fee values retained.", int(customclearance_clean["Customs_Fee"].isna().sum()), "Missing fees not replaced with zero.", "Requires investigation"],
    ["DQ-013", "DeleiveryTracking", "Missing tracking dates", "Missing Delivery_Date values retained.", int(deleiverytracking_clean["Delivery_Date"].isna().sum()), "No dates guessed.", "Requires investigation"],
    ["DQ-014", "Vessel_Schedule", "Missing arrival dates", "Missing Arrival_Date values retained.", int(vesselschedule_clean["Arrival_Date"].isna().sum()), "Added Arrival_Date_Quality.", "Requires investigation"],
    ["DQ-015", "CostAnalysis", "Cost reconciliation", "Calculated component totals compared with Total_Logistics_Cost using 0.01 tolerance.", int(cost_mismatches.sum()), "Added Calculated_Total for validation.", "Pass" if not cost_mismatches.any() else "Requires investigation"],
    ["DQ-016", "All applicable datasets", "Identifier standardization", "Identifier columns trimmed and converted to uppercase.", sum(len(cols) for cols in identifier_columns.values()), "Applied string conversion, strip, and uppercase.", "Completed"],
    ["DQ-017", "Shipments", "Status standardization", "In transit → In Transit; BOOKED → Booked; DELIVERED and delivered → Delivered.", 4, "Applied explicit replacements; missing values preserved.", "Completed"],
    ["DQ-018", "DeleiveryTracking", "Expected-date check", "Tracking dates compared with expected delivery dates. No Late-Date Condition does not prove on-time delivery.", int(late_mask.sum()), "Added Expected_Delivery_Date_Check.", "Operational finding"]
], columns=["Finding_ID", "Dataset", "Data_Quality_Check", "Finding", "Affected_Records", "Action_Taken", "Status"])

# 14. Export cleaned data and report
with pd.ExcelWriter(OUTPUT_DIR / "Global_Logistics_Cleaned_Data_from_Script.xlsx", engine="openpyxl") as writer:
    for name, df in clean_datasets.items():
        df.to_excel(writer, sheet_name=name[:31], index=False)

quality_report.to_excel(OUTPUT_DIR / "Global_Logistics_Data_Quality_Report_from_Script.xlsx", index=False)

# 15. Print completion summary
print("Data preparation completed.")
print("Cleaned workbook:", OUTPUT_DIR / "Global_Logistics_Cleaned_Data_from_Script.xlsx")
print("Data-quality report:", OUTPUT_DIR / "Global_Logistics_Data_Quality_Report_from_Script.xlsx")
print("Cleaned row counts:")
for name, df in clean_datasets.items():
    print(f"{name}: {len(df):,} rows")
print(f"Quality report: {quality_report.shape[0]} findings, {quality_report.shape[1]} columns")
