import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

# Load
df = pd.read_csv("EV_Cleaned_Data.csv")

# Clean
for c in ["Brand","Model","RapidCharge","PowerTrain","PlugType","BodyStyle","Segment","Energy_Rating"]:
    df[c] = df[c].astype(str).str.strip()
df["FastCharge_KmH"] = pd.to_numeric(df["FastCharge_KmH"], errors="coerce")

# KPIs
print("Rows:", len(df))
print("Brands:", df["Brand"].nunique())
print("Average price (€):", round(df["PriceEuro"].mean(),2))
print("Average range (km):", round(df["Range_Km"].mean(),2))
print("Average efficiency (Wh/km):", round(df["Efficiency_WhKm"].mean(),2))
print("Rapid charging %:", round((df["RapidCharge"].eq("Yes").mean()*100),2))

# Top models
print("\nTop 10 range:")
print(df.nlargest(10, "Range_Km")[["Brand","Model","Range_Km","PriceEuro"]])

print("\nTop 10 efficient:")
print(df.nsmallest(10, "Efficiency_WhKm")[["Brand","Model","Efficiency_WhKm","Range_Km"]])

# Brand summary
brand = df.groupby("Brand").agg(
    Models=("Model","count"),
    Avg_Price=("PriceEuro","mean"),
    Avg_Range=("Range_Km","mean"),
    Avg_Efficiency=("Efficiency_WhKm","mean")
).sort_values("Models", ascending=False)
print("\nBrand summary:")
print(brand.head(10).round(2))

# Correlation
numeric = df[["AccelSec","TopSpeed_KmH","Range_Km","Efficiency_WhKm","PriceEuro","Price_Per_Range"]]
print("\nCorrelation matrix:")
print(numeric.corr().round(2))

# Charts
brand.head(10)["Models"].sort_values().plot(kind="barh", title="Top 10 Brands by Number of EV Models")
plt.xlabel("Models")
plt.tight_layout()
plt.savefig("01_brand_model_count.png", dpi=160)
plt.close()

plt.scatter(df["Range_Km"], df["PriceEuro"], alpha=0.75)
plt.title("EV Price vs Driving Range")
plt.xlabel("Range (km)")
plt.ylabel("Price (€)")
plt.tight_layout()
plt.savefig("02_price_vs_range.png", dpi=160)
plt.close()

df.groupby("Energy_Rating")["Efficiency_WhKm"].mean().sort_values().plot(kind="bar", title="Average Efficiency by Energy Rating")
plt.xlabel("Energy Rating")
plt.ylabel("Average Wh/km")
plt.tight_layout()
plt.savefig("03_efficiency_by_rating.png", dpi=160)
plt.close()

df["PowerTrain"].value_counts().plot(kind="pie", autopct="%1.0f%%", title="EVs by Powertrain")
plt.ylabel("")
plt.tight_layout()
plt.savefig("04_powertrain_mix.png", dpi=160)
plt.close()

print("\nAnalysis complete. Four PNG charts were generated.")
