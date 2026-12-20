import { api, LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getWorkOrders from '@salesforce/apex/PredictiveMaintenanceConsoleController.getWorkOrders';

export default class WorkOrderManagement extends LightningElement {
    rows = [];
    error;
    wiredResult;
    loading = true;

    @wire(getWorkOrders)
    wiredWorkOrders(result) {
        this.wiredResult = result;
        this.loading = false;
        if (result.data) {
            this.rows = result.data.map((workOrder) => ({
                ...workOrder,
                statusClass: this.statusClass(workOrder.status),
                priorityClass: this.priorityClass(workOrder.priority)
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
            Draft: 'status-pill status-draft',
            Scheduled: 'status-pill status-scheduled',
            'In Progress': 'status-pill status-progress',
            'On Hold': 'status-pill status-hold',
            Completed: 'status-pill status-complete',
            Cancelled: 'status-pill status-cancelled'
        };
        return styles[status] || 'status-pill';
    }

    priorityClass(priority) {
        return `priority-pill priority-${(priority || 'low').toLowerCase()}`;
    }

    get hasRows() { return this.rows.length > 0; }
    get rowCount() { return this.rows.length; }
    get errorMessage() { return this.error?.body?.message || this.error?.message; }

    @api
    async refresh() {
        this.loading = true;
        try { await refreshApex(this.wiredResult); } finally { this.loading = false; }
    }

    async handleRefresh() { await this.refresh(); }
}
