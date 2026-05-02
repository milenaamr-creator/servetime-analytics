"""
ServeTime Analytics - Synthetic Data Generator
Market: Athens, Greece | Period: Jan 1 - Jun 30, 2024
Single automated indoor tennis court facility
"""

import pandas as pd
import numpy as np
from faker import Faker
from datetime import datetime, timedelta, date
import random
import os

fake = Faker('el_GR')
fake_en = Faker('en_US')
np.random.seed(42)
random.seed(42)

OUTPUT_DIR = "data"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# ─────────────────────────────────────────────
# CONFIG / BUSINESS PARAMETERS
# ─────────────────────────────────────────────
START_DATE = date(2024, 1, 1)
END_DATE   = date(2024, 6, 30)
NUM_CUSTOMERS = 310

# Slot structure: court open 06:00–23:00, 1-hour slots = 17 slots/day
SLOTS = [f"{h:02d}:00" for h in range(6, 23)]   # "06:00" … "22:00"

# Base prices per slot (EUR) — Athens mid-market single court
BASE_PRICES = {
    "off_peak":   8,    # Mon–Fri 06–09, 13–16
    "shoulder":  12,    # Mon–Fri 09–13, 16–18 & weekends 06–10
    "peak":      18,    # Mon–Fri 18–22 & weekends 10–20
    "late":       7,    # 22:00 slot any day
}

# Dynamic pricing multiplier range (±20%)
DYN_MIN, DYN_MAX = 0.85, 1.20

ACQUISITION_CHANNELS = ["Google Ads", "Instagram", "Word of Mouth",
                         "Walk-in/Local", "Referral Program", "Facebook Ads"]
CHANNEL_WEIGHTS      = [0.28, 0.22, 0.20, 0.12, 0.10, 0.08]

CUSTOMER_SEGMENTS = ["Casual", "Regular", "Enthusiast", "Pro Trainee"]
# Casual=once or twice, Regular=weekly-ish, Enthusiast=3-4x/week, Pro=daily
SEG_WEIGHTS = [0.35, 0.35, 0.20, 0.10]

PAYMENT_METHODS = ["Credit Card", "Debit Card", "PayPal", "Apple Pay"]
PAY_WEIGHTS     = [0.40, 0.30, 0.18, 0.12]

NO_SHOW_RATE_BY_SEG = {
    "Casual": 0.18, "Regular": 0.07,
    "Enthusiast": 0.04, "Pro Trainee": 0.02
}

CANCELLATION_RATE_BY_SEG = {
    "Casual": 0.12, "Regular": 0.06,
    "Enthusiast": 0.03, "Pro Trainee": 0.01
}

# Monthly demand growth (January baseline = 1.0)
MONTHLY_DEMAND = {1: 1.0, 2: 1.05, 3: 1.18, 4: 1.30, 5: 1.38, 6: 1.42}


# ─────────────────────────────────────────────
# HELPERS
# ─────────────────────────────────────────────
def date_range(start, end):
    for n in range((end - start).days + 1):
        yield start + timedelta(days=n)

def slot_category(slot_str, weekday):
    """weekday: 0=Mon … 6=Sun"""
    h = int(slot_str.split(":")[0])
    if h == 22:
        return "late"
    if weekday < 5:   # weekday
        if h < 9 or (13 <= h < 16):
            return "off_peak"
        elif (9 <= h < 13) or (16 <= h < 18):
            return "shoulder"
        else:
            return "peak"
    else:             # weekend
        if h < 10:
            return "shoulder"
        elif h < 20:
            return "peak"
        else:
            return "shoulder"

def get_price(slot_str, weekday, dynamic_mult=1.0):
    cat = slot_category(slot_str, weekday)
    return round(BASE_PRICES[cat] * dynamic_mult, 2)

def slot_demand_weight(slot_str, weekday):
    """Probability weight for a slot being booked (relative)."""
    h = int(slot_str.split(":")[0])
    cat = slot_category(slot_str, weekday)
    weights = {"off_peak": 0.4, "shoulder": 0.7, "peak": 1.0, "late": 0.25}
    return weights[cat]


# ─────────────────────────────────────────────
# 1. CUSTOMERS
# ─────────────────────────────────────────────
print("Generating customers.csv …")

genders = np.random.choice(["M", "F"], size=NUM_CUSTOMERS, p=[0.58, 0.42])
segments = np.random.choice(CUSTOMER_SEGMENTS, size=NUM_CUSTOMERS, p=SEG_WEIGHTS)
channels = np.random.choice(ACQUISITION_CHANNELS, size=NUM_CUSTOMERS,
                             p=CHANNEL_WEIGHTS)
age_by_seg = {"Casual": (22, 50), "Regular": (25, 45),
              "Enthusiast": (18, 40), "Pro Trainee": (16, 30)}

customers = []
for i in range(NUM_CUSTOMERS):
    seg = segments[i]
    a_lo, a_hi = age_by_seg[seg]
    age = random.randint(a_lo, a_hi)
    reg_date = fake.date_between(start_date=date(2023, 10, 1), end_date=date(2024, 3, 31))
    customers.append({
        "customer_id":        f"C{i+1:04d}",
        "first_name":         fake_en.first_name_male() if genders[i]=="M" else fake_en.first_name_female(),
        "last_name":          fake_en.last_name(),
        "email":              fake_en.email(),
        "phone":              fake.phone_number()[:15],
        "gender":             genders[i],
        "age":                age,
        "city_district":      random.choice(["Glyfada","Kifisia","Marousi","Chalandri",
                                              "Piraeus","Nea Smyrni","Halandri","Vari",
                                              "Alimos","Ilioupoli"]),
        "registration_date":  reg_date,
        "acquisition_channel":channels[i],
        "segment":            seg,
        "membership_type":    np.random.choice(["None","Monthly Pass","10-Session Pack"],
                                                p=[0.55, 0.25, 0.20]),
        "loyalty_points":     random.randint(0, 500),
        "preferred_time":     random.choice(["Morning","Afternoon","Evening"]),
        "newsletter_opt_in":  random.choice([True, False], ),
    })

customers_df = pd.DataFrame(customers)
customers_df.to_csv(f"{OUTPUT_DIR}/customers.csv", index=False)
print(f"  → {len(customers_df)} customers saved.")


# ─────────────────────────────────────────────
# 2. BOOKINGS  (core table)
# ─────────────────────────────────────────────
print("Generating bookings.csv …")

bookings = []
booking_id = 1

for current_date in date_range(START_DATE, END_DATE):
    wd = current_date.weekday()          # 0=Mon
    month_mult = MONTHLY_DEMAND[current_date.month]

    # Weekend bump
    if wd >= 5:
        month_mult *= 1.15

    for slot in SLOTS:
        base_prob = slot_demand_weight(slot, wd) * month_mult * 0.62
        base_prob = min(base_prob, 0.97)   # cap at 97%

        if random.random() > base_prob:
            continue                       # slot not booked

        # Pick customer (weighted by segment booking frequency)
        seg_freq = {"Casual":1, "Regular":4, "Enthusiast":10, "Pro Trainee":15}
        weights_cust = [seg_freq[s] for s in customers_df["segment"]]
        cust = customers_df.sample(1, weights=weights_cust).iloc[0]

        dyn_mult = round(random.uniform(DYN_MIN, DYN_MAX), 3)
        price    = get_price(slot, wd, dyn_mult)

        # Status
        no_show_r    = NO_SHOW_RATE_BY_SEG[cust["segment"]]
        cancel_r     = CANCELLATION_RATE_BY_SEG[cust["segment"]]
        r = random.random()
        if r < cancel_r:
            status = "Cancelled"
        elif r < cancel_r + no_show_r:
            status = "No-Show"
        else:
            status = "Completed"

        # Booking made X hours/days before slot
        lead_hours = int(np.random.exponential(36))  # avg 36h in advance
        lead_hours = max(1, min(lead_hours, 720))
        slot_dt    = datetime.combine(current_date,
                                      datetime.strptime(slot, "%H:%M").time())
        booked_at  = slot_dt - timedelta(hours=lead_hours)

        # Cancellation timestamp
        cancelled_at = None
        if status == "Cancelled":
            cancel_hours_before = random.randint(1, lead_hours)
            cancelled_at = slot_dt - timedelta(hours=cancel_hours_before)

        bookings.append({
            "booking_id":          f"B{booking_id:06d}",
            "customer_id":         cust["customer_id"],
            "booking_date":        booked_at.date(),
            "booking_time":        booked_at.strftime("%H:%M:%S"),
            "session_date":        current_date,
            "session_slot":        slot,
            "session_end_slot":    f"{int(slot[:2])+1:02d}:00",
            "weekday":             current_date.strftime("%A"),
            "slot_category":       slot_category(slot, wd),
            "status":              status,
            "base_price_eur":      get_price(slot, wd, 1.0),
            "dynamic_multiplier":  dyn_mult,
            "final_price_eur":     price if status != "Cancelled" else 0.0,
            "refund_issued":       True if status == "Cancelled" and cancel_hours_before > 6 else False,
            "lead_time_hours":     lead_hours,
            "cancelled_at":        cancelled_at,
            "acquisition_channel": cust["acquisition_channel"],
            "customer_segment":    cust["segment"],
            "membership_type":     cust["membership_type"],
            "is_repeat_customer":  None,   # filled below
            "booking_source":      random.choice(["Web", "Mobile App", "Web"], ),
        })
        booking_id += 1

bookings_df = pd.DataFrame(bookings)

# Flag repeat customers
first_booking = bookings_df.groupby("customer_id")["session_date"].min()
bookings_df["is_repeat_customer"] = bookings_df.apply(
    lambda r: r["session_date"] > first_booking[r["customer_id"]], axis=1)

bookings_df.to_csv(f"{OUTPUT_DIR}/bookings.csv", index=False)
print(f"  → {len(bookings_df)} bookings saved.")


# ─────────────────────────────────────────────
# 3. PAYMENTS
# ─────────────────────────────────────────────
print("Generating payments.csv …")

completed = bookings_df[bookings_df["status"].isin(["Completed","No-Show"])].copy()

payments = []
for _, b in completed.iterrows():
    method   = np.random.choice(PAYMENT_METHODS, p=PAY_WEIGHTS)
    fee_pct  = {"Credit Card":0.025,"Debit Card":0.015,"PayPal":0.029,"Apple Pay":0.018}
    amount   = b["final_price_eur"]
    fee      = round(amount * fee_pct[method], 3)

    # Rare partial refund for no-shows
    refund = 0.0
    if b["status"] == "No-Show" and random.random() < 0.10:
        refund = round(amount * 0.5, 2)

    paid_at = datetime.combine(b["booking_date"],
                                datetime.strptime(b["booking_time"], "%H:%M:%S").time())

    payments.append({
        "payment_id":       f"P{len(payments)+1:06d}",
        "booking_id":       b["booking_id"],
        "customer_id":      b["customer_id"],
        "payment_date":     paid_at.date(),
        "payment_time":     paid_at.strftime("%H:%M:%S"),
        "amount_eur":       amount,
        "payment_method":   method,
        "transaction_fee_eur": fee,
        "net_revenue_eur":  round(amount - fee, 3),
        "refund_amount_eur":refund,
        "currency":         "EUR",
        "payment_status":   "Succeeded",
        "stripe_charge_id": f"ch_{''.join(random.choices('abcdefghijklmnopqrstuvwxyz0123456789', k=24))}",
        "membership_discount_applied": b["membership_type"] != "None",
        "discount_pct":     0.10 if b["membership_type"] != "None" else 0.0,
    })

payments_df = pd.DataFrame(payments)
payments_df.to_csv(f"{OUTPUT_DIR}/payments.csv", index=False)
print(f"  → {len(payments_df)} payments saved.")


# ─────────────────────────────────────────────
# 4. USAGE LOGS  (IoT door + sensor events)
# ─────────────────────────────────────────────
print("Generating usage_logs.csv …")

usage_logs = []
log_id = 1

for _, b in bookings_df[bookings_df["status"] == "Completed"].iterrows():
    slot_dt = datetime.combine(b["session_date"],
                                datetime.strptime(b["session_slot"], "%H:%M").time())

    # Door open: 0–8 min after slot start
    door_open  = slot_dt + timedelta(minutes=random.randint(0, 8))
    # Session duration: 45–68 min (people sometimes leave early or overrun slightly)
    duration_m = random.randint(45, 68)
    door_close = door_open + timedelta(minutes=duration_m)

    # Access code generated X min before session
    code_gen   = slot_dt - timedelta(minutes=random.randint(5, 60))

    # Rare access failures
    access_fail = random.random() < 0.02

    usage_logs.append({
        "log_id":                 f"L{log_id:06d}",
        "booking_id":             b["booking_id"],
        "customer_id":            b["customer_id"],
        "session_date":           b["session_date"],
        "scheduled_slot":         b["session_slot"],
        "door_open_time":         door_open.strftime("%H:%M:%S"),
        "door_close_time":        door_close.strftime("%H:%M:%S"),
        "actual_duration_min":    duration_m,
        "entry_delay_min":        (door_open - slot_dt).seconds // 60,
        "access_code_generated_at": code_gen.strftime("%Y-%m-%d %H:%M:%S"),
        "access_method":          random.choice(["PIN Code","QR Code","PIN Code"]),
        "access_failure_flag":    access_fail,
        "lights_on_duration_min": duration_m + random.randint(0, 5),
        "ball_machine_used":      random.random() < 0.75,
        "ball_machine_minutes":   random.randint(20, 55) if random.random()<0.75 else 0,
        "court_temp_celsius":     round(random.uniform(18, 26), 1),
        "facility_issue_reported": random.random() < 0.03,
        "issue_type":             random.choice(["None","Net tension","Ball machine jam",
                                                  "Lighting flicker","Door sensor"]) if random.random()<0.03 else "None",
        "customer_segment":       b["customer_segment"],
        "slot_category":          b["slot_category"],
    })
    log_id += 1

usage_df = pd.DataFrame(usage_logs)
usage_df.to_csv(f"{OUTPUT_DIR}/usage_logs.csv", index=False)
print(f"  → {len(usage_df)} usage log entries saved.")


# ─────────────────────────────────────────────
# SUMMARY
# ─────────────────────────────────────────────
print("\n" + "="*55)
print("  DATASET SUMMARY — ServeTime Analytics")
print("="*55)
print(f"  Period          : {START_DATE} → {END_DATE}")
print(f"  Customers       : {len(customers_df):,}")
print(f"  Total Bookings  : {len(bookings_df):,}")
print(f"    • Completed   : {(bookings_df.status=='Completed').sum():,}")
print(f"    • No-Shows    : {(bookings_df.status=='No-Show').sum():,}")
print(f"    • Cancelled   : {(bookings_df.status=='Cancelled').sum():,}")
print(f"  Payments        : {len(payments_df):,}")
print(f"  Usage Logs      : {len(usage_df):,}")
total_rev = payments_df["net_revenue_eur"].sum()
print(f"\n  Gross Revenue   : €{payments_df['amount_eur'].sum():,.2f}")
print(f"  Net Revenue     : €{total_rev:,.2f}")
avg_daily = total_rev / 181
print(f"  Avg Daily Net   : €{avg_daily:,.2f}")
print(f"\n  Files saved to  : {OUTPUT_DIR}/")
print("="*55)
