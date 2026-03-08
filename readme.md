# AutoStock Pro (AI Inventory Management)

AutoStock Pro is an AI-powered restaurant operations platform that integrates inventory tracking, sales analytics, workforce management, and predictive forecasting into a single system.

This project was built as a hackathon submission to demonstrate the integration of modern web, mobile, and AI technologies.

---

# Project Overview

AutoStock Pro provides a full-stack solution for restaurants and food businesses to manage inventory efficiently, reduce waste, and predict future demand.

The repository contains three main components:

1. Frontend Dashboard (`supply_chain_frontend/`)
   A responsive web dashboard built with React and Vite used by administrators and managers to monitor inventory, sales trends, and operational insights.

2. Backend Services (`supply_chain_backend/`)
   A Django REST API responsible for business logic, data management, AI analytics, authentication, and integrations.

3. Mobile Application (`Inventory-Management-App/`)
   A cross-platform Flutter application used by staff for stock entry, QR scanning, and inventory audits.

---

# Technology Stack

## Backend (`supply_chain_backend/`)

Framework
Django
Django REST Framework

Database
SQLite (default for development)

AI and Analytics
Google Generative AI (Gemini)
pandas
scipy
statsmodels (SARIMAX forecasting)

Authentication
JWT
Firebase Admin

---

## Web Frontend (`supply_chain_frontend/`)

Core Technologies
React 18
Vite

UI and Styling
Tailwind CSS
Shadcn UI
HeroUI
Chakra UI
Framer Motion

Data Visualization and Utilities
recharts
react-beautiful-dnd
date-fns

---

## Mobile App (`Inventory-Management-App/`)

Framework
Flutter
Dart

Supported Platforms
Android
iOS
Web
Desktop

---

# Key Features

## POS Integration

The system integrates with the restaurant's Point of Sale (POS) system to track sales in real time. Each menu item is mapped to the ingredients required to prepare it. When an order is placed, the corresponding ingredient quantities are automatically deducted from inventory.

---

## QR-Based Inventory Tracking

Inventory items are registered using QR codes. When new stock arrives, employees scan the QR code to add the item into the system and assign it to a specific storage location such as freezer, kitchen, or storage.

---

## Real-Time Inventory Monitoring

Inventory levels are continuously updated based on POS transactions and QR scans. Managers can monitor current stock levels through a live dashboard and receive alerts when items fall below predefined thresholds.

---

## Automated Stock Replenishment

When kitchen inventory becomes low, the platform notifies staff to replenish ingredients from storage or freezer stock. This helps maintain smooth kitchen operations without interruptions.

---

## AI Sales Forecasting

The system uses a SARIMAX time-series forecasting model to analyze historical sales data and predict future demand for menu items. Managers can generate forecasts for customizable time ranges.

---

## Smart Order Quantity Prediction

Using predicted demand, ingredient consumption patterns, and current stock levels, the system calculates optimal order quantities. This helps avoid both overstocking and ingredient shortages.

---

## AI Assistant

An AI assistant powered by Retrieval-Augmented Generation (RAG) enables managers to query operational data using natural language. The assistant can provide insights about inventory levels, predicted demand, and operational metrics.

---

## Dynamic Employee Scheduling

Managers can create staff schedules while employees submit their availability. The system balances workloads and automatically optimizes shift allocations.

---

## Preventive Equipment Maintenance

AutoStock Pro tracks kitchen equipment status and alerts managers about potential maintenance needs. This helps reduce operational downtime and prevent unexpected equipment failures.

---

# Getting Started

## Prerequisites

Node.js and npm or yarn
Python 3.10 or higher
Flutter SDK

---

# Backend Setup

```
cd supply_chain_backend

# create virtual environment (optional)
python -m venv venv

# activate environment
source venv/bin/activate
# Windows
venv\Scripts\activate

# install dependencies
pip install -r requirements.txt

# run database migrations
python manage.py migrate

# start backend server
python manage.py runserver
```

---

# Frontend Setup

```
cd supply_chain_frontend

# install dependencies
npm install

# run development server
npm run dev
```

The frontend will run at

```
http://localhost:5173
```

---

# Mobile App Setup

```
cd Inventory-Management-App

# install flutter dependencies
flutter pub get

# run the application
flutter run
```

---

# Repository Structure

```
AutoStock-Pro
│
├── supply_chain_backend
│   └── Django REST API backend
│
├── supply_chain_frontend
│   └── React dashboard
│
└── Inventory-Management-App
    └── Flutter mobile application
```

---

# Contributing

Contributions are welcome. Please open an issue or submit a pull request for improvements or suggestions.

---

# License

This project is licensed under the MIT License.

---