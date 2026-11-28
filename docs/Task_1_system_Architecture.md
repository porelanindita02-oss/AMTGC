# Task 1: System Architecture and Design Planning

## Project Title
Adaptive Multi-Junction Traffic Grid Controller (AMTGC)

## 1. Project Overview
The proposed AMTGC system coordinates traffic signals at two interconnected four-way junctions, Junction A and Junction B. It uses finite state machines, programmable timers, pedestrian request management, traffic-density-based green timing and emergency override logic.

## 2. System Architecture
The system is planned with the following modules:
- Junction A controller
- Junction B controller
- Generic timer
- Pedestrian arbiter
- Green-wave coordinator
- Top-level controller
- Emergency override logic

Both junction controllers will use a common clock and reset.

## 3. Traffic Signal Sequence
Each junction will use a Moore finite state machine with these normal phases:
1. North-South Green
2. North-South Yellow
3. All-Red
4. East-West Green
5. East-West Yellow
6. All-Red

## 4. Green-Wave Coordination
The green-wave coordinator will introduce a programmable delay between the beginning of the North-South green phases at Junction A and Junction B. The timing relationship will be verified through simulation.

## 5. Pedestrian Management
A shared round-robin pedestrian arbiter will manage requests from both junctions and aim to prevent starvation.

## 6. Emergency Handling
An emergency override input will have priority over normal operation. Both junctions must enter the All-Red condition within the specified response time and remain there while the emergency signal is active.

## 7. Traffic Density Adaptation
A three-bit traffic-density input will be used to select a green duration within configured minimum and maximum limits. Density will be sampled at the beginning of the green phase.

## 8. Clock and Reset
The proposed architecture uses one common clock domain and a synchronous active-high reset.

## 9. Verification Plan
Simulation will check normal traffic sequences, timer operation, pedestrian fairness, emergency response, green-wave timing, reset behaviour and traffic-density combinations.

## 10. Conclusion
This document describes the proposed architecture and design plan for AMTGC. Detailed RTL implementation and simulation verification will be completed in the subsequent tasks.
