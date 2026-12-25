@EndUserText.label : 'SOMS Customer'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zsoms_customer {
  key client    : abap.clnt not null;
  key customer_id : abap.numc(10) not null;
  customer_name : abap.char(60);
  city          : abap.char(40);
  country       : abap.char(3);
  @Semantics.amount.currencyCode : 'zsoms_customer.currency_code'
  credit_limit  : abap.curr(15,2);
  currency_code : abap.cuky(5);
}
