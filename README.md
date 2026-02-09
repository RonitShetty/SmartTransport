# 🚍 SmartCity Transport Management & Analytics System

![Snowflake](https://img.shields.io/badge/Snowflake-Data_Warehouse-blue?style=for-the-badge&logo=snowflake)
![Streamlit](https://img.shields.io/badge/Streamlit-Dashboard-ff4b4b?style=for-the-badge&logo=streamlit)
![Python](https://img.shields.io/badge/Python-3.9+-yellow?style=for-the-badge&logo=python)
![SQL](https://img.shields.io/badge/SQL-Advanced-orange?style=for-the-badge)

> **A centralized, cloud-native solution for managing city transport operations, optimizing routes, and analyzing passenger flow.**

---

## 📖 Project Overview
Modern cities suffer from fragmented transport data, leading to inefficient routes and lost revenue. This project solves that by implementing a **Centralized Data Warehouse** in Snowflake.

It ingests operational data (buses, schedules, ticketing) and transforms it into actionable insights via a **Streamlit Frontend Application**.

### **Key Features**
* **Normalized Architecture (3NF):** robust schema design avoiding redundancy.
* **Automated Data Pipelines:** Stored procedures to handle ticket transactions and safe inserts.
* **Advanced Analytics:** Window functions and CTEs to rank driver performance and route profitability.
* **Role-Based Access Control (RBAC):** Security schemas creating distinct read-only and admin roles.
* **Interactive Dashboard:** A Python-based UI for real-time traffic and revenue monitoring.

---

## 🏗️ Architecture

```mermaid
graph LR
    A[User/App] -->|Streamlit Interface| B(Python Backend);
    B -->|Secure Connection| C{Snowflake Data Warehouse};
    C -->|DDL/DML| D[Transport Schema];
    C -->|Aggregations| E[Analytics Schema];
    E -->|Visuals| A;

```

---

## 📊 Database Schema

The system is built on three logical schemas:

1. **`TRANSPORT` (Operations):**
* `ROUTES`, `BUSES`, `DRIVERS`: Core entity tables.
* `SCHEDULES`, `TICKETS`: Transactional tables linking entities.


2. **`ANALYTICS` (Reporting):**
* `DRIVER_PERFORMANCE`: KPIs for driver bonuses.
* `ROUTE_STATISTICS`: Pre-aggregated data for fast dashboard loading.


3. **`SECURITY` (Audit):**
* `AUDIT_LOG`: Tracks all data modifications for compliance.

**ER DIAGRAM**
<img width="1212" height="1275" alt="image" src="https://github.com/user-attachments/assets/3fa4cc67-f577-41a8-8138-b46064e5b85e" />
Created using Graphviz
---

## 🚀 Getting Started

### Prerequisites

* Python 3.8+
* A Snowflake Account (Trial or Standard)

### Installation

1. **Clone the Repository**
```bash
git clone [https://github.com/YOUR_USERNAME/SmartCity-Transport-System.git](https://github.com/YOUR_USERNAME/SmartCity-Transport-System.git)
cd SmartCity-Transport-System

```


2. **Install Dependencies**
```bash
pip install -r requirements.txt

```


3. **Configure Secrets**
Create a `.streamlit/secrets.toml` file to store your credentials securely:
```toml
[snowflake]
user = "YOUR_USER"
password = "YOUR_PASSWORD"
account = "YOUR_ACCOUNT_ID"
warehouse = "COMPUTE_WH"
database = "SMART_TRANSPORTATION_SYSTEM"
schema = "ANALYTICS"

```


4. **Run the Dashboard**
```bash
streamlit run app.py

```



---

## 📂 Project Structure

```text
├── DDL/               # Database setup & Table creation
├── DML/               # Data generation & Seeding scripts
├── Procedures/        # Stored Procedures & Automation
├── Analytics/         # Advanced SQL Queries for Reporting
├── Security/         # Roles defined for access control
├── app.py                # Main Streamlit Application
├── requirements.txt      # Python dependencies
└── README.md             # Project Documentation

```

---

## 📈 Dashboard Previews

| Executive Overview | Route Analysis |
| --- | --- |
| *Real-time KPI tracking for revenue and active fleets.* | *Deep-dive into specific route efficiency and load factors.* |

---

## 🛡️ Security & Roles

* **`TRANS_ADMIN`**: Full access to all tables and procedures.
* **`TRANS_ANALYST`**: Read-only access to `ANALYTICS` views.
* **`TRANS_OPERATOR`**: Permission to `INSERT` tickets but restricted from `DELETE`.

---

## 🤝 Contact

Created by **[Ronit Shetty]**

```

```
