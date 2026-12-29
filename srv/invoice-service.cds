using {ap} from '../db/schema';

service InvoiceService @(path: '/invoice') {

    @odata.draft.enabled
    entity Invoices        as
        projection on ap.Invoices {
            *,
            case
                status
                when 'A'
                     then 'Approved'
                when 'R'
                     then 'Rejected'
                else 'New'
            end as statusText  : String(10),
            case
                status
                when 'A'
                     then 3
                when 'R'
                     then 1
                else 2
            end as criticality : Integer
        }
        actions {
            action approve()                               returns Invoices;
            action reject(reason: String(255) @mandatory ) returns Invoices;
        };

    @readonly
    entity Vendors         as projection on ap.Vendors;

    @readonly
    entity InvoiceStatuses as projection on ap.InvoiceStatuses;

    @odata.singleton  @cds.persistence.skip
    entity UserInfo {
        key ID              : String;
            isNotSpecialist : Boolean;
            isNotManager    : Boolean;
    }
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
