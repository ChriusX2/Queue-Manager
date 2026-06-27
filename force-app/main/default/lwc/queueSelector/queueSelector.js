import { LightningElement, wire, api } from 'lwc';
import getQueues from '@salesforce/apex/QueueManagerService.getQueues';

const QUEUE_COLUMNS = [
    { label: 'Name', fieldName: 'Name', type: 'text', wrapText: true }
];

export default class QueueSelector extends LightningElement {
    queues = [];
    columns = QUEUE_COLUMNS;
    selectedQueueIds = [];
    error;

    @api minRowSelection = 1;

    @api
    get selectedIds() {
        return this.selectedQueueIds;
    }

    @wire(getQueues)
    wiredQueues({ error, data }) {
        if (data) {
            this.queues = data;
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : error.message;
            this.queues = [];
        }
    }

    handleRowSelection(event) {
        const selectedRows = event.detail.selectedRows;
        this.selectedQueueIds = selectedRows.map(row => row.Id);
        this.dispatchEvent(new CustomEvent('queueselection', {
            detail: { selectedIds: this.selectedQueueIds, selectedRows }
        }));
    }

    get hasQueues() {
        return this.queues && this.queues.length > 0;
    }
}
