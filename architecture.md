# C4 Architecture

The diagrams follow the [C4 model](https://c4model.com/). Editable source: [c4/ColdChain-C4.drawio](c4/ColdChain-C4.drawio).

## Level 1: System Context

![System Context diagram](c4/c4-system-context.png)

## Level 2: Containers

![Container diagram](c4/c4-container.png)

## Key decisions

| Question | Choice | Rationale |
|---|---|---|
| SQL or NoSQL | Relational | Trucks, gateways, shipments, rules and users need referential integrity; readings are structured and audited. |
| Database | PostgreSQL on AWS RDS | ACID, B-tree/BRIN indexes for time ranges, JSONB for sensor metadata, table partitioning. |
| MQTT broker | AWS IoT Core | No broker servers to run; X.509 authentication, Device Shadows, Rules Engine integration. |
| Architecture style | Modular monolith plus serverless worker | Simple for a small team, while bursty ingestion is isolated in AWS Lambda. |
