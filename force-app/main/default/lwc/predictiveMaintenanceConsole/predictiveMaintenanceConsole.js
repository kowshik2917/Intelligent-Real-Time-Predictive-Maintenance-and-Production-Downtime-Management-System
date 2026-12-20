import { LightningElement } from 'lwc';

export default class PredictiveMaintenanceConsole extends LightningElement {
    lastRefreshed = 'Waiting for live data';
    refreshing = false;

    get refreshLabel() {
        return this.refreshing ? 'Refreshing' : 'Refresh data';
    }

    handleSectionLoaded() {
        this.lastRefreshed = new Intl.DateTimeFormat(undefined, {
            hour: 'numeric',
            minute: '2-digit',
            second: '2-digit'
        }).format(new Date());
        this.refreshing = false;
    }

    async refreshAll() {
        this.refreshing = true;
        const sections = this.template.querySelectorAll(
            'c-predictive-maintenance-dashboard, c-machine-monitoring, c-maintenance-alert-management, c-work-order-management'
        );
        await Promise.all([...sections].map((section) => section.refresh()));
        this.refreshing = false;
    }
}
