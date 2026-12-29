using {InvoiceService} from '../../srv/invoice-service';

annotate InvoiceService.Invoices with {
    invoiceNumber   @title: '{i18n>InvoiceNumber}';
    vendor          @title : '{i18n>Vendor}'
                    @Common: {
        Text           : vendor.name,
        TextArrangement: #TextOnly,
        ValueListWithFixedValues,
        ValueList      : {
            CollectionPath: 'Vendors',
            Parameters    : [
                {
                    $Type            : 'Common.ValueListParameterInOut',
                    LocalDataProperty: vendor_ID,
                    ValueListProperty: 'ID'
                },
                {
                    $Type            : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'name'
                }
            ]
        }
    };
    invoiceDate     @title: '{i18n>InvoiceDate}';
    dueDate         @title: '{i18n>DueDate}';
    netAmount       @title : '{i18n>NetAmount}'    @Measures.ISOCurrency: currency_code;
    vatAmount       @title : '{i18n>VatAmount}'    @Measures.ISOCurrency: currency_code;
    totalAmount     @title : '{i18n>TotalAmount}'  @Measures.ISOCurrency: currency_code;
    status          @title : '{i18n>Status}'
                    @Common: {
        Text           : statusText,
        TextArrangement: #TextOnly
    };
    rejectionReason @title: '{i18n>RejectionReason}';
    decidedBy       @title: '{i18n>DecidedBy}';
    decidedAt       @title: '{i18n>DecidedAt}';
    statusText      @UI.Hidden;
    criticality     @UI.Hidden;
};

annotate InvoiceService.InvoiceItems with {
    lineNumber  @title: '{i18n>LineNumber}'  @readonly;
    description @title: '{i18n>Description}';
    quantity    @title: '{i18n>Quantity}';
    unitPrice   @title: '{i18n>UnitPrice}';
    vatRate     @title: '{i18n>VatRate}';
    netAmount   @title: '{i18n>NetAmount}';
};

annotate InvoiceService.Invoices with @(
    UI.PresentationVariant: {
        SortOrder     : [{Property: dueDate}],
        Visualizations: ['@UI.LineItem']
    },
    UI.HeaderInfo         : {
        TypeName      : '{i18n>Invoice}',
        TypeNamePlural: '{i18n>Invoices}',
        Title         : {Value: invoiceNumber},
        Description   : {Value: vendor.name}
    },
    UI.SelectionFields    : [
        status,
        vendor_ID,
        dueDate
    ],
    UI.LineItem           : [
        {Value: invoiceNumber},
        {Value: vendor_ID},
        {Value: totalAmount},
        {Value: dueDate},
        {
            Value      : status,
            Criticality: criticality
        }
    ],
    UI.Identification     : [
        {
            $Type        : 'UI.DataFieldForAction',
            Label        : '{i18n>Approve}',
            Action       : 'InvoiceService.approve',
            ![@UI.Hidden]: {$edmJson: {$Path: '/InvoiceService.EntityContainer/UserInfo/isNotManager'}}
        },
        {
            $Type        : 'UI.DataFieldForAction',
            Label        : '{i18n>Reject}',
            Action       : 'InvoiceService.reject',
            ![@UI.Hidden]: {$edmJson: {$Path: '/InvoiceService.EntityContainer/UserInfo/isNotManager'}}
        }
    ],
    UI.FieldGroup #General: {Data: [
        {Value: invoiceNumber},
        {Value: vendor_ID},
        {Value: invoiceDate},
        {Value: dueDate},
        {
            Value      : status,
            Criticality: criticality
        },
        {Value: netAmount},
        {Value: vatAmount},
        {Value: totalAmount},
        {Value: rejectionReason},
        {Value: decidedBy},
        {Value: decidedAt}
    ]},
    UI.Facets             : [
        {
            $Type : 'UI.ReferenceFacet',
            Label : '{i18n>General}',
            Target: '@UI.FieldGroup#General'
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : '{i18n>Items}',
            Target: 'items/@UI.LineItem'
        }
    ],
    UI.UpdateHidden       : (status != 'N'),
    UI.DeleteHidden       : (status != 'N')
);

annotate InvoiceService.InvoiceItems with  @(
    UI.HeaderInfo      : {
        TypeName      : '{i18n>Item}',
        TypeNamePlural: '{i18n>Items}',
        Title         : {Value: description}
    },
    UI.FieldGroup #Item: {Data: [
        {Value: description},
        {Value: quantity},
        {Value: unitPrice},
        {Value: vatRate},
        {Value: netAmount}
    ]},
    UI.Facets          : [{
        $Type : 'UI.ReferenceFacet',
        Label : '{i18n>Item}',
        Target: '@UI.FieldGroup#Item'
    }]
)  @UI.LineItem: [
    {Value: lineNumber},
    {Value: description},
    {Value: quantity},
    {Value: unitPrice},
    {Value: vatRate},
    {Value: netAmount}
];

annotate InvoiceService.Invoices actions {
    approve @Core.OperationAvailable: ($self.status = 'N');
    reject  @Core.OperationAvailable: ($self.status = 'N')
    (reason @title                  : '{i18n>RejectionReason}' );
};

annotate InvoiceService.InvoiceStatuses with {
    code @title : '{i18n>Status}'
         @Common: {
        Text           : name,
        TextArrangement: #TextOnly
    };
};

annotate InvoiceService.Invoices with {
    status @Common: {
        ValueListWithFixedValues,
        ValueList: {
            CollectionPath: 'InvoiceStatuses',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: status,
                ValueListProperty: 'code'
            }]
        }
    };
};

// Item field changed
annotate InvoiceService.InvoiceItems with @Common.SideEffects #Amounts: {
    SourceProperties: [
        quantity,
        unitPrice,
        vatRate
    ],
    TargetProperties: [
        'netAmount',
        'lineNumber',
        'invoice/netAmount',
        'invoice/vatAmount',
        'invoice/totalAmount'
    ]
};

// Item added or deleted
annotate InvoiceService.Invoices with @Common.SideEffects #Items: {
    SourceEntities  : [items],
    TargetProperties: [
        'netAmount',
        'vatAmount',
        'totalAmount'
    ],
    TargetEntities  : [items]
};


annotate InvoiceService.Invoices with @(
    UI.CreateHidden                : {$edmJson: {$Path: '/InvoiceService.EntityContainer/UserInfo/isNotSpecialist'}},
    UI.DeleteHidden                : {$edmJson: {$Path: '/InvoiceService.EntityContainer/UserInfo/isNotSpecialist'}},
    UI.UpdateHidden                : {$edmJson: {$Or: [
        {$Path: '/InvoiceService.EntityContainer/UserInfo/isNotSpecialist'},
        {$Ne: [
            {$Path: 'status'},
            'N'
        ]}
    ]}},
    Capabilities.DeleteRestrictions: {Deletable: {$edmJson: {$And: [
        {$Not: {$Path: '/InvoiceService.EntityContainer/UserInfo/isNotSpecialist'}},
        {$Eq: [
            {$Path: 'status'},
            'N'
        ]}
    ]}}}
);
