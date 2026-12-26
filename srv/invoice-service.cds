using {ap} from '../db/schema';

service InvoiceService @(path: '/invoice') {

    @odata.draft.enabled
    entity Invoices as projection on ap.Invoices
        actions {
            action approve()                               returns Invoices;
            action reject(reason: String(255) @mandatory ) returns Invoices;
        };

    @readonly
    entity Vendors  as projection on ap.Vendors;
}

annotate InvoiceService.Invoices with {
    netAmount       @readonly;
    vatAmount       @readonly;
    totalAmount     @readonly;
    status          @readonly;
    rejectionReason @readonly;
    decidedBy       @readonly;
    decidedAt       @readonly;
};

annotate InvoiceService.InvoiceItems with {
    netAmount @readonly;
};
