# Epic E – Deployment Guide

## Scoped package

`manifest/epic_e_apex.xml` includes only:

- `SensorReadingIngestionRest`
- `SensorReadingIngestionService`
- `SensorReadingIngestionRestTest`

The service references existing `Machine__c` and `Sensor_Reading__c` metadata, already present in `MaintenanceOrg`; no object/field dependencies need to be deployed. No Flow, Validation Rule, Approval Process, Permission Set, Profile, Sharing Rule, or trigger is in the package.

## Check-only validation (already completed)

```powershell
sf project deploy start --manifest manifest/epic_e_apex.xml --target-org MaintenanceOrg --dry-run --test-level RunSpecifiedTests --tests SensorReadingIngestionRestTest --wait 10
```

Result: Succeeded, job `0AfjV000007LWyYSAW`, 7/7 tests passed. The run was check-only and did not install the classes.

## Deploy after explicit approval

```powershell
sf project deploy start --manifest manifest/epic_e_apex.xml --target-org MaintenanceOrg --test-level RunSpecifiedTests --tests SensorReadingIngestionRestTest --wait 10
```

Do not run this command until the user has reviewed and approved deployment. After deployment, verify the deployment job and the three ApexClass components in the org.

## Access prerequisites before an integration client can use the endpoint

An administrator must separately grant the integration principal:

1. Salesforce API access/OAuth authorization.
2. Apex Class Access to `SensorReadingIngestionRest` (and only expose the service class directly if a separate use case needs it).
3. Machine Read and `Machine__c.Machine_Code__c` Read FLS.
4. Sensor Reading Read and `Sensor_Reading__c.Reading_ID__c` Read FLS (for duplicate checks).
5. Sensor Reading Create and Create FLS for `Machine__c`, `Reading_ID__c`, `Sensor_Value__c`, `Minimum_Threshold__c`, `Maximum_Threshold__c`, `Reading_Timestamp__c`; also grant Create FLS for each optional field the client sends.

The currently inspected Analytics Cloud Integration User profile does not have Sensor Reading Create. The manufacturing Permission Sets are unassigned. This implementation does not change those grants. The org/local OWD mismatch documented in the initial inspection also remains open.

## Deployment limitations

Deployment alone does not provision the REST client, OAuth connected app, class access, or required CRUD/FLS. Do not expose this endpoint to a guest profile. Coordinate the OWD discrepancy and approved integration principal before production use.

