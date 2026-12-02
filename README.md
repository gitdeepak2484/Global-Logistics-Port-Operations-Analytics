# Global Logistics & Port Operations Analytics

**Client context:** OceanLink Global Logistics Pvt. Ltd.\
**Project type:** End-to-end business analytics\
**Technology stack:** Python · SQL Server · Power BI · Tableau ·
Microsoft Excel

> Transforming fragmented logistics and port-operation data into a
> validated analytical foundation, reusable business KPIs, interactive
> dashboards, and operational recommendations.

------------------------------------------------------------------------

## 1. Project Overview

OceanLink Global Logistics Pvt. Ltd. operates an international logistics
network involving shipments, ports, vessels, warehouses, carriers,
customers, customs clearance, delivery tracking, and logistics costs.
Operational information is distributed across multiple datasets, making
it difficult to monitor performance consistently and prepare timely
reports.

This project follows the business requirements in the **Global Logistics
& Port Operations Analytics BRD**. It uses Python for data profiling and
preparation, SQL Server for relational validation and reusable
analytical logic, and Power BI and Tableau for management reporting.

The project covers ten source datasets and uses the shipment table as
the central shipment-performance population.

## 2. Business Problem

The BRD identifies the following business challenges:

-   Shipment delays that can reduce customer satisfaction and delivery
    reliability.
-   Limited visibility into port operations and congestion.
-   Insufficient visibility into warehouse utilization and inventory
    movement.
-   Inconsistent carrier performance affecting delivery timelines.
-   Increasing transportation and overall logistics costs.
-   Customs-clearance delays that affect shipment schedules.
-   Lack of centralized KPI monitoring and operational reporting.
-   Time-consuming manual reporting across business functions.

## 3. Project Objectives

The objective was to establish a consistent analytics foundation to:

1.  Improve shipment-performance monitoring.
2.  Track port and warehouse operational performance using available
    source data.
3.  Evaluate carrier delivery outcomes and service performance.
4.  Monitor customs-clearance activity and recorded clearance time.
5.  Analyze logistics costs and identify major cost components.
6.  Develop reliable, reusable business KPI calculations.
7.  Provide interactive dashboards for executive and operational
    reporting.
8.  Document data-quality issues, measurement limitations, and
    opportunities for data improvement.

## 4. Data Scope

The raw Excel workbook contains ten worksheets representing the
logistics process.

  -----------------------------------------------------------------------
  Source dataset                      Business purpose
  ----------------------------------- -----------------------------------
  `Shipments`                         Shipment identifiers, dates,
                                      status, customer, container,
                                      carrier, port and vessel
                                      references, and delivery dates

  `Container_Master`                  Container number, type, capacity,
                                      and status

  `Ports`                             Port identifiers, names, countries,
                                      types, and status

  `Vessel_Schedule`                   Vessel, carrier, origin/destination
                                      ports, departure/arrival dates, and
                                      vessel status

  `Warehouse_master`                  Warehouse name, location, storage
                                      capacity, and type

  `Carrier_master`                    Carrier name, type, contact
                                      details, and service status

  `Customer_Master`                   Customer name, type, location,
                                      contact details, and status

  `Custom_clearance`                  Shipment clearance status,
                                      clearance date, and customs fee

  `DeleiveryTracking`                 Shipment tracking events, current
                                      location, delivery status, and
                                      delivery date

  `CostAnalysis`                      Transportation, warehouse, customs,
                                      and total logistics costs
  -----------------------------------------------------------------------

**Shipment population:** The preparation documentation records 20,047
raw shipment rows. After 47 exact duplicate shipment rows were removed
from the cleaned copy, the shipment population was 20,000 rows. The
other source tables were retained as separate worksheets; their
dataset-specific duplicate counts should be read from the project
quality/profile outputs rather than inferred.

The workbook worksheet names above reflect the supplied implementation.
Some entity labels in the BRD use slightly different naming conventions.

## 5. Technology Stack and Architecture

  -----------------------------------------------------------------------
  Layer                   Technology              Responsibility
  ----------------------- ----------------------- -----------------------
  Source data             Microsoft Excel         Raw operational
                                                  datasets

  Data preparation        Python, pandas, Jupyter Profiling, validation,
                          Notebook                cleaning,
                                                  standardization,
                                                  exception flags, and
                                                  exports

  Analytical database     Microsoft SQL Server    Database schema,
                                                  relational checks, KPI
                                                  calculations,
                                                  analytical queries, and
                                                  views

  Business intelligence   Power BI                Six executive and
                                                  functional dashboards

  Business intelligence   Tableau                 Five BRD-aligned
                                                  dashboards and
                                                  executive
                                                  recommendations

  Documentation           Markdown, Excel, Word,  Methodology, quality
                          PowerPoint              findings, reporting,
                                                  and project
                                                  communication
  -----------------------------------------------------------------------

### End-to-end workflow

``` text
Raw Excel workbooks (10 datasets)
             |
             v
Python / Jupyter Notebook
Profiling, validation, cleaning,
standardization and quality reporting
             |
             v
Cleaned Excel datasets
             |
             v
SQL Server
Schema, data validation, KPI logic,
analytical queries and reusable views
             |
       +-----+------+
       |            |
       v            v
    Power BI     Tableau
   6 dashboards  5 dashboards
       |            |
       +-----+------+
             |
             v
Business findings, recommendations
and project documentation
```

## 6. Python --- Data Profiling, Validation and Preparation

The Jupyter notebook documents the data-preparation workflow. The
original raw DataFrames were retained separately, and cleaning
operations were applied to cleaned copies.

### Validation and preparation performed

-   Profiled and removed exact duplicate rows from cleaned copies.
-   Standardized identified identifier columns by converting them to
    strings, trimming leading/trailing whitespace, and converting
    alphabetic characters to uppercase.
-   Standardized known shipment-status variants, including `In transit`
    to `In Transit`, `BOOKED` to `Booked`, and `DELIVERED` / `delivered`
    to `Delivered`.
-   Profiled missing values and recorded issues requiring investigation.
-   Converted relevant shipment, vessel, customs-clearance, and tracking
    date fields to datetime.
-   Flagged invalid shipment-date values rather than guessing
    replacement dates.
-   Recovered five missing actual delivery dates only when a matching
    `Delivered` tracking record provided a single verified date;
    recorded the recovery source.
-   Checked origin and destination port identifiers against the Ports
    master and retained unmatched identifiers with mapping-status flags.
-   Validated relationships between shipments and container, carrier,
    customer, customs, tracking, cost, and vessel-schedule datasets.
-   Compared tracking dates with expected delivery dates and created a
    helper classification field.
-   Reconciled the sum of transportation, warehouse, and customs cost
    components against the recorded total logistics cost using a 0.01
    tolerance.
-   Exported cleaned datasets and a structured data-quality report.

### Data-quality principles

-   Raw source data is preserved separately from cleaned data.
-   Missing values are not automatically converted to zero.
-   Missing shipment weights are not estimated.
-   Missing shipment statuses are not inferred without reliable
    evidence.
-   Invalid dates are flagged rather than silently corrected.
-   Unmatched port identifiers are retained and flagged pending
    authoritative master-data validation.
-   Operational outcomes, such as late deliveries, are not automatically
    classified as data errors.

### Key documented data-quality findings

The notebook's 18-row quality report records the following notable
findings:

  ------------------------------------------------------------------------
  Finding                          Documented result Treatment
  --------------------- ---------------------------- ---------------------
  Exact duplicate                                 47 Removed from the
  shipment rows                                      cleaned shipment
                                                     copy; raw data
                                                     retained

  Shipment identifier         20,000 rows and 20,000 Validated
  uniqueness                              unique IDs 

  Invalid source                                  21 Flagged; no dates
  shipment dates                                     guessed

  Missing actual                                   5 Recovered from
  delivery dates                                     matching delivered
  recovered                                          tracking evidence and
                                                     provenance recorded

  Shipment status                                 18 Preserved for
  missing                                            investigation

  Shipment weight                                 72 Preserved; no
  missing                                            imputation

  Port master mapping    19 distinct IDs absent from Mapping flags added;
                                        Ports master records retained

  Missing                                      5,104 Preserved; includes 2
  customs-clearance                                  records marked
  dates                                              Cleared requiring
                                                     investigation

  Missing customs fees                            41 Preserved; not
                                                     replaced with zero

  Missing tracking                             1,072 Preserved
  delivery dates                                     

  Missing vessel               605 Scheduled records Preserved pending
  arrival dates                                      confirmation of the
                                                     business rule

  Cost component                No mismatches in the Matched within 0.01
  reconciliation           documented notebook check tolerance

  Identifier                   23 identifier columns Standardized and
  standardization                                    verified

  Shipment status           64 known status variants Standardized; 18
  standardization                                    missing statuses
                                                     remain unresolved
  ------------------------------------------------------------------------

The preparation documentation also records 9,614 shipment rows with
unmatched origin-port IDs, 9,380 with unmatched destination-port IDs,
and 3,660 vessel-schedule rows with at least one unmatched port. The 19
unmatched port IDs require an authoritative reference before they can be
added to the Ports master.

**Reproducibility note:** The repository contains both the original
notebook outputs and separately generated `_from_Script` outputs. The
preparation documentation explicitly states that the Python script
output must be validated against the notebook's cleaned workbook and
quality report before the script is treated as an identical, fully
reproducible pipeline. These outputs should not be assumed to be
interchangeable.

## 7. SQL Server --- Database and Analytical Layer

The SQL deliverable is `Global_Logistics.sql`. It contains the SQL
Server database/table creation work, table and row-count verification,
data-quality and relationship checks, business KPI calculations,
analytical queries, and reporting views.

### SQL work performed

-   Created the `Global_Logistics` database and tables for the ten
    logistics datasets.
-   Verified table creation and loaded-table row counts.
-   Checked shipment identifiers for missing values and uniqueness.
-   Validated shipment relationships with container, carrier, customer,
    port, vessel, customs-clearance, delivery-tracking, and cost
    records.
-   Calculated shipment delivery and transit metrics using date-based
    logic.
-   Analyzed recorded port activity, route transit, carrier outcomes,
    logistics costs, and customs-clearance performance.
-   Created reusable views for downstream reporting.

### Analytical SQL views included

-   `vw_Customs_Clearance_Time_KPI`
-   `vw_Origin_Port_Shipment_Performance`
-   `vw_Destination_Port_Shipment_Performance`
-   `vw_Consolidated_Port_Performance`
-   `vw_Route_Transit_Performance`
-   `vw_Shipment_Delay_Performance`
-   `vw_Logistics_Cost_Analysis`
-   `vw_Customs_Clearance_Performance`

### Business KPIs specified in the BRD

The project evaluated the following KPI requirements and their
measurability against the available data:

-   Total Shipments
-   On-Time Delivery Percentage
-   Shipment Delay Percentage
-   Average Transit Time
-   Port Congestion Rate
-   Warehouse Utilization Percentage
-   Container Utilization Percentage
-   Carrier SLA Compliance Percentage
-   Transportation Cost per Shipment
-   Total Logistics Cost
-   Customs Clearance Time
-   Delivery Success Rate

Where the source data did not support a reliable measure, the limitation
was documented instead of presenting an unsupported KPI as actual
performance.

## 8. Power BI --- Six Dashboards

The Power BI deliverable contains six dashboards, as documented in the
final project presentation:

1.  **Executive Overview** --- shipment volume and status, delivery and
    delay indicators, average transit time, total logistics cost, and
    monthly shipment/cost trends.
2.  **Shipment Performance** --- delivery variance and shipment
    exceptions.
3.  **Port Operations** --- recorded port activity and shipment status
    mix.
4.  **Warehouse Performance** --- warehouse information and recorded
    storage capacity.
5.  **Carrier Performance** --- carrier delivery outcomes and shipment
    mix.
6.  **Cost Analysis** --- logistics cost components and cost trends.

**Deliverable:** Power BI report file (`.pbix`).

## 9. Tableau --- Five Dashboards

The Tableau workbook contains five dashboards aligned to the project
brief:

1.  **Executive Summary**
2.  **Global Port Performance**
3.  **Shipment Delay Analysis**
4.  **Route Performance Analysis**
5.  **Executive Recommendations**

The Executive Recommendations dashboard translates findings into
suggested actions relating to shipment delivery, port operations, route
efficiency, and logistics costs.

**Deliverable:** Tableau packaged workbook (`.twbx`).

## 10. Key Business Findings

The final project presentation reports the following analytical results.

### Shipment delivery performance

Delivery outcomes were calculated only for shipments with both expected
and actual delivery dates.

  Delivery outcome               Shipments      Share
  --------------------------- ------------ ----------
  Late                               8,222     63.38%
  On time                            1,516     11.69%
  Early                              3,234     24.93%
  **Total with both dates**     **12,972**   **100%**

The high late-delivery share supports targeted reviews of consistently
delayed routes, carrier execution, and delivery commitments.

### Route and port performance

-   398 unique origin--destination routes were identified from matched
    vessel-schedule records.
-   Average transit time varied materially by route; some route averages
    reached 35 days.
-   Port performance was assessed across 21 mapped ports using shipment
    activity, status mix, and delivery-timing benchmarks.
-   Port activity can count a shipment at both origin and destination;
    port activity totals must therefore not be interpreted as unique
    company-wide shipments.

### Logistics cost

Total recorded logistics cost was approximately **₹3.75 billion**.

  Cost component     Approximate amount   Share
  ---------------- -------------------- -------
  Customs                 ₹2.87 billion     77%
  Transportation        ₹726.24 million     19%
  Warehouse             ₹153.55 million      4%

Customs is the largest recorded logistics cost component and is a
priority area for fee visibility and process review.

### Customs and carrier performance

-   Average recorded customs-clearance time: **8.21 days**.
-   Carrier on-time performance varies.
-   The presentation reports a **27.90% carrier SLA compliance proxy**.
    This is not verified contractual SLA compliance because contractual
    targets and service windows were not available.

### Transit time

The SQL analysis documents an average shipment transit time of **21.14
days** for the qualifying shipment records used in that calculation.
Transit-time metrics should be interpreted using the date-validity and
status filters defined in the SQL.

## 11. Business Recommendations

The final presentation recommends the following operational actions:

1.  Establish route-level delay reviews for consistently late lanes.
2.  Investigate delivery exceptions with carriers and operations teams.
3.  Revisit delivery commitments and escalation procedures where
    delivery performance is weak.
4.  Review customs fees and clearance duration to identify process and
    cost-saving opportunities.
5.  Monitor port-level shipment volumes and status mix to prioritize
    operational attention.
6.  Establish recurring performance reviews with action owners and
    follow-up tracking.

### Recommended data improvements

-   Improve port-ID mapping and master-data governance.
-   Capture berth occupancy, vessel queue length, and waiting time to
    measure actual port congestion.
-   Record occupied warehouse capacity and inventory movement.
-   Define contractual carrier SLA targets and service windows.
-   Standardize container capacity and actual-load units.

## 12. Measurement Limitations

The following limitations are important when interpreting the dashboards
and KPIs:

  -----------------------------------------------------------------------
  Measure                             Limitation
  ----------------------------------- -----------------------------------
  Actual port congestion              Berth occupancy, vessel waiting
                                      time, queue length, and
                                      port-capacity data were not
                                      available

  Warehouse utilization               Occupied warehouse capacity was
                                      unavailable

  Container utilization               Container capacity and actual-load
                                      units were not sufficiently
                                      comparable

  Contractual carrier SLA compliance  Contractual targets and service
                                      windows were unavailable

  Delivery performance                Delivery timing excludes shipments
                                      without both expected and actual
                                      delivery dates

  Port activity                       A shipment may be counted at both
                                      origin and destination

  Root-cause attribution              Missing or inconsistent operational
                                      records require validation before
                                      assigning causes
  -----------------------------------------------------------------------

The project therefore distinguishes measured performance, proxy
indicators, and metrics that cannot be reliably calculated from the
supplied data.

## 13. Repository Structure

The repository is intended to be organized as follows. File placement
should be finalized after checking the contents and size of each
deliverable.

``` text
global-logistics-port-operations-analytics/
│
├── README.md
├── .gitignore
├── requirements.txt
│
├── docs/
│   ├── BRD/
│   │   └── Global_Logistics_Port_Operations_Analytics_BRD.pdf
│   ├── data-preparation/
│   │   └── Global_Logistics_Data_Preparation_Documentation.docx
│   └── data-quality/
│       └── Global_Logistics_Data_Quality_Report.xlsx
│
├── data/
│   ├── raw/
│   │   └── Global_Logistics_Raw_data.xlsx
│   └── processed/
│       └── Global_Logistics_Cleaned_Data.xlsx
│
├── notebooks/
│   └── DataValidation & DataCleaning.ipynb
│
├── src/
│   └── Global_Logistics_Data_Cleaning.py
│
├── sql/
│   └── Global_Logistics.sql
│
├── power-bi/
│   └── Global Logistics.pbix
│
├── tableau/
│   └── Global Logistics.twbx
│
├── reports/
│   └── [approved analytical reports and insight summaries]
│
├── presentation/
│   └── Global_Logistics_Analytics_Project_Presentation.pptx
│
└── images/
    └── [dashboard preview images]
```

The separate `_from_Script` Excel outputs should be retained only if
their purpose is clearly documented and their differences from the
notebook outputs are explained. Avoid uploading duplicate workbooks
without explaining why both are included.

## 14. Project Deliverables

  --------------------------------------------------------------------------------------------
  Deliverable                         File / artifact
  ----------------------------------- --------------------------------------------------------
  Business requirements               `Global_Logistics_Port_Operations_Analytics_BRD.pdf`

  Raw datasets                        `Global_Logistics_Raw_data.xlsx`

  Cleaned datasets                    `Global_Logistics_Cleaned_Data.xlsx`

  Data preparation notebook           `DataValidation & DataCleaning.ipynb`

  Reusable Python script              `Global_Logistics_Data_Cleaning.py`

  Data-quality report                 `Global_Logistics_Data_Quality_Report.xlsx`

  Data-preparation documentation      `Global_Logistics_Data_Preparation_Documentation.docx`

  SQL database and analytical logic   `Global_Logistics.sql`

  Power BI report                     `Global Logistics.pbix`

  Tableau report                      `Global Logistics.twbx`

  Final project presentation          `Global_Logistics_Analytics_Project_Presentation.pptx`
  --------------------------------------------------------------------------------------------

The SQL file contains the database and SQL implementation script; the
repository does not contain a standalone live SQL Server database backup
unless one is separately created and added.

## 15. Reproducing the Analysis

### Python environment

1.  Install Python.
2.  Clone or download this repository.
3.  Open a terminal in the repository directory.
4.  Install the required Python packages.
5.  Open the Jupyter notebook and update input/output paths to match the
    repository structure.
6.  Run the notebook in sequence and review the data-quality outputs.

Example setup:

``` bash
python -m venv .venv
```

Activate the environment on Windows PowerShell:

``` powershell
.\.venv\Scripts\Activate.ps1
```

Install the packages:

``` bash
python -m pip install pandas openpyxl jupyter ipykernel
```

Launch Jupyter:

``` bash
jupyter notebook
```

**Execution note:** The supplied Python script currently contains
machine-specific absolute file paths. Update its input and output paths
before running it on another computer. Validate its generated workbook
and quality report against the documented notebook outputs.

### SQL Server

1.  Open the SQL script in SQL Server Management Studio or a compatible
    SQL Server editor.
2.  Connect to an authorized SQL Server instance.
3.  Review the database-creation statement and execution permissions.
4.  Prepare and load the cleaned datasets into the corresponding tables.
5.  Execute the validation and analytical sections.
6.  Create and validate the reporting views.

The SQL script is designed for SQL Server syntax. Review database
permissions, table-load order, and object-existence conditions before
rerunning it in an existing environment.

### Power BI and Tableau

-   Open the `.pbix` report in Power BI Desktop.
-   Review data-source connections and refresh settings.
-   Open the `.twbx` workbook in Tableau Desktop.
-   Review extract or file-based data connections and refresh them where
    required.

Local file paths and database connections may need to be updated on
another machine.

## 16. Data Governance and Publication Notes

Before publishing this repository publicly:

-   Confirm that the source datasets and all derived data are authorized
    for public distribution.
-   Inspect customer names, contact details, shipment identifiers,
    locations, and any other potentially sensitive fields.
-   Inspect the Power BI and Tableau files for embedded data, extracts,
    credentials, and connection details.
-   Do not commit passwords, access tokens, private connection strings,
    or confidential client information.
-   If raw data cannot be shared, publish documentation and safe
    anonymized/sample data only, and explain the restriction.
-   Keep raw and processed datasets clearly separated.
-   Preserve data lineage and document transformations and unresolved
    exceptions.

## 17. Conclusion

This project establishes an end-to-end analytics workflow for global
logistics and port operations. Python provides documented data
preparation and quality checks; SQL Server provides a centralized
analytical layer with reusable calculations and views; Power BI and
Tableau communicate operational and executive performance; and the final
recommendations connect the evidence to practical improvement
opportunities.

The most significant areas for management attention are late-delivery
performance, route-level variation, customs-related cost, clearance-time
visibility, carrier monitoring, and the quality of operational master
data.

The project also makes measurement limitations explicit so that
decision-makers can distinguish verified KPIs from proxies and
unavailable measures.

------------------------------------------------------------------------

**Project:** Global Logistics & Port Operations Analytics\
**Client context:** OceanLink Global Logistics Pvt. Ltd.\
**Tools:** Python · SQL Server · Power BI · Tableau · Excel
