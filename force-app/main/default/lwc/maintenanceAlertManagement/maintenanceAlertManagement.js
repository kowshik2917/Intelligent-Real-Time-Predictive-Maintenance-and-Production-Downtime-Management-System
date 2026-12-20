import { api, LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getAlerts from '@salesforce/apex/PredictiveMaintenanceConsoleController.getAlerts';

export default class MaintenanceAlertManagement extends LightningElement {
    rows = [];
    error;
    wiredResult;
    loading = true;

    @wire(getAlerts)
    wiredAlerts(result) {
        this.wiredResult = result;
        this.loading = false;
        if (result.data) {
            this.rows = result.data.map((alert) => ({
                ...alert,
                severityClass: this.severityClass(alert.severity),
                statusClass: this.statusClass(alert.status),
                cardClass: `alert-card ${this.cardSeverityClass(alert.severity)}`
            }));
            this.error = undefined;
            this.dispatchEvent(new CustomEvent('sectionloaded', { bubbles: true, composed: true }));
        } else if (result.error) {
            this.rows = [];
            this.error = result.error;
            this.dispatchEvent(new CustomEvent('sectionloaded', { bubbles: true, composed: true }));
        }
    }

    severityClass(severity) {
        const styles = {
            Critical: 'severity-badge severity-critical',
            High: 'severity-badge severity-high',
            Medium: 'severity-badge severity-medium',
            Low: 'severity-badge severity-low'
        };
        return styles[severity] || 'severity-badge';
    }

    cardSeverityClass(severity) {
        const styles = {
            Critical: 'alert-critical',
            High: 'alert-high',
            Medium: 'alert-medium',
            Low: 'alert-low'
        };
        return styles[severity] || '';
    }

    statusClass(status) {
        return status === 'Resolved' || status === 'Closed'
            ? 'alert-status status-complete'
            : 'alert-status status-open';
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
