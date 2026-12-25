@EndUserText.label : 'SOMS Billing Document (Invoice)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zsoms_billing {
  key client      : abap.clnt not null;
  key invoice_id  : abap.numc(10) not null;
  order_id        : abap.numc(10);
  customer_id     : abap.numc(10);
  billing_date    : abap.dats;
  @Semantics.amount.currencyCode : 'zsoms_billing.currency_code'
  gross_amount    : abap.curr(15,2);
  @Semantics.amount.currencyCode : 'zsoms_billing.currency_code'
  discount_amount : abap.curr(15,2);
  @Semantics.amount.currencyCode : 'zsoms_billing.currency_code'
  tax_amount      : abap.curr(15,2);
  @Semantics.amount.currencyCode : 'zsoms_billing.currency_code'
  net_payable     : abap.curr(15,2);
  currency_code   : abap.cuky(5);
}
