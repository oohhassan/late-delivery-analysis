"""Are the late rates really different between regions, or is it just chance?

A chi-square test compares the late orders we see in each group with the number
we would expect if the group made no difference.
Run from the project folder: python python/region_test.py
Needs: pip install pandas scipy
"""
import pandas as pd
from scipy.stats import chi2_contingency

orders = pd.read_csv("data/orders.csv.zip")
shipped = orders[~orders["is_cancelled"]]

for column in ["region", "shipping_mode"]:
    counts = pd.crosstab(shipped[column], shipped["is_late"])
    chi2, p_value, _, _ = chi2_contingency(counts)
    verdict = "could easily be chance" if p_value > 0.05 else "not chance"
    print(f"{column}: p = {p_value:.4f} ({verdict})")
