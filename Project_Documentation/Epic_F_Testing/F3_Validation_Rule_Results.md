# F3 – Validation Rule Test Results

All six project validation rules were tested with valid and invalid records in final run `707jV00000EsIzd`. Every test passed and verified that invalid data was rejected with the expected configured message.

| Object | Rule | Valid case | Invalid case | Result |
|---|---|---|---|---|
| `Sensor_Reading__c` | `Minimum_Threshold_Cannot_Exceed_Maximum` | Minimum ≤ Maximum | Minimum > Maximum | Pass |
| `Work_Order__c` | `Prevent_Invalid_Scheduled_Work_Dates` | Equal Start/End saves | End earlier than Start rejected | Pass |
| `Work_Order__c` | `Prevent_Invalid_Actual_Work_Dates` | End later than Start saves | End earlier than Start rejected | Pass |
| `Downtime_Record__c` | `Prevent_Invalid_Downtime_Dates` | Blank end or equal times saves | End earlier than Start rejected | Pass |
| `Maintenance_Plan__c` | `Prevent_Next_Maintenance_Before_Start` | Equal dates save | Next date earlier than Start rejected | Pass |
| `Work_Order__c` | `Prevent_Invalid_WO_Status_Transition` | Draft→Scheduled saves | Draft→In Progress rejected with configured transition message | Pass |

The status-transition test uses sparse Work Order updates, so the non-updateable Master-Detail field is not submitted again. No validation metadata was disabled or changed.
