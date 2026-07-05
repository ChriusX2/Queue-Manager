import { LightningElement, track } from 'lwc';
import { createRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import APPLICATION_OBJECT from '@salesforce/schema/Application1__c';
import REASON_FIELD from '@salesforce/schema/Application1__c.Reason_for_Mortgage__c';
import BORROW_MORE_FIELD from '@salesforce/schema/Application1__c.Borrow_More_Money__c';
import CURRENT_BALANCE_FIELD from '@salesforce/schema/Application1__c.Current_Mortgage_Balance__c';
import SAME_BORROWERS_FIELD from '@salesforce/schema/Application1__c.Same_Borrowers__c';
import APPLICANTS_FIELD from '@salesforce/schema/Application1__c.Number_of_Applicants__c';
import DEPENDANTS_FIELD from '@salesforce/schema/Application1__c.Number_of_Dependants__c';
import MAIN_INCOME_FIELD from '@salesforce/schema/Application1__c.Main_Annual_Income__c';
import HAS_OTHER_INCOME_FIELD from '@salesforce/schema/Application1__c.Has_Other_Income__c';
import BONUS_FIELD from '@salesforce/schema/Application1__c.Annual_Bonus_Commission_Overtime__c';
import OTHER_INCOME_FIELD from '@salesforce/schema/Application1__c.Other_Annual_Income__c';
import CSA_FIELD from '@salesforce/schema/Application1__c.Universal_Credit_CSA_Payments__c';
import A2_MAIN_INCOME_FIELD from '@salesforce/schema/Application1__c.Applicant2_Main_Annual_Income__c';
import A2_HAS_OTHER_INCOME_FIELD from '@salesforce/schema/Application1__c.Applicant2_Has_Other_Income__c';
import A2_BONUS_FIELD from '@salesforce/schema/Application1__c.Applicant2_Annual_Bonus__c';
import A2_OTHER_INCOME_FIELD from '@salesforce/schema/Application1__c.Applicant2_Other_Annual_Income__c';
import A2_CSA_FIELD from '@salesforce/schema/Application1__c.Applicant2_Universal_Credit_CSA__c';
import CREDIT_CARD_FIELD from '@salesforce/schema/Application1__c.Credit_Card_Balances__c';
import LOANS_FIELD from '@salesforce/schema/Application1__c.Monthly_Loan_Payments__c';
import OTHER_SPEND_FIELD from '@salesforce/schema/Application1__c.Other_Monthly_Spend__c';
import DEPOSIT_FIELD from '@salesforce/schema/Application1__c.Deposit_Equity__c';
import TERM_FIELD from '@salesforce/schema/Application1__c.Mortgage_Term_Years__c';

const YES = 'yes';
const NO = 'no';
const REMORTGAGE = 'Remortgaging to us';

export default class Infocapturepage1 extends LightningElement {
    @track form = {
        reason: '',
        borrowMore: NO,
        currentBalance: null,
        sameBorrowers: '',
        applicants: '1',
        dependants: '0',
        mainIncome: null,
        hasOtherIncome: NO,
        bonus: null,
        otherIncome: null,
        csa: null,
        a2MainIncome: null,
        a2HasOtherIncome: NO,
        a2Bonus: null,
        a2OtherIncome: null,
        a2Csa: null,
        creditCard: null,
        loans: null,
        otherSpend: null,
        deposit: null,
        term: '25'
    };

    isSaving = false;

    yesNoOptions = [
        { label: 'Yes', value: YES },
        { label: 'No', value: NO }
    ];

    reasonOptions = [
        { label: 'Please select', value: '' },
        { label: 'Buying my first home', value: 'Buying my first home' },
        { label: 'Moving home', value: 'Moving home' },
        { label: 'Remortgaging to us', value: REMORTGAGE }
    ];

    applicantOptions = [
        { label: '1', value: '1' },
        { label: '2', value: '2' }
    ];

    dependantOptions = [
        { label: '0', value: '0' },
        { label: '1', value: '1' },
        { label: '2', value: '2' },
        { label: '3+', value: '3+' }
    ];

    get termOptions() {
        const options = [];
        for (let y = 5; y <= 40; y += 1) {
            options.push({ label: `${y} years`, value: `${y}` });
        }
        return options;
    }

    get showRemortgageQuestions() {
        return this.form.reason === REMORTGAGE;
    }

    get showApplicant2() {
        return this.form.applicants === '2';
    }

    get showApplicant1OtherIncome() {
        return this.form.hasOtherIncome === YES;
    }

    get showApplicant2OtherIncome() {
        return this.form.a2HasOtherIncome === YES;
    }

    handleChange(event) {
        const field = event.target.dataset.field;
        if (!field) {
            return;
        }
        this.form = { ...this.form, [field]: event.detail.value };
    }

    toBool(value) {
        return value === YES;
    }

    handleSubmit() {
        this.isSaving = true;
        const f = this.form;
        const fields = {
            [REASON_FIELD.fieldApiName]: f.reason || null,
            [APPLICANTS_FIELD.fieldApiName]: f.applicants || null,
            [DEPENDANTS_FIELD.fieldApiName]: f.dependants || null,
            [MAIN_INCOME_FIELD.fieldApiName]: f.mainIncome,
            [HAS_OTHER_INCOME_FIELD.fieldApiName]: this.toBool(f.hasOtherIncome),
            [CREDIT_CARD_FIELD.fieldApiName]: f.creditCard,
            [LOANS_FIELD.fieldApiName]: f.loans,
            [OTHER_SPEND_FIELD.fieldApiName]: f.otherSpend,
            [DEPOSIT_FIELD.fieldApiName]: f.deposit,
            [TERM_FIELD.fieldApiName]: f.term || null
        };

        if (this.showRemortgageQuestions) {
            fields[BORROW_MORE_FIELD.fieldApiName] = this.toBool(f.borrowMore);
            fields[CURRENT_BALANCE_FIELD.fieldApiName] = f.currentBalance;
            fields[SAME_BORROWERS_FIELD.fieldApiName] = this.toBool(f.sameBorrowers);
        }

        if (this.showApplicant1OtherIncome) {
            fields[BONUS_FIELD.fieldApiName] = f.bonus;
            fields[OTHER_INCOME_FIELD.fieldApiName] = f.otherIncome;
            fields[CSA_FIELD.fieldApiName] = f.csa;
        }

        if (this.showApplicant2) {
            fields[A2_MAIN_INCOME_FIELD.fieldApiName] = f.a2MainIncome;
            fields[A2_HAS_OTHER_INCOME_FIELD.fieldApiName] = this.toBool(f.a2HasOtherIncome);
            if (this.showApplicant2OtherIncome) {
                fields[A2_BONUS_FIELD.fieldApiName] = f.a2Bonus;
                fields[A2_OTHER_INCOME_FIELD.fieldApiName] = f.a2OtherIncome;
                fields[A2_CSA_FIELD.fieldApiName] = f.a2Csa;
            }
        }

        const recordInput = { apiName: APPLICATION_OBJECT.objectApiName, fields };

        createRecord(recordInput)
            .then((record) => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: `Application ${record.id} saved.`,
                        variant: 'success'
                    })
                );
                this.dispatchEvent(new CustomEvent('saved', { detail: { recordId: record.id } }));
            })
            .catch((error) => {
                const message =
                    error && error.body && error.body.message
                        ? error.body.message
                        : 'An error occurred while saving your details.';
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error saving application',
                        message,
                        variant: 'error'
                    })
                );
            })
            .finally(() => {
                this.isSaving = false;
            });
    }
}
