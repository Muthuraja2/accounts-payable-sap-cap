sap.ui.define(['sap/fe/test/ObjectPage'], function(ObjectPage) {
    'use strict';

    var CustomPageDefinitions = {
        actions: {},
        assertions: {}
    };

    return new ObjectPage(
        {
            appId: 'invoiceapproval',
            componentId: 'InvoiceItemsObjectPage',
            contextPath: '/Invoices/items'
        },
        CustomPageDefinitions
    );
});