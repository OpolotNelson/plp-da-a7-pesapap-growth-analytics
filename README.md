# PesaPap Growth Analytics

## Project Overview
This project analyses user growth, transaction activity, customer value and an onboarding experiment for PesaPap, a Kenyan digital payments startup.

The analysis uses Python, Pandas, SQLite and SQL to produce a KPI scorecard, RFM customer segmentation, cohort retention analysis and an A/B experiment evaluation.

## Dataset Tables

### users
Contains registered customer information.
- Primary Key: user_id
- Fields: signup_date, county, acquisition_channel

### transactions
Contains customer transaction records.
- Primary Key: txn_id
- Foreign Key: user_id references users(user_id)
- Fields: txn_date, product, amount

### experiment
Contains onboarding experiment assignments and conversion outcomes.
- Primary Key: user_id
- Foreign Key: user_id references users(user_id)
- Fields: group, converted

## How to Run

1. Install the required packages:
   pip install -r requirements.txt

2. Generate the datasets:
   python generate_data.py

3. Open pesapap_analysis.ipynb in Jupyter Notebook or Google Colab.

4. Run all notebook cells from top to bottom.

5. The notebook creates pesapap.db and performs the analysis.

## Data Quality
The dataset contains transactions dated before the associated user's signup date. These records are identified during validation and excluded from behavioural analysis.

## Headline Recommendation
The experiment results show that simplified onboarding increased conversion from approximately 10.46% in Group A to 13.81% in Group B. The estimated relative lift is approximately 31.96%, and the difference is statistically significant.

A rollout of simplified onboarding is recommended, subject to monitoring conversion quality, transaction value and longer-term retention.

## Project Structure

- generate_data.py: Generates the project datasets.
- pesapap_analysis.ipynb: Main analysis notebook.
- sql/queries.sql: SQL validation and business analysis queries.
- reports/growth_memo.md: Executive growth recommendation.
- requirements.txt: Required Python packages.
- .gitignore: Excludes generated data and database files.
