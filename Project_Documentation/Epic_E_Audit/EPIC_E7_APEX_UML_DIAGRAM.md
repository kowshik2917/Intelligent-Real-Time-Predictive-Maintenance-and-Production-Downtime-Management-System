# Epic E-7 Apex Class Diagram

This diagram is derived from the local Apex source in `force-app/main/default/classes/`. It shows the four requested production classes, their associated test classes, and only source-verified dependencies.

```mermaid
classDiagram
    direction LR

    class SensorReadingIngestionRest {
        <<REST controller>>
        +handlePost()
        POST /services/apexrest/v1/sensor-readings
    }
    class SensorReadingIngestionService {
        <<service>>
        +ingest(readings)
        +ReadingInput
        +RequestBody
        +IngestResult
    }
    class PredictiveMaintenanceConsoleController {
        <<AuraEnabled controller>>
        +getDashboardSummary()
        +getMachines()
        +getAlerts()
        +getWorkOrders()
    }
    class TechnicianAssignmentSharingService {
        <<sharing service>>
        +synchronize(...)
        +synchronizeForWorkOrders(...)
        +synchronizeForRequests(...)
        +synchronizeForMachines(...)
        +synchronizeForAlerts(...)
        +synchronizeAllAssignments()
    }

    class SensorReadingIngestionRestTest {
        <<test>>
    }
    class PMConsoleControllerTest {
        <<test>>
    }
    class TechnicianAssignmentSharingServiceTest {
        <<test>>
    }

    SensorReadingIngestionRest --> SensorReadingIngestionService : deserializes request and calls ingest
    SensorReadingIngestionRestTest ..> SensorReadingIngestionRest : invokes handlePost
    SensorReadingIngestionRestTest ..> SensorReadingIngestionService : direct ingest and DTO assertions
    PMConsoleControllerTest ..> PredictiveMaintenanceConsoleController : exercises four AuraEnabled methods
    TechnicianAssignmentSharingServiceTest ..> TechnicianAssignmentSharingService : exercises trigger-driven sharing

    note for SensorReadingIngestionService "No separate SensorReadingIngestionServiceTest exists. SensorReadingIngestionRestTest also calls ingest directly."
    note for TechnicianAssignmentSharingService "Called by seven assignment-sharing triggers; trigger nodes are outside this four-class diagram."
```

## Verified associations

| Production class | Test class | Evidence from source |
|---|---|---|
| `SensorReadingIngestionRest` | `SensorReadingIngestionRestTest` | The test invokes `handlePost()` with simulated `RestContext` requests. |
| `SensorReadingIngestionService` | `SensorReadingIngestionRestTest` | The test calls `ingest()` directly and uses `ReadingInput`, `RequestBody`, and `IngestResult`. No separate service test class is present. |
| `PredictiveMaintenanceConsoleController` | `PMConsoleControllerTest` | The test invokes `getDashboardSummary()`, `getMachines()`, `getAlerts()`, and `getWorkOrders()`. |
| `TechnicianAssignmentSharingService` | `TechnicianAssignmentSharingServiceTest` | Tests exercise assignment sharing and revocation through data changes that invoke the service from triggers; the test does not call the service directly. |

## Production dependency details

- `SensorReadingIngestionRest` deserializes `SensorReadingIngestionService.RequestBody`, passes its readings to `SensorReadingIngestionService.ingest()`, and serializes the returned `IngestResult`.
- No direct references between `PredictiveMaintenanceConsoleController` and the other three selected production classes were found. It queries manufacturing objects directly.
- No direct references between `TechnicianAssignmentSharingService` and the other three selected production classes were found. It manages record sharing directly.
- `TechnicianAssignmentSharingService` is called by these source files outside the requested class set: `DowntimeAssignmentSharing`, `MachineAssignmentSharing`, `MaintenanceAlertAssignmentSharing`, `MaintenancePlanAssignmentSharing`, `MaintenanceRequestAssignmentSharing`, `TechnicianAssignmentUser`, and `WorkOrderTechnicianSharing` triggers.

## Legend

- Solid arrow: production-class dependency.
- Dashed arrow: test coverage/association.
- Production classes are distinct from `@IsTest` classes.
