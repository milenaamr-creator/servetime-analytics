# 🎾 ServeTime Analytics
### End-to-End Data Analytics Portfolio Project
**Automated Indoor Tennis Court | Athens, Greece | Jan–Jun 2024**

---

![Python](https://img.shields.io/badge/Python-3.11-3776AB?logo=python&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-PostgreSQL%20%2F%20SQLite-336791?logo=postgresql&logoColor=white)
![Jupyter](https://img.shields.io/badge/Notebook-Jupyter-F37626?logo=jupyter&logoColor=white)
![Status](https://img.shields.io/badge/Status-Complete-3BB273)

---

## 📋 Project Overview

**ServeTime** is a fully automated, unmanned indoor tennis court. Customers book and pay online, receive a door access code, and train alone — no staff required.

This project delivers a complete analytics solution for the business: from synthetic data generation to customer segmentation, churn prediction, time-series forecasting, and business recommendations with estimated ROI.

> **Portfolio focus:** Demonstrate the full data analyst workflow — data engineering → EDA → ML modelling → business storytelling — on a realistic, self-contained business case.

---

## 💼 Business Questions Answered

| Question | Method | Notebook Section |
|----------|--------|-----------------|
| What % of court time are we actually selling? | SQL Utilisation Query | EDA |
| Which hours and days generate the most revenue? | Heatmap + Revenue by Slot | EDA |
| Who are our best customers? | RFM Scoring + K-Means | Segmentation |
| Which acquisition channels have the best ROI? | Channel LTV/CAC Analysis | EDA |
| How many sessions will we get next month? | Prophet Forecasting | Forecasting |
| Which customers are about to churn? | Random Forest Classifier | Churn Prediction |
| What would dynamic pricing do to revenue? | Elasticity Simulation | Pricing Analysis |

---

## 📂 Repository Structure

```
servetime-analytics/
│
├── data/
│   ├── bookings.csv          # 1,725 booking records (Jan–Jun 2024)
│   ├── customers.csv         # 310 customer profiles
│   ├── payments.csv          # 1,661 payment transactions
│   └── usage_logs.csv        # 1,584 IoT door + sensor logs
│
├── sql/
│   └── queries.sql           # 10 analytical SQL queries
│       ├── Q1: Court utilisation rate by month
│       ├── Q2: Revenue by time slot
│       ├── Q3: Peak hours heatmap
│       ├── Q4: Cohort retention analysis
│       ├── Q5: RFM segmentation
│       ├── Q6: No-show & cancellation analysis
│       ├── Q7: Acquisition channel performance
│       ├── Q8: Dynamic pricing impact
│       ├── Q9: Monthly revenue trends (MoM growth)
│       └── Q10: Customer CLV + churn flag
│
├── notebooks/
│   └── servetime_analysis.ipynb    # Full analysis notebook (7 sections)
│
├── charts/                         # Auto-generated output charts
│   ├── 01_monthly_revenue_sessions.png
│   ├── 02_heatmap_day_hour.png
│   ├── 03_revenue_by_slot_category.png
│   ├── 04_acquisition_channels.png
│   ├── 05_rfm_segmentation.png
│   ├── 06_kmeans_elbow.png
│   ├── 07_bookings_forecast.png
│   ├── 08_revenue_forecast.png
│   ├── 09_prophet_components.png
│   ├── 10_price_elasticity.png
│   ├── 11_churn_feature_importance.png
│   ├── 12_churn_model_results.png
│   └── 13_roi_summary.png
│
├── docs/
│   ├── business_insights.md        # Executive report: 10 insights + ROI table
│   └── dashboard_design.md         # Power BI / Tableau design specification
│
├── generate_data.py                # Reproducible synthetic data generator
├── requirements.txt
└── README.md
```

---

## 🔑 Key Findings

| Finding | Impact |
|---------|--------|
| Peak slots (18–22h weekdays) = 52% of revenue | Raise peak floor → +€1,800/yr |
| Casual customer no-show rate = 18% | SMS reminders → recover €400/yr |
| Dynamic pricing multiplier barely moves (~1.03x avg) | Full ±25% range → +€2,000/yr |
| 30% of customers show churn risk | Re-engagement sequence → +€800/yr |
| Word-of-mouth LTV is 40% higher than paid search | Shift budget to referrals |
| **Total actionable revenue uplift** | **+€10,400/yr (+22%)** |

---

## 🧠 Technical Highlights

- **Synthetic data generation** with realistic business logic (seasonal demand curves, segment-specific behaviours, dynamic pricing, IoT logs)
- **RFM segmentation** with manual scoring AND K-Means clustering cross-validation
- **Prophet time-series** model with weekly seasonality for 60-day demand and revenue forecasting
- **Random Forest churn classifier** with feature importance and probability scoring for targeted re-engagement
- **10 production-quality SQL queries** covering utilisation, cohort retention, RFM, CLV, and pricing analysis

---

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/yourusername/servetime-analytics.git
cd servetime-analytics

# Install dependencies
pip install -r requirements.txt

# (Re-)generate the dataset
python generate_data.py

# Open the notebook
jupyter notebook notebooks/servetime_analysis.ipynb
```

---

## 📦 Requirements

```txt
pandas>=2.0
numpy>=1.24
matplotlib>=3.7
seaborn>=0.12
scikit-learn>=1.3
prophet>=1.1
faker>=18.0
nbformat>=5.7
```

---

## 📊 Dataset Schema

<details>
<summary><strong>bookings.csv</strong> (22 columns)</summary>

| Column | Type | Description |
|--------|------|-------------|
| booking_id | string | Unique booking identifier (B000001…) |
| customer_id | string | Foreign key to customers.csv |
| booking_date | date | Date the booking was made |
| session_date | date | Date of the actual court session |
| session_slot | string | Start time of slot (e.g. "18:00") |
| weekday | string | Day of week (Monday…Sunday) |
| slot_category | string | off_peak / shoulder / peak / late |
| status | string | Completed / No-Show / Cancelled |
| base_price_eur | float | Price without dynamic adjustment |
| dynamic_multiplier | float | Applied pricing multiplier (0.85–1.20) |
| final_price_eur | float | Actual price charged |
| lead_time_hours | int | Hours booked in advance |
| is_repeat_customer | bool | True if not first booking |

</details>

<details>
<summary><strong>customers.csv</strong> (15 columns)</summary>

| Column | Type | Description |
|--------|------|-------------|
| customer_id | string | Unique customer identifier |
| gender | string | M / F |
| age | int | Customer age |
| city_district | string | Athens neighbourhood |
| registration_date | date | Account creation date |
| acquisition_channel | string | Google Ads / Instagram / Referral… |
| segment | string | Casual / Regular / Enthusiast / Pro Trainee |
| membership_type | string | None / Monthly Pass / 10-Session Pack |
| loyalty_points | int | Points balance |
| preferred_time | string | Morning / Afternoon / Evening |

</details>

---

## 🎯 About This Project

This is a portfolio project built to demonstrate end-to-end data analytics skills. The dataset is synthetic but designed to reflect realistic business dynamics for a single-court automated facility in a European urban market.

If you're a recruiter or hiring manager: the business insights document (`docs/business_insights.md`) is the best place to see the commercial thinking behind the technical work.

---

**Author:** Milena Petkova 
**LinkedIn:** https://www.linkedin.com/in/milena-elshamy-864249251/ 
**Email:** milenaamr@gmail.com

*Built with Python, open-source libraries, and a genuine curiosity about the business behind the data.*
