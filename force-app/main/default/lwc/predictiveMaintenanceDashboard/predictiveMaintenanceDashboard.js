import { api, LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getDashboardSummary from '@salesforce/apex/PredictiveMaintenanceConsoleController.getDashboardSummary';

export default class PredictiveMaintenanceDashboard extends LightningElement {
    summary;
    error;
    wiredResult;
    loading = true;

    @wire(getDashboardSummary)
    wiredSummary(result) {
        this.wiredResult = result;
        this.loading = false;
        if (result.data) {
            this.summary = result.data;
            this.error = undefined;
            this.dispatchEvent(new CustomEvent('sectionloaded', { bubbles: true, composed: true }));
        } else if (result.error) {
            this.summary = undefined;
            this.error = result.error;
            this.dispatchEvent(new CustomEvent('sectionloaded', { bubbles: true, composed: true }));
        }
    }

    get errorMessage() {
        return this.error?.body?.message || this.error?.message;
    }

    get hasActivity() {
        return Boolean(this.summary?.recentActivity?.length);
    }

    get hasDowntimeHours() {
        return this.summary?.totalDowntimeHours !== null && this.summary?.totalDowntimeHours !== undefined;
    }

    get otherMachineCount() {
        if (!this.summary) return 0;
        return Math.max(0, this.summary.machineCount - this.summary.runningMachineCount - this.summary.maintenanceMachineCount);
    }

    get statusSummary() {
        return `Operational ${this.summary?.runningMachineCount || 0}; under maintenance ${this.summary?.maintenanceMachineCount || 0}; other ${this.otherMachineCount}`;
    }

    get operationalWidth() { return this.percentWidth(this.summary?.runningMachineCount); }
    get maintenanceWidth() { return this.percentWidth(this.summary?.maintenanceMachineCount); }
    get otherWidth() { return this.percentWidth(this.otherMachineCount); }

    percentWidth(count) {
        const total = this.summary?.machineCount || 0;
        return `width: ${total ? (Math.max(0, count || 0) / total) * 100 : 0}%`;
    }

    @api
    async refresh() {
        return refreshApex(this.wiredResult);
    }

    async handleRefresh() {
        this.loading = true;
        try {
            await this.refresh();
        } finally {
            this.loading = false;
        }
    }
}
