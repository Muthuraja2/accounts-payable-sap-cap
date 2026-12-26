using {InvoiceService} from './invoice-service';

annotate InvoiceService.Invoices with {
    dueDate @assert: (case
                          when dueDate <= invoiceDate
                               then 'DUE_DATE_INVALID'
                      end);
    items   @assert: (case
                          when not exists items
                               then 'ITEMS_REQUIRED'
                      end);
};

annotate InvoiceService.InvoiceItems with {
    quantity   @assert.range: [
        (0),
        _
    ]  @assert.range.message: 'QUANTITY_INVALID';
    unitPrice  @assert.range: [
        (0),
        _
    ]  @assert.range.message: 'PRICE_INVALID';
    vatRate    @assert.range: [
        0,
        100
    ]  @assert.range.message: 'VAT_INVALID';
};
