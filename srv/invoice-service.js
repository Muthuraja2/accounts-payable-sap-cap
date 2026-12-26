import cds from "@sap/cds";

const { SELECT, UPDATE } = cds.ql;
const STATUS = Object.freeze({ NEW: "N", APPROVED: "A", REJECTED: "R" });
const round = (value) => Math.round((value + Number.EPSILON) * 100) / 100;

export default class InvoiceService extends cds.ApplicationService {
  init() {
    const { Invoices } = this.entities;

    this.before(["CREATE", "UPDATE"], Invoices, (req) =>
      this.calculateTotals(req.data),
    );
    this.before(["EDIT", "UPDATE", "DELETE"], Invoices, (req) =>
      this.assertNew(req),
    );

    this.on("approve", Invoices, (req) => this.decide(req, STATUS.APPROVED));
    this.on("reject", Invoices, (req) =>
      this.decide(req, STATUS.REJECTED, req.data.reason.trim()),
    );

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
    data.items.forEach((item, index) => {
      item.lineNumber ??= (index + 1) * 10;
      item.netAmount = round(Number(item.quantity) * Number(item.unitPrice));
      net += item.netAmount;
      vat += round((item.netAmount * Number(item.vatRate ?? 5)) / 100);
    });

    Object.assign(data, {
      netAmount: round(net),
      vatAmount: round(vat),
      totalAmount: round(net + vat),
    });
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
