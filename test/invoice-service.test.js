import cds from "@sap/cds";

const { POST, expect, defaults } = cds.test(`${import.meta.dirname}/..`);
defaults.validateStatus = () => true; // assert error responses instead of throwing

const specialist = { auth: { username: "specialist", password: "" } };
const manager = { auth: { username: "manager", password: "" } };

const SEEDED_NEW = "4dde8f8d-6f2f-50b6-b157-8ba14c02825b";
const approveUrl = `/invoice/Invoices(ID=${SEEDED_NEW},IsActiveEntity=true)/InvoiceService.approve`;

describe("InvoiceService", () => {
  it("does not let an AP Specialist approve", async () => {
    const { status } = await POST(approveUrl, {}, specialist);
    expect(status).to.equal(403);
  });

  it("lets an AP Manager approve only once", async () => {
    const first = await POST(approveUrl, {}, manager);
    expect(first.data).to.containSubset({ status: "A", decidedBy: "manager" });

    const second = await POST(approveUrl, {}, manager);
    expect(second.data).to.containSubset({ error: { code: "NOT_NEW" } });
  });

  it("rejects a due date before the invoice date", async () => {
    const draft = await POST(
      "/invoice/Invoices",
      {
        invoiceNumber: "TEST-DUE",
        vendor_ID: "V1001",
        invoiceDate: "2026-12-18",
        dueDate: "2026-11-19",
        items: [{ description: "Test item", quantity: 2, unitPrice: 100 }],
      },
      specialist,
    );

    const { data } = await POST(
      `/invoice/Invoices(ID=${draft.data.ID},IsActiveEntity=false)/InvoiceService.draftActivate`,
      {},
      specialist,
    );

    expect(data).to.containSubset({ error: { code: "DUE_DATE_INVALID" } });
  });
});
