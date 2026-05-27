from flask import Flask, request, jsonify
from flask_cors import CORS
import pickle
import numpy as np

app = Flask(__name__)
CORS(app)

# Load the trained model
try:
    with open('energy_model.pkl', 'rb') as f:
        model = pickle.load(f)
except FileNotFoundError:
    model = None
    print("Warning: energy_model.pkl not found. Please train/provide the model.")

def get_prediction(data):
    if model is None:
        return 0.0
    
    # Extract features in the correct order: AC_hours, Fridge_usage, Fan_usage, Solar_generation
    ac_hours = data.get('AC_hours', 0.0)
    fridge_usage = data.get('Fridge_usage', 0.0)
    fan_usage = data.get('Fan_usage', 0.0)
    solar_generation = data.get('Solar_generation', 0.0)
    
    features = np.array([[ac_hours, fridge_usage, fan_usage, solar_generation]])
    prediction = model.predict(features)[0]
    return float(prediction)

@app.route('/predict', methods=['POST'])
def predict():
    """
    Takes JSON input with AC_hours, Fridge_usage, Fan_usage, Solar_generation 
    and returns predicted Units_consumed.
    """
    data = request.get_json()
    if not data:
        return jsonify({'error': 'No input data provided'}), 400
    
    predicted_units = get_prediction(data)
    
    return jsonify({
        'predicted_Units_consumed': predicted_units
    })

@app.route('/leak', methods=['POST'])
def leak():
    """
    Checks abnormal usage by comparing input Units_consumed with model prediction 
    and returns whether a leak is detected.
    """
    data = request.get_json()
    if not data:
        return jsonify({'error': 'No input data provided'}), 400
    
    actual_units = data.get('Units_consumed')
    if actual_units is None:
        return jsonify({'error': 'Units_consumed is required for leak detection'}), 400
    
    actual_units = float(actual_units)
    predicted_units = get_prediction(data)
    
    # Leak detection logic: If actual consumption is 20% higher than predicted AND difference > 2 units
    is_leak = actual_units > (predicted_units * 1.2) and (actual_units - predicted_units) > 2.0
    
    return jsonify({
        'actual_Units_consumed': actual_units,
        'predicted_Units_consumed': predicted_units,
        'leak_detected': is_leak
    })

@app.route('/coach', methods=['POST'])
def coach():
    """
    Gives a recommendation message based on predicted usage.
    """
    data = request.get_json()
    if not data:
        return jsonify({'error': 'No input data provided'}), 400
    
    ac_hours = data.get('AC_hours', 0.0)
    solar_generation = data.get('Solar_generation', 0.0)
    predicted_units = get_prediction(data)
    
    recommendations = []
    
    if ac_hours > 8:
        recommendations.append("Your AC usage is quite high. Try raising the temperature by 1-2 degrees or use a fan to reduce consumption.")
    
    if solar_generation < 2.0 and predicted_units > 10.0:
        recommendations.append("Consider shifting heavy appliance tasks (like laundry or dishwasher) to nighttime/off-peak hours for savings.")
    
    if not recommendations:
        recommendations.append("Your energy usage is well balanced. Keep it up!")
        
    return jsonify({
        'predicted_Units_consumed': predicted_units,
        'recommendation': " ".join(recommendations)
    })

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
