import { LightningElement, api } from 'lwc';
import searchUsers from '@salesforce/apex/QueueManagerService.searchUsers';

const USER_COLUMNS = [
    { label: 'Full Name', fieldName: 'Name', type: 'text', wrapText: true },
    { label: 'SAML Federation ID', fieldName: 'FederationIdentifier', type: 'text', wrapText: true }
];

export default class UserSearchAndSelect extends LightningElement {
    searchTerm = '';
    users = [];
    columns = USER_COLUMNS;
    selectedUserIds = [];
    isLoading = false;
    error;

    @api
    get selectedIds() {
        return this.selectedUserIds;
    }

    handleSearchTermChange(event) {
        this.searchTerm = event.target.value;
    }

    async handleSearch() {
        if (!this.searchTerm) {
            return;
        }
        this.isLoading = true;
        this.error = undefined;
        try {
            this.users = await searchUsers({ searchTerm: this.searchTerm });
        } catch (e) {
            this.error = e.body ? e.body.message : e.message;
            this.users = [];
        } finally {
            this.isLoading = false;
        }
    }

    handleRowSelection(event) {
        const selectedRows = event.detail.selectedRows;
        this.selectedUserIds = selectedRows.map(row => row.Id);
        this.dispatchEvent(new CustomEvent('userselection', {
            detail: { selectedIds: this.selectedUserIds, selectedRows }
        }));
    }

    get hasResults() {
        return this.users && this.users.length > 0;
    }
}
