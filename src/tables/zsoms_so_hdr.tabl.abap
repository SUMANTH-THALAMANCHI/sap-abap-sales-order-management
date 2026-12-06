@EndUserText.label : 'SOMS Sales Order Header'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zsoms_so_hdr {
  key client    : abap.clnt not null;
  key order_id  : abap.numc(10) not null;
  customer_id   : abap.numc(10);
  order_date    : abap.dats;
  delivery_date : abap.dats;
  status        : abap.char(1);
  @Semantics.amount.currencyCode : 'zsoms_so_hdr.currency_code'
  total_amount  : abap.curr(15,2);
  currency_code : abap.cuky(5);
  created_by    : abap.char(12);
}
