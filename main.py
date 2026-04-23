import pandas as pd
import matplotlib.pyplot as plt
from sqlalchemy import create_engine

# подключение
engine = create_engine("postgresql+psycopg2://postgres:Fonfax@127.0.0.1:5432/card_fraud_analytics")

query = """
SELECT
    t.transaction_id,
    t.transaction_date,
    t.amount,
    t.status,
    t.is_fraud,
    t.cashback_amount,
    m.category,
    m.city AS merchant_city
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
ORDER BY t.transaction_date;
"""

df = pd.read_sql(query, engine)

# обработка
df["transaction_date"] = pd.to_datetime(df["transaction_date"])
df["amount"] = pd.to_numeric(df["amount"], errors="coerce")
df["cashback_amount"] = pd.to_numeric(df["cashback_amount"], errors="coerce")

df = df.dropna()
df = df.set_index("transaction_date")

# аналитика
daily_amount = df["amount"].resample("D").sum()
rolling_mean_7 = daily_amount.rolling(7).mean()

daily_cashback = df["cashback_amount"].resample("D").sum()
cashback_trend = daily_cashback.rolling(7).mean()

top_categories = df.groupby("category")["amount"].sum()
status_counts = df["status"].value_counts()

# линия для scatter (без точек)
scatter_line = df.groupby("amount")["cashback_amount"].mean().sort_index()

# окно
fig, axes = plt.subplots(3, 2, figsize=(14, 12))

# 1. LINE (Transactions)
axes[0, 0].plot(daily_amount.index, daily_amount.values, label="Daily Amount")
axes[0, 0].plot(rolling_mean_7.index, rolling_mean_7.values, label="Trend (7 days)")
axes[0, 0].set_title("Line Chart: Daily Transactions")
axes[0, 0].legend()
axes[0, 0].grid(True)

# 2. BAR (Categories)
axes[0, 1].bar(top_categories.index, top_categories.values)
axes[0, 1].set_title("Bar Chart: Categories")

# 3. PIE (Status)
axes[1, 0].pie(status_counts.values, labels=status_counts.index, autopct="%1.1f%%")
axes[1, 0].set_title("Pie Chart: Status")

# 4. SCATTER + LINE
axes[1, 1].scatter(df["amount"], df["cashback_amount"], alpha=0.4, label="Points")
axes[1, 1].plot(scatter_line.index, scatter_line.values, label="Trend line")
axes[1, 1].set_title("Scatter + Line: Amount vs Cashback")
axes[1, 1].set_xlabel("Amount")
axes[1, 1].set_ylabel("Cashback")
axes[1, 1].legend()

# 5. AREA CHART (Cashback вместо второго line)
axes[2, 0].fill_between(daily_cashback.index, daily_cashback.values, alpha=0.4, label="Daily Cashback")
axes[2, 0].plot(cashback_trend.index, cashback_trend.values, label="Trend (7 days)")
axes[2, 0].set_title("Area Chart: Cashback Trend")
axes[2, 0].set_xlabel("Date")
axes[2, 0].set_ylabel("Cashback")
axes[2, 0].legend()
axes[2, 0].grid(True)

# удаляем лишний
fig.delaxes(axes[2, 1])

plt.tight_layout()
plt.savefig("dashboard.png")
plt.show()