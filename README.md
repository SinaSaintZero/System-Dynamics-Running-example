📊 System Dynamics Running Example
This repository contains a simple yet realistic System Dynamics simulation model built in R. It demonstrates how to transform event log data into dynamic system behavior using differential equations. The model is part of a broader module (SDSE) developed by Dr. Sina Namaki-Araghi.
🔍 Overview
The simulation captures the flow of entities through a system with fluctuating arrivals, departures, and resource utilization. It uses synthetic data to mimic real-world production dynamics and visualizes key state variables over time.

🧠 Features
Simulates arrivals and departures with sinusoidal and noisy patterns

Models resource utilization and queue levels

Aggregates data into time bins for analysis

Defines system dynamics using ODEs via deSolve

Visualizes WIP, Finished items, System cost, and Queue level

📦 Required Libraries
Make sure to install the following R packages before running the code:
install.packages(c("dplyr", "tidyr", "deSolve", "ggplot2"))

🚀 How to Run
Clone the repository

Open the R script

Run the entire file to:

Generate synthetic event log data

Build and solve the system dynamics model

Visualize the results

📈 Output
The simulation produces a time series plot showing:

WIP (Work-In-Progress)

Finished items

System cost (based on busy time)

Queue level

Each variable evolves over time based on interpolated input functions and system dynamics.

🧪 Model Logic
The system dynamics are defined by:

Arrivals increase WIP

Departures decrease WIP and increase Finished

Busy time contributes to cost

Queue level reflects congestion

WIP is constrained to remain non-negative to ensure realism.

📬 Contact
For questions or collaboration, feel free to reach out to sina.namakiaraghi@uttop.fr  .
