# Intelligent Global MPPT for Solar PV Systems Under Partial Shading

## Project Overview

This project focuses on the modelling, simulation, optimization, and performance evaluation of a photovoltaic (PV) energy conversion system operating under partial shading conditions.

The primary objective is to develop an intelligent Global Maximum Power Point Tracking (GMPPT) controller using Particle Swarm Optimization (PSO), and evaluate its performance against conventional MPPT techniques.

The project will investigate adaptive and hybrid optimization strategies under static and dynamic partial shading conditions.

## System Specifications

| Parameter               | Specification                                            |
| ----------------------- | -------------------------------------------------------- |
| Reference PV Module     | Canadian Solar CS6P-250P                                 |
| Module Rating           | 250 W                                                    |
| Array Configuration     | 2S2P                                                     |
| Total Rated Power       | 1 kW                                                     |
| Converter Architectures | Boost and Buck-Boost                                     |
| Baseline MPPT           | Perturb & Observe, Incremental Conductance, Standard PSO |
| Proposed MPPT           | Adaptive PSO and Hybrid PSO-P&O                          |
| Simulation Environment  | MATLAB and Simulink                                      |
| Validation              | Simulation-based                                         |

## Project Objectives

1. Develop and validate a mathematical PV module model.
2. Construct a series-parallel PV array with bypass diode protection.
3. Investigate the effect of partial shading on PV characteristics.
4. Design and simulate boost and buck-boost converters.
5. Implement PSO-based global maximum power point tracking.
6. Investigate adaptive and hybrid MPPT strategies.
7. Benchmark controller performance under changing environmental conditions.

## Repository Structure

- `01_PV_Model/` — PV module and array modelling.
- `02_Converter/` — DC-DC converter modelling and design.
- `03_MPPT/` — MPPT algorithms.
- `04_Test_Scenarios/` — Irradiance and temperature scenarios.
- `05_Results/` — Simulation data, plots and benchmarks.
- `06_Documentation/` — Technical documentation and references.
- `07_Utilities/` — Shared utility functions.
- `08_Archive/` — Superseded models and experiments.

## Development Roadmap

- Phase 1: PV module and array modelling.
- Phase 2: Converter design and validation.
- Phase 3: PSO-based GMPPT development.
- Phase 4: Comparative benchmarking and documentation.

## Reproducibility

All experiments will document their input parameters, environmental conditions, controller settings, and simulation configuration.

## Project Status

Under development.

## Disclaimer

This project is a simulation-based engineering study. Simulation results do not constitute hardware validation or product certification.
