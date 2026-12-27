namespace ap;

using {
    cuid,
    managed,
    Currency
} from '@sap/cds/common';

type Amount        : Decimal(15, 2);

type InvoiceStatus : String(1) enum {
    New = 'N';
    Approved = 'A';
    Rejected = 'R';
}

entity InvoiceStatuses {
    key code : String(1);
        name : String(20);
}

entity Vendors {
    key ID   : String(10);
        name : String(100) @mandatory;
}

@assert.unique: {vendorInvoice: [
    vendor,
    invoiceNumber
]}
entity Invoices : cuid, managed {
    invoiceNumber   : String(20)             @mandatory;
    vendor          : Association to Vendors @mandatory;
    invoiceDate     : Date                   @mandatory;
    dueDate         : Date                   @mandatory;
    currency        : Currency default 'AED';
    netAmount       : Amount default 0;
    vatAmount       : Amount default 0;
    totalAmount     : Amount default 0;
    status          : InvoiceStatus default 'N';
    rejectionReason : String(255);
    decidedBy       : String(255);
    decidedAt       : Timestamp;
    items           : Composition of many InvoiceItems
                          on items.invoice = $self;
}

entity InvoiceItems : cuid {
    invoice     : Association to Invoices;
    lineNumber  : Integer;
    description : String(100)    @mandatory;
    quantity    : Decimal(13, 3) @mandatory;
    unitPrice   : Amount         @mandatory;
    vatRate     : Decimal(5, 2) default 5;
    netAmount   : Amount; // before VAT
}
