using {InvoiceService} from './invoice-service';

annotate InvoiceService with @(requires: [
    'APSpecialist',
    'APManager'
]);

annotate InvoiceService.Invoices with @(restrict: [
    {
        grant: 'READ',
        to   : [
            'APSpecialist',
            'APManager'
        ]
    },
    {
        grant: [
            'CREATE',
            'UPDATE',
            'DELETE'
        ],
        to   : 'APSpecialist'
    },
    {
        grant: [
            'approve',
            'reject'
        ],
        to   : 'APManager'
    }
]);
