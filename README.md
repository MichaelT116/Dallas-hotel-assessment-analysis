# Dallas Hotel Property Assessment Analysis
- An end-to-end data analysis project examining 2022 Dallas hotel property assessment records from the Dallas Tourism Public Improvement District (DTPID).
- The project uses Python to extract and clean data from a PDF, MySQL to validate and analyze assessment records, and Power BI to create an interactive dashboard exploring property values, parcel areas, and assessment patterns.

# Project Objectives
- Extract hotel property assessment records from a PDF using Python.
- Clean, transform, and validate the extracted data using pandas.
- Import the dataset into MYSQL for data validation and exploratory analysis.
- Use SQL to examine property values, parcel areas, assessment distributions, and street-level patterns
- Build a PowerBI Dashboard to communicate key findings.

# Tools 
- Python: pdfplumber, pandas
- Database: MYSQL
- Data Analysis: SQL, exploratory data analysis (EDA), statistical analysis
- Visualization: PowerBI

# Data Source and Preparation
- The dataset was extracted from the 2022 Dallas Tourism Public Improvement District (DTPID) Assessment Roll PDF.
- Using Python and pdfplumber, 140 raw assessment records were extracted and processed into a structured dataset.

    Data Preparation included:
    - Converting extracted PDF records into a pandas DataFrame.
    - Cleaning and converting numeric fields, including assessed property values and parcel areas.
    - Reviewing duplicate DCAD assessment account numbers and removing duplicate records.
    - Handling missing street information.
    - Creating new columns such as assessed value in millions, parcel area in millions, and assessed value per parcel area unit.
- The final dataset contained 136 unique DCAD assessment accounts and 11 columns.

# SQL Analysis
- SQL techniques used included:
    - Aggregation functions and grouping to summarize property assessments
    - Common Table Expressions (CTE) to organize multi-step queries.
    - Window functions to rank records and analyze distributions.
    - CASE statements to categorize properties by assesssed value.
    - Median, average, and percentile-based analysis.
    - Street-level comparisons of assessed values and parcel areas.
    - Correlation analysis to examin the relationship between assessed value and parcel area.

# Key Findings
    - Concentration of assessed value: The 10 highest-valued assessment records represented approximately 52.8% of the total assessed value while accounting for only 7.35% of the 136 records.
    - Skewed property values: Average assessed value was approximately $20.3 million, compared with a median of approximately $8.2 million, indicating a right-skewed distribution influenced by higher-valued properties.
    - Street-level differences: N Stemmons Fwy had 11 assessment records with an average assessed value of approximately $18.3 million, compared with 15 records and an average of approximately $8.9 million along N Central Expy.
    - Parcel area and assessed value: Pearson correlation was approximately 0.32, indicating a weak positive linear relationship between parcel area and assessed value.
    - Unusual observations: HALL Arts Hotel had an unusually high assessed-value-to-parcel-area ration, prompting further examination of the record.
- The analysis demonstrated the importance of comparing averages, medians, and assessment counts, and parcel reas rather than relying on individual figures alone.

# Power BI Dashboard
- Overview:
    - Total assessed property value
    - Number of assessment records
    - Average and median assessed values
    - Top 10 properties by assessed value
    - Distribution of records across low, medium, and high assessed-value categories
- Street Analysis
    - Average assessed value by street
    - Number of assessment records by street
    - Scatter plot comparing parcel area and assessed value
- The dashboard provides a visual overview of property assessment patterns and allow susers to explore differences across properties and streets.

# Data Limitations
- The dataset represents 2022 property assessment records and does not reflect current property values or hotel conditions.
- Assessed property values should not be interpreted as hotel revenue, sale prices, profitability, or overall business performance.
- Individual rows represent DCAD assessment accounts, not necessarily distinct hotels. Some hotels may have multiple assessment accounts.
- The source PDF does not provide actual hotel room counts.
- Correlation results describe statistical associations and do not establish causation.