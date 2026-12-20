import { api, LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getMachines from '@salesforce/apex/PredictiveMaintenanceConsoleController.getMachines';

export default class MachineMonitoring extends LightningElement {
    rows = [];
    error;
    wiredResult;
    loading = true;

    @wire(getMachines)
    wiredMachines(result) {
        this.wiredResult = result;
        this.loading = false;
        if (result.data) {
            this.rows = result.data.map((machine) => ({
                ...machine,
                statusClass: this.statusClass(machine.status),
                sensorClass: this.sensorClass(machine.latestSensorStatus),
                hasLatestReading: machine.latestSensorValue !== null && machine.latestSensorValue !== undefined
            }));
            this.error = undefined;
            this.dispatchEvent(new CustomEvent('sectionloaded', { bubbles: true, composed: true }));
        } else if (result.error) {
            this.rows = [];
            this.error = result.error;
            this.dispatchEvent(new CustomEvent('sectionloaded', { bubbles: true, composed: true }));
        }
    }

    statusClass(status) {
        const styles = {
            Operational: 'status-pill status-operational',
            'Under Maintenance': 'status-pill status-maintenance',
            Stopped: 'status-pill status-stopped',
            Retired: 'status-pill status-retired'
        };
        return styles[status] || 'status-pill';
    }

    sensorClass(status) {
        if (status === 'Abnormal') return 'sensor-pill sensor-alert';
        if (status === 'Normal') return 'sensor-pill sensor-normal';
        return 'sensor-pill sensor-unavailable';
    }

    get hasRows() { return this.rows.length > 0; }
    get errorMessage() { return this.error?.body?.message || this.error?.message; }

    @api
    async refresh() {
        this.loading = true;
        try { await refreshApex(this.wiredResult); } finally { this.loading = false; }
    }

    async handleRefresh() {
        await this.refresh();
    }
}
