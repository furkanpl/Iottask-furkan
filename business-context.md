# Business Context: ColdChain Monitor

## 1. Summary

Cold-chain logistics operators face costly cargo spoilage and regulatory compliance risks when refrigerated trucks experience undetected temperature excursions during transit. ColdChain Monitor continuously collects temperature, humidity and GPS telemetry from vehicle-mounted IoT gateways over secure MQTT and processes the data stream in AWS. When a shipment breaches its configured temperature threshold, the platform triggers automated alerts via AWS SNS and logs immutable audit records in PostgreSQL. Through a web dashboard, operators and fleet administrators track active shipments, inspect historical charts and remotely adjust cooling setpoints.

## 2. Problem and goals

| Problem | Goal |
|---|---|
| Temperature excursions go unnoticed during transit | Detect a breach from live readings and notify an operator |
| Spoiled cargo causes financial loss | Let staff react while the shipment is still on the road |
| Compliance requires proof of storage conditions | Keep an auditable history of readings and alerts |
| Cooling settings are hard to change remotely | Send new setpoints from the dashboard |

## 3. Scope

**In scope:** telemetry ingestion, threshold alerting, historical storage, web dashboard, device and shipment management, remote setpoint commands. A software simulator can stand in for the physical gateway.

**Out of scope:** manufacturing sensor or refrigeration hardware, route planning and billing.

## 4. Actors

| Actor | Type | Interest |
|---|---|---|
| Logistics Operator | Primary, person | Watches shipments and handles alerts |
| Fleet Administrator | Primary, person | Configures gateways, shipments, thresholds and users |
| Refrigerated Truck Sensors | External system | Supply readings; cooling setpoints are applied on the vehicle |
| Notification Service (AWS SNS) | External system | Delivers email and SMS alerts |

## 5. Use cases

```mermaid
flowchart LR
    OP([Logistics Operator])
    AD([Fleet Administrator])
    SE([Truck Sensors])
    SNS([AWS SNS])
    subgraph CCM[ColdChain Monitor]
        UC1(UC-01 Monitor active shipments)
        UC2(UC-02 Review telemetry history)
        UC3(UC-03 Acknowledge alert)
        UC4(UC-04 Register and assign gateway)
        UC5(UC-05 Configure thresholds)
        UC6(UC-06 Manage users)
        UC7(UC-07 Change cooling setpoint)
        UC8(UC-08 Ingest telemetry)
        UC9(UC-09 Raise excursion alert)
    end
    OP --- UC1
    OP --- UC2
    OP --- UC3
    AD --- UC4
    AD --- UC5
    AD --- UC6
    AD --- UC7
    SE --- UC8
    UC9 --- SNS
    UC8 -. evaluates thresholds .-> UC9
```

| ID | Use case | Actor | Precondition | Main flow | Alternative / exception | Result |
|---|---|---|---|---|---|---|
| UC-01 | Monitor active shipments | Operator | Signed in | Opens dashboard; sees location, latest readings and status | No recent data: last reading time is shown | Current fleet state is known |
| UC-02 | Review telemetry history | Operator | Shipment exists | Selects shipment and time range; views charts and alerts | No data in range: empty state | History is available for audit |
| UC-03 | Acknowledge alert | Operator | Open alert | Opens alert, reviews readings, acknowledges | Already acknowledged: shows by whom | Acknowledgment is recorded |
| UC-04 | Register and assign gateway | Administrator | Signed in, gateway certificate available | Registers gateway; assigns it to a shipment | Duplicate ID is rejected | Gateway data is linked to the shipment |
| UC-05 | Configure thresholds | Administrator | Shipment exists | Sets minimum and maximum temperature | Minimum not below maximum is rejected | New limits apply to later readings |
| UC-06 | Manage users | Administrator | Signed in | Creates users and assigns roles | Unauthorized access is refused | Access matches role |
| UC-07 | Change cooling setpoint | Administrator | Gateway registered | Enters setpoint; system publishes MQTT command | Gateway offline: command is delivered asynchronously later | Gateway receives new setpoint |
| UC-08 | Ingest telemetry | Sensors via gateway | Gateway authenticated | Gateway publishes JSON every 10 to 30 s; system validates and stores it | Invalid payload is rejected; gateway buffers during brief network loss | Reading is persisted |
| UC-09 | Raise excursion alert | System | Thresholds configured | Reading is outside limits; alert is stored and sent through SNS | Within limits: no alert | Operator is notified |

## 6. User stories

| ID | User story | Acceptance criteria | Use case |
|---|---|---|---|
| US-01 | As a Logistics Operator, I want to see all active shipments with their latest readings, so that I can spot problems quickly. | Temperature, humidity, location, reading time and alert status are shown per shipment. | UC-01 |
| US-02 | As a Logistics Operator, I want to be alerted by email or SMS when temperature leaves the allowed range, so that I can act before cargo spoils. | With limits 2 to 8 °C, a reading of 8.5 °C creates an alert and sends a notification; 5 °C does not. | UC-09 |
| US-03 | As a Logistics Operator, I want to acknowledge an alert, so that colleagues know it is being handled. | User and time are stored with the alert. | UC-03 |
| US-04 | As a Logistics Operator, I want to view temperature history, so that I can prove conditions during an audit. | Readings and alerts can be filtered by shipment and time range. | UC-02 |
| US-05 | As a Fleet Administrator, I want to register a gateway and assign it to a shipment, so that its data is attributed correctly. | Only authenticated gateways are accepted; duplicate IDs are rejected. | UC-04 |
| US-06 | As a Fleet Administrator, I want to set temperature limits per shipment, so that alerts match the cargo. | Minimum must be below maximum; new limits apply to later readings. | UC-05 |
| US-07 | As a Fleet Administrator, I want to manage users and roles, so that only permitted people change settings. | Operators cannot change devices, thresholds or users. | UC-06 |
| US-08 | As a Fleet Administrator, I want to change a cooling setpoint remotely, so that I can correct conditions without reaching the driver. | The command is published to the gateway's MQTT command topic. | UC-07 |

## 7. Requirements

| ID | Requirement |
|---|---|
| FR-01 Telemetry ingestion | Gateways publish JSON (temperature, humidity, latitude, longitude, timestamp) over MQTTS every 10 to 30 s. |
| FR-02 Threshold alerting | Readings are evaluated against shipment-specific limits and breaches raise alerts. |
| FR-03 Compliance persistence | Validated readings, device metadata and alert events are stored in PostgreSQL. |
| FR-04 Remote command control | Administrators update cooling setpoints, delivered asynchronously over MQTT command topics. |
| NFR-01 Security | Devices use mutual TLS (X.509); dashboard users use HTTPS with token-based access control. |
| NFR-02 Availability | Event-driven ingestion is decoupled from the REST API. |
