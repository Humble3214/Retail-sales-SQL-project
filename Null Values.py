import pandas as pd
import numpy as np

df = pd.read_csv('Sales_transactions_2022_2025.csv')
print(df.isnull().sum())


