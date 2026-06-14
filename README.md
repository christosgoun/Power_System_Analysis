# Power Systems Analysis - Optimal Power Generation Scheduling & Economic Dispatch

An implementation of economic load dispatch and optimal power generation scheduling (Unit Commitment) developed for the **Power Systems Analysis Lab (8th Semester)** at the Department of Electrical and Computer Engineering, Aristotle University of Thessaloniki (AUTh).

The project solves the Unit Commitment (UC) problem for a mixed power system consisting of thermal and hydroelectric units over a 24-hour horizon, optimizing total system profit based on dynamic hourly energy prices.

---

## 📊 Problem Formulation & Methodology

The project uses mathematical programming and mixed-integer linear programming (MILP) to model and solve the scheduling problem.

### 1. Objective Function
- **Maximize Total System Profit**: Calculated as the revenue from selling power to the grid at hourly market prices ($\lambda_t$), minus the operational costs (fuel costs, no-load costs, and start-up/shut-down costs of thermal units).

### 2. Constraints Modeled
- **Power Balance**: Total generation must equal the demand or maximize profit based on system conditions.
- **Unit Technical Limits**: Minimum ($P_{min}$) and maximum ($P_{max}$) power outputs for each unit.
- **Thermal Unit Dynamics**: Minimum up-time ($UT$) and down-time ($DT$) constraints to prevent thermal stress, alongside ramp-up ($RU$) and ramp-down ($RD$) rate limits.
- **Hydroelectric Energy Constraints**: Total water/energy volume targets modeled via minimum ($E_{min}$) and maximum ($E_{max}$) energy production limits across the scheduling horizon.
- **State Logic**: Binary status indicators for commitment ($u$), start-up ($y$), and shut-down ($z$).

---

## 💻 Technical Stack & Tools

- **Modeling Language:** GAMS (General Algebraic Modeling System)
- **Solver:** CPLEX / SBB (Mixed-Integer Linear Programming Solvers)
- **Reporting:** Analytical documentation and verification profiles included in the lab report.

---

## 📂 Repository Structure

```text
├── src/
│   └── Ergasia_ASHE_10638_10786.gms  # GAMS Optimization Source Code
├── doc/
│   └── Εργαστηριακές_Ασκήσεις_1_2_3_ΑΣΗΕ.pdf  # Laboratory Report
└── README.md
