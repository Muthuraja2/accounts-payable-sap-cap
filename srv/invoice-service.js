import cds from "@sap/cds";

const { SELECT, UPDATE } = cds.ql;
const STATUS = Object.freeze({ NEW: "N", APPROVED: "A", REJECTED: "R" });
const round = (value) => Math.round((value + Number.EPSILON) * 100) / 100;

export default class InvoiceService extends cds.ApplicationService {
  init() {
    const { Invoices, InvoiceItems } = this.entities;

    this.before(["CREATE", "UPDATE"], Invoices, (req) =>
      this.calculateTotals(req.data),
    );
    this.before(["EDIT", "UPDATE", "DELETE"], Invoices, (req) =>
      this.assertNew(req),
    );

    // Live recalculation while editing the draft
    this.after(["NEW", "PATCH"], InvoiceItems.drafts, async (_, req) =>
      this.recalculateDraft(await this.invoiceOf(req.data.ID)),
    );
    // Read the parent before the item is gone
    this.before("CANCEL", InvoiceItems.drafts, async (req) => {
      req.invoiceID = await this.invoiceOf(req.data.ID);
    });
    this.after("CANCEL", InvoiceItems.drafts, (_, req) =>
      this.recalculateDraft(req.invoiceID),
    );

    this.on("approve", Invoices, (req) => this.decide(req, STATUS.APPROVED));
    this.on("reject", Invoices, (req) =>
      this.decide(req, STATUS.REJECTED, req.data.reason.trim()),
    );

    this.on("READ", "UserInfo", (req) => ({
      ID: req.user.id,
      isNotSpecialist: !req.user.is("APSpecialist"),
      isNotManager: !req.user.is("APManager"),
    }));

    return super.init();
  }

  async assertNew(req) {
    const invoice = await SELECT.one.from(req.subject).columns("status");
    if (invoice && invoice.status !== STATUS.NEW) req.reject(409, "NOT_NEW");
  }

  calculateTotals(data) {
    if (!data.items) return;

    let net = 0;
    let vat = 0;
    let lastLine = Math.max(0, ...data.items.map((i) => i.lineNumber ?? 0));

    for (const item of data.items) {
      item.lineNumber ??= lastLine += 10;
      item.netAmount = round(Number(item.quantity) * Number(item.unitPrice));
      net += item.netAmount;
      vat += round((item.netAmount * Number(item.vatRate ?? 5)) / 100);
    }

    Object.assign(data, {
      netAmount: round(net),
      vatAmount: round(vat),
      totalAmount: round(net + vat),
    });
  }

  async invoiceOf(itemID) {
    const { InvoiceItems } = this.entities;
    const item = await SELECT.one
      .from(InvoiceItems.drafts)
      .columns("invoice_ID")
      .where({ ID: itemID });
    return item?.invoice_ID;
  }

  async recalculateDraft(ID) {
    if (!ID) return;
    const { Invoices, InvoiceItems } = this.entities;
    const data = {
      items: await SELECT.from(InvoiceItems.drafts).where({ invoice_ID: ID }),
    };
    this.calculateTotals(data);
    const { items, ...totals } = data;

    for (const { ID: itemID, lineNumber, netAmount } of items) {
      await UPDATE(InvoiceItems.drafts)
        .set({ lineNumber, netAmount })
        .where({ ID: itemID });
    }
    await UPDATE(Invoices.drafts).set(totals).where({ ID });
  }

  async decide(req, status, rejectionReason = null) {
    const updated = await UPDATE(req.subject)
      .set({
        status,
        rejectionReason,
        decidedBy: req.user.id,
        decidedAt: new Date().toISOString(),
      })
      .where({ status: STATUS.NEW });

    if (!updated) req.reject(409, "NOT_NEW");
    return SELECT.one.from(req.subject);
  }
}
