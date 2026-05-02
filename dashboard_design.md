# ServeTime Analytics — Dashboard Design Specification
## Tool: Power BI (also applicable to Tableau)
## 4 Dashboard Pages

---

## PAGE 1 — Executive Overview
**Subtitle:** "The business at a glance — revenue, utilisation, and growth"

### Layout: KPI Strip (top) + 3 charts (bottom row)

#### KPI Cards (top strip — 5 cards across):
| Card | Metric | Format | Conditional Format |
|------|--------|--------|--------------------|
| Gross Revenue (MTD) | €X,XXX | Currency | Green if >last month |
| Completed Sessions (MTD) | XXX | Integer | Trend arrow |
| Utilisation Rate | XX% | Percentage | Red <40%, Amber 40–60%, Green >60% |
| No-Show Rate | X.X% | Percentage | Red >10%, Green <5% |
| Avg Booking Value | €XX.XX | Currency | Trend arrow |

#### Chart 1 (left, 40% width): Combo Chart
- **Title:** "Monthly Revenue & Sessions"
- Bar chart = Gross Revenue per month (€) — primary axis
- Line chart = Completed Sessions — secondary axis
- Colours: Blue bars, Orange line
- Filter: Date range slicer (month/week toggle)

#### Chart 2 (centre, 30% width): Donut Chart
- **Title:** "Bookings by Status"
- Segments: Completed / No-Show / Cancelled
- Colours: Green / Red / Grey
- Centre label: Total bookings count

#### Chart 3 (right, 30% width): Gauge or Bullet Chart
- **Title:** "Court Utilisation vs Target"
- Target line: 65% utilisation
- Current value: actual utilisation
- Background bands: Red 0–40% / Amber 40–60% / Green 60%+

---

## PAGE 2 — Demand & Pricing Intelligence
**Subtitle:** "When are customers booking, and are we pricing optimally?"

### Layout: Heatmap (top, full width) + 2 charts (bottom row)

#### Heatmap (full width):
- **Title:** "Booking Heatmap — Day × Hour of Day"
- Rows: Days of week (Mon–Sun)
- Columns: Hours (06:00–22:00)
- Values: Count of completed bookings
- Colour scale: White → Deep Orange (more bookings = darker)
- Tooltip: Show avg price + bookings count on hover
- Slicers: Month selector, Slot Category toggle

#### Chart 1 (left, 50% width): Grouped Bar Chart
- **Title:** "Revenue by Slot Category & Month"
- X-axis: Month (Jan–Jun)
- Grouped bars: Peak / Shoulder / Off-Peak / Late
- Colour per category: consistent palette
- Annotations: % of total revenue per category

#### Chart 2 (right, 50% width): Scatter Plot
- **Title:** "Dynamic Pricing: Multiplier vs Bookings"
- X-axis: Dynamic price multiplier (0.85–1.20)
- Y-axis: Slot booking count
- Colour: Slot category
- Size: Revenue generated
- Reference line at x=1.0 (base price)
- **Business Q answered:** Does raising price reduce bookings?

---

## PAGE 3 — Customer Intelligence
**Subtitle:** "Who are our customers, where do they come from, and will they return?"

### Layout: Segment distribution (left column) + Retention + Acquisition (right column)

#### Chart 1 (left, 35% width): Stacked Bar or Tree Map
- **Title:** "Customer Segments by Revenue"
- Groups: Champions / Loyal / New / At Risk / Lost (RFM labels)
- Value: Total revenue per segment
- Tooltip: Avg frequency, Avg spend, Count
- Colour: Traffic-light — Champions = deep blue, Lost = light grey

#### Chart 2 (top-right, 65% width): Cohort Retention Table
- **Title:** "Monthly Cohort Retention"
- Rows: Cohort month (Jan–Apr cohorts visible)
- Columns: M0 / M1 / M2 / M3
- Values: % of cohort still active each month
- Colour: White (0%) → Blue (100%) heatmap
- **Business Q answered:** Are we retaining customers month over month?

#### Chart 3 (bottom-right, 65% width): Horizontal Bar (sorted)
- **Title:** "Revenue & Customer Count by Acquisition Channel"
- Dual bar: Revenue (€) + Customer Count
- Sort: by Revenue DESC
- Colour: Highlight best-LTV channel (Referral/Word of Mouth)
- Annotations: CAC estimate per channel (text labels)

---

## PAGE 4 — Operational & Churn Monitoring
**Subtitle:** "Facility health, churn risk, and re-engagement priorities"

### Layout: Alert KPIs (top) + Usage stats (left) + Churn list (right)

#### Alert KPI Cards (top strip — 4 cards):
| Card | Metric | Alert Logic |
|------|--------|-------------|
| Customers at Churn Risk | XX | Red badge if >25% of active base |
| Access Failures (30d) | X | Red if >3 |
| Facility Issues Reported | X | Red if >2 |
| Avg Session Duration | XX min | Amber if <45 min |

#### Chart 1 (left, 45% width): Usage Profile
- **Title:** "Actual vs Scheduled Session Duration"
- Histogram of `actual_duration_min` from usage_logs
- Reference line at 60 min (scheduled slot length)
- Shows: Most customers use 45–65 min (slightly under full slot)

#### Chart 2 (left below, 45% width): Ball Machine Adoption
- **Title:** "Ball Machine Usage Rate by Segment"
- Horizontal bar: % of sessions with ball machine used
- Grouped by customer segment
- **Business Q:** Does ball machine adoption correlate with retention?

#### Chart 3 (right, 55% width): Churn Risk Table
- **Title:** "🚨 At-Risk Customers — Action Required"
- Table with columns:
  - Customer Name / Segment / Last Booking / Days Inactive / Churn Probability / CLV Tier
- Conditional formatting: Red rows for P(churn) > 0.70
- Sorted by: CLV Tier DESC, Churn Probability DESC
- Button: "Export Re-engagement List" → triggers CSV export
- Slicer: Filter by CLV tier (Platinum / Gold / Silver / Bronze)

---

## Global Design Specifications

### Colour Palette (Brand)
```
Primary Blue   : #2E86AB  (headers, primary bars)
Action Orange  : #F18F01  (highlights, CTAs)
Success Green  : #3BB273  (positive trends)
Alert Red      : #E84855  (churn, no-shows, issues)
Neutral Grey   : #A0A0A0  (background elements, cancelled)
Dark Text      : #1A1A2E  (all body text)
Background     : #F8F9FA  (canvas)
Card BG        : #FFFFFF
```

### Typography
- Headers: Segoe UI Semibold 14pt
- KPI values: Segoe UI Bold 24pt
- Chart labels: Segoe UI 10pt
- Tooltips: Segoe UI 9pt italic

### Global Slicers (visible on all pages):
1. Date Range (month granularity)
2. Customer Segment (multi-select)
3. Slot Category (multi-select)

### Interactions
- All charts are cross-filtered: clicking a segment in one chart filters all others on the page
- Drill-through: clicking a customer segment on Page 3 drills to a customer detail page
- Bookmarks: "Reset Filters" button on each page

---

*Dashboard Design Specification | ServeTime Analytics | Portfolio Project 2024*
