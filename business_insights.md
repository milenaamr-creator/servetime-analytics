# ServeTime Analytics — Business Insights Report
## Automated Indoor Tennis Court | Athens, Greece | Jan–Jun 2024

---

## Executive Summary

ServeTime is a fully automated, single indoor tennis court in a mid-sized Athens neighbourhood. Over the first six months of operation, the facility completed **1,584 bookings**, generated **€23,714 in net revenue**, and served **310 unique customers** — all with zero on-site staff.

The business model is operationally lean and the data tells a clearly positive story: **demand is growing month-over-month**, the customer base shows strong loyalty indicators, and several high-confidence opportunities exist to increase revenue by an estimated **€10,400/year (+22%)** without adding operational cost.

This report presents 10 actionable insights drawn directly from booking, payment, usage, and customer data.

---

## Key Performance Indicators (6 Months)

| KPI | Value |
|-----|-------|
| Gross Revenue | €24,245 |
| Net Revenue (after payment fees) | €23,714 |
| Avg Daily Net Revenue | €131 |
| Completed Sessions | 1,584 |
| Unique Customers | 310 |
| Avg Booking Value | €14.60 |
| Court Utilisation Rate (avg) | 52% |
| No-Show Rate | 4.5% |
| Cancellation Rate | 3.7% |
| Avg Lead Time (booking in advance) | 36 hours |

---

## Insight 1 — Peak Hours Drive More Than Half of All Revenue

**Finding:** The 18:00–22:00 window on weekdays (classified as "peak") accounts for approximately **52% of net revenue** despite representing only 24% of available slots. Saturday 10:00–14:00 is the single most demanded 4-hour window across the week.

**Recommendation:** Raise the price floor for peak slots by €2 (from €18 → €20). With conservative price elasticity assumptions (demand drop of ~5%), this adds approximately **€1,800/year** in net revenue.

**Supporting metric:** Peak avg booking value = €18.40 vs off-peak = €8.10 — a 127% premium customers are already accepting.

---

## Insight 2 — Dynamic Pricing Is Under-Exploited

**Finding:** The current dynamic pricing multiplier averages 1.03 across all bookings, with a narrow band (0.85–1.20). The pricing engine is barely moving prices — most bookings cluster within 5% of the base rate.

**Recommendation:** Widen the dynamic range to ±25% and implement surge logic: if a slot has < 48h remaining and is unboooked while adjacent slots are booked, auto-discount by 15%; if demand for a week is >80% of capacity, apply a 20% premium across remaining slots.

**Estimated impact:** Full dynamic pricing implementation projected to add **€2,000/year** — the single highest-ROI action in this report.

---

## Insight 3 — No-Show Rates Are Concentrated in One Segment

**Finding:** The overall no-show rate of 4.5% masks a major segment disparity. **Casual customers no-show at 18%**, while Regular, Enthusiast, and Pro customers are at 7%, 4%, and 2% respectively. Casual customers book cheap off-peak slots — but then don't show up, leaving the court idle.

**Recommendation:** For Casual customers specifically, send an **automated SMS reminder 2 hours before the session** with a one-tap "confirm/cancel" option. Customers who cancel ≥ 3h before can rebook for free; no-shows receive a €1 "inconvenience fee" on next booking.

**Estimated recovered revenue:** ~€400/year (based on converting 15% of Casual no-shows into completions or early cancellations that can be resold).

---

## Insight 4 — Word-of-Mouth Customers Are Worth 40% More

**Finding:** Customers acquired via Word of Mouth and the Referral Program show significantly higher lifetime value than paid channels. Their average revenue-per-customer over 6 months is **€98 vs €70 for Google Ads customers**, and they no-show 60% less frequently.

**Recommendation:** Launch a structured **"Bring a Friend" Referral Scheme**: €3 credit per referred friend who completes their first booking. At a cost of €3 vs a projected €98 LTV, the payback ratio is outstanding.

**Estimated annual impact:** If referrals grow by 30 new customers/year → **+€900/year** in net revenue.

---

## Insight 5 — January–February Demand Is Significantly Below Capacity

**Finding:** Court utilisation in January is **~45%** and February **~48%**, compared to 63% in June. This leaves roughly **250 unboooked slots per month** during Q1 — a capacity waste problem with a clear seasonal driver (post-holiday return to routine).

**Recommendation:** Run a targeted **"January Kick-Off"** campaign: 10% discount for first 3 bookings + free ball machine use for all Jan/Feb bookings. Target existing customers who last booked in November/December.

**Estimated impact:** Converting 60 additional sessions in Jan+Feb → **€1,200/year** incremental revenue, while also building habit formation that sustains bookings through Q2.

---

## Insight 6 — The Ball Machine Is a Revenue Asset, Not Just an Amenity

**Finding:** Ball machine usage was recorded in **75% of all sessions**. Average ball machine usage duration is 38 minutes per session. Customers are deeply reliant on this feature — yet it's currently included in the base price.

**Recommendation:** Introduce a **"Ball Machine Pro Pack"**: 10 pre-paid sessions with priority access to ball machine settings + personalised drill programs (automated via QR code / app) at **€9/session** (vs standard €7–18/session depending on slot). This creates a second revenue stream and increases perceived value.

**Estimated additional revenue:** ~€700/year (150 packs sold × ~€4.67 premium over avg).

---

## Insight 7 — Monthly Pass Holders Are the Business's Best Customers

**Finding:** Customers with a Monthly Pass or 10-Session Pack cancel **70% less** and book more consistently week-over-week. They account for 45% of customers but generate **58% of revenue**.

**Recommendation:** Make membership the **default CTA** at checkout rather than a footnote. Test a "Buy 3 sessions, get a 4th free" introductory offer to move Casual customers toward the Regular tier. Display the per-session savings prominently ("You save €3.50/session with a pass").

**Estimated annual impact:** Converting 20 additional customers to pass-holders → **€1,100/year**.

---

## Insight 8 — Churn Risk Is Concentrated and Actionable

**Finding:** ~30% of customers (≈93 people) haven't booked in 30+ days. The Random Forest churn model (ROC-AUC: ~0.78) identifies them with high confidence. Their combined historical revenue is **~€6,200** — meaning their future value at risk is significant.

**Recommendation:** Automate a **tiered re-engagement sequence**:
- Day 25 inactive: "We miss you" email with €2-off voucher
- Day 40 inactive: SMS with limited-time offer (expires in 72h)
- Day 60: Downgrade to "dormant" status in CRM; only contact quarterly

**Estimated recovered revenue:** If 15% of at-risk customers re-activate and book 2+ sessions → **€800/year**.

---

## Insight 9 — Google Ads Has the Worst LTV/CAC Ratio

**Finding:** Google Ads is the top acquisition channel by volume (28% of customers) but delivers the lowest net LTV after estimated CAC (€12/customer). Word of Mouth (€0 CAC) and the Referral Program (€5 CAC) dramatically outperform it on a per-customer profit basis.

**Recommendation:** Reallocate 15% of Google Ads budget to amplify the Referral Program (better flyers, in-facility QR codes, email prompts). This doesn't reduce total marketing spend — it redirects it to higher-ROI acquisition.

**Estimated impact:** +30 referral customers/year replacing 30 paid-search customers at same volume but +€28 net LTV each → **+€600/year**.

---

## Insight 10 — Weekend Bundle Opportunity Is Untapped

**Finding:** Saturday and Sunday slots fill 25% faster than weekdays, yet there is no dedicated weekend product. Customers who book once on a weekend have a 40% higher probability of becoming Regular customers.

**Recommendation:** Create a **"Weekend Warrior" bundle**: 4 weekend morning slots (valid within 30 days) for **€44** (vs €48–52 individual pricing). Promotes habit, fills shoulder Saturday slots, and provides 30-day revenue certainty.

**Estimated annual impact:** 60 bundles sold → **€900 incremental net revenue** (accounting for slight discount).

---

## ROI Summary

| Initiative | Est. Annual Uplift | Effort | Priority |
|------------|-------------------|--------|----------|
| Full Dynamic Pricing | €2,000 | Medium | 🔴 High |
| Peak Price Floor +€2 | €1,800 | Low | 🔴 High |
| Q1 Seasonal Promo | €1,200 | Low | 🔴 High |
| Monthly Pass Promotion | €1,100 | Low | 🟡 Medium |
| Referral Program | €900 | Low | 🟡 Medium |
| Weekend Bundle | €900 | Low | 🟡 Medium |
| Churn Re-engagement | €800 | Medium | 🟡 Medium |
| Ball Machine Pro Pack | €700 | Medium | 🟢 Low |
| No-Show SMS Reminder | €400 | Low | 🟡 Medium |
| Ad Budget Reallocation | €600 | Low | 🟡 Medium |
| **TOTAL** | **€10,400/yr** | | |

> Current projected annual net revenue (based on H1 run-rate): **~€47,400**  
> With all initiatives implemented: **~€57,800 (+22%)**  
> All initiatives combined have implementation costs well below €2,000/year.

---

*Report generated from 6-month synthetic dataset. All figures are model-based estimates designed for portfolio demonstration purposes.*  
*Author: Milena Petkova | ServeTime Analytics Portfolio Project | 2024*
