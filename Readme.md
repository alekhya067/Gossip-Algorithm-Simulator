# Project 2 : Gossip 
# Team Members 
Alekhya Naravajhula - 74059907
Lohitha Rani Chintalapati - 54655114

# Problem Statement

**Gossip algorithms** are essential in distributed systems, functioning effectively for both group communication and aggregate computation. This project centers on implementing these algorithms within a simulation framework using Pony, a programming language that leverages an actor model for asynchronous interactions. The specific type of Gossip being explored in this project is termed Asynchronous Gossip.

### Gossip Algorithm for Information Dissemination
The Gossip algorithm consists of several crucial phases:

1. **Initialization**: A participant, or actor, receives a rumor (fact) from the main process to start the communication.

2. **Propagation Phase**: Each actor, after receiving the rumor, randomly selects a neighboring actor to share the rumor with.

3. **Termination Condition**: Each actor tracks how many times it has received the rumor. The process stops when an actor has heard the rumor 10 times (this limit is flexible and can be modified as needed).

## Project Goal

The main objective of this project is to explore the **convergence behavior** of the Gossip algorithm across different network topologies. By simulating this algorithm using Pony's asynchronous actor model, we aim to:

- Evaluate how effectively information spreads through various network structures.
- Investigate the influence of different topologies on the speed and reliability of convergence.
- Conduct a comparative analysis of convergence times to deepen our understanding of the underlying dynamics in distributed communication.

## Project Overview
This project investigates two advanced algorithms—Gossip and Push-Sum—leveraging the asynchronous actor model offered by Pony. Our primary goal is to examine the convergence behavior of these algorithms across different network topologies, offering insights into their efficiency and practicality in real-world scenarios.

### What are Gossip and Push-Sum?
- **Gossip Algorithms**: These algorithms facilitate decentralized communication, allowing each participant to randomly share information with others. This method mirrors social dynamics, where information propagates naturally throughout networks.
  
- **Push-Sum Algorithms**: Primarily designed for distributed summation, this algorithm enables actors to calculate an average by exchanging their state values. A distinguishing characteristic is that it is the ratio of the sum to the weight that converges, rather than the individual sums themselves.

### Network Topologies Explored
The topology of the network significantly impacts the dissemination speed of the gossip protocols. We implemented several topologies for comparative analysis:
- **Full Network**: Every actor can communicate directly with all others. This topology is the fastest but also the least realistic for larger networks.

- **3D Grid**: Actors are organized in a three-dimensional structure, where each actor can only talk to its adjacent neighbors in the grid.

- **Line**: Actors are arranged in a linear fashion, with each actor communicating with only two neighbors (except the endpoints).

- **Imperfect 3D Grid**: This topology combines grid neighbors with a random selection of an additional actor, allowing for increased flexibility in communication.

## Largest Network Sizes Achieved
### Gossip Algorithm
- Maximum Network Size: **10,000** for topology: **Full Network**, Convergence Time:**11.3426 sec** 
- Maximum Network Size: **1,50,000** for topology: **3D Grid**, Convergence Time:**5.31565 sec**
- Maximum Network Size: **2,00,000** for topology: **Line**, Convergence Time:**5.33264 sec**
- Maximum Network Size: **1,75,000** for topology: **Imperfect 3D Grid**, Convergence Time:**5.27309 sec**
  
### Push-Sum Algorithm
- **Maximum Network Size**: **15,000** for topology: **Full Network**, Convergence Time:**13.7067**
- **Maximum Network Size**: **2,00,000** for topology: **3D Grid**, Convergence Time:**5.6114 sec**
- **Maximum Network Size**: **2,50,000** for topology: **Line**, Convergence Time:**5.6116**
- **Maximum Network Size**: **2,00,000** for topology: **Imperfect 3D Grid**, Convergence Time:**5.39367**

## ️ Running the Project
```bash
./DOSP_Project2 <number of nodes> <network> <algorithm>
