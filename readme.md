# AutoStock Pro (AI Inventory Management)

Welcome to **AutoStock Pro**, an AI-powered restaurant operations platform that integrates inventory tracking, sales analytics, workforce management, and predictive forecasting into a single system. This project was built for a hackathon submission to demonstrate the integration of modern web, mobile, and AI technologies.

## 🚀 Project Overview

AutoStock Pro provides a full-stack solution for restaurants and businesses to manage their inventory efficiently, reducing waste and predicting future demands.

The project is divided into three main components:
1. **Frontend Dashboard (`supply_chain_frontend/`)**: A sleek, responsive web application built with React and Vite for administrators and managers.
2. **Backend Services (`supply_chain_backend/`)**: A robust Django REST API powering the data infrastructure, integrating AI insights, and securely managing users and inventory.
3. **Mobile App (`Inventory-Management-App/`)**: A cross-platform Flutter mobile application allowing on-the-go stock tracking and auditing via QR scans.

---

## 🛠️ Technology Stack

### Backend (`supply_chain_backend/`)
- **Framework:** Django & Django REST Framework
- **Database:** SQLite (Default for development)
- **AI & Analytics:** Google Generative AI (Gemini), `pandas`, `scipy`, `statsmodels` (SARIMAX)
- **Authentication:** JWT, Firebase Admin

### Web Frontend (`supply_chain_frontend/`)
- **Core:** React 18, Vite
- **Styling & UI:** Tailwind CSS, Shadcn UI, HeroUI, Chakra UI, Framer Motion
- **Data Visualization & Utils:** `recharts`, `react-beautiful-dnd`, `date-fns`

### Mobile App (`Inventory-Management-App/`)
- **Framework:** Flutter / Dart
- **Target:** Android, iOS, Web, and Desktop

---

## ✨ Key Features

- **POS Integration**: The system connects with the restaurant’s Point of Sale (POS) system to track sales in real time. Each menu item is mapped to its required ingredients, allowing the platform to automatically deduct ingredient quantities from inventory whenever an order is placed.
- **QR-Based Inventory Tracking**: Inventory items are registered and tracked using QR codes. When new stock arrives, employees scan the QR code to add the item to the database and assign it to a storage location such as freezer, kitchen, or storage area.
- **Real-Time Inventory Monitoring**: AutoStock Pro continuously updates inventory levels based on POS transactions and QR scans. Managers can view current stock levels through a live dashboard and receive alerts when ingredients fall below predefined thresholds.
- **Automated Stock Replenishment**: When kitchen inventory becomes low, the system notifies staff to replenish ingredients from storage or freezer stock. This ensures that cooking stations maintain optimal ingredient levels during operations.
- **AI Sales Forecasting**: The platform uses a SARIMAX time-series forecasting model to analyze historical sales data and predict future demand for menu items. Managers can generate forecasts for customizable time ranges.
- **Smart Order Quantity Prediction**: Based on predicted demand, ingredient usage, and current inventory levels, the system calculates optimal order quantities to prevent overstocking and stock shortages.
- **AI Assistant**: An AI assistant powered by Retrieval-Augmented Generation (RAG) allows managers to query operational data using natural language, providing insights about inventory levels, predicted demand, and operational metrics.
- **Dynamic Employee Scheduling**: Managers can create staff schedules while employees submit their availability. The system automatically balances workloads and optimizes shift allocation.
- **Preventive Equipment Maintenance**: AutoStock Pro monitors kitchen equipment status and alerts managers to potential maintenance needs, helping reduce downtime and unexpected equipment failures.

---

## 🏃 Getting Started

### Prerequisites
- [Node.js](https://nodejs.org/) & npm/yarn
- [Python 3.10+](https://www.python.org/)
- [Flutter SDK](https://docs.flutter.dev/get-started/install)

### 1. Setting Up the Backend
```bash
cd supply_chain_backend
# Activate virtual environment (if using one)
# python -m venv venv
# source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Run migrations
python manage.py migrate

# Start the development server
python manage.py runserver
```

### 2. Setting Up the Frontend
```bash
cd supply_chain_frontend

# Install node modules
npm install

# Start the development server
npm run dev
```
The frontend will be available at `http://localhost:5173`.

### 3. Setting Up the Mobile App
```bash
cd Inventory-Management-App

# Fetch dependencies
flutter pub get

# Run the app on a connected device or emulator
flutter run
```

---

## 🤝 Contributing
Feel free to open issues or submit pull requests if you have suggestions for improvements!

## 📜 License
This project is licensed under the MIT License.