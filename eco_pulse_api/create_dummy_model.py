import pickle
import numpy as np
from sklearn.linear_model import LinearRegression

# Dummy training data
# Features: AC_hours, Fridge_usage, Fan_usage, Solar_generation
X = np.array([
    [5, 24, 10, 0],
    [2, 24, 5, 10],
    [8, 24, 15, 0],
    [0, 24, 4, 15],
    [10, 24, 12, 5]
])

# Labels: Units_consumed
y = np.array([12.5, 5.0, 18.0, 2.0, 15.0])

model = LinearRegression()
model.fit(X, y)

with open('energy_model.pkl', 'wb') as f:
    pickle.dump(model, f)

print("Dummy energy_model.pkl created.")
