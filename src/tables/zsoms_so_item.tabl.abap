@EndUserText.label : 'SOMS Sales Order Item'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zsoms_so_item {
  key client    : abap.clnt not null;
  key order_id  : abap.numc(10) not null;
  key item_no   : abap.numc(6) not null;
  material_id   : abap.char(18);
  @Semantics.quantity.unitOfMeasure : 'zsoms_so_item.unit'
  quantity      : abap.quan(13,3);
  unit          : abap.unit(3);
  @Semantics.amount.currencyCode : 'zsoms_so_item.currency_code'
  net_amount    : abap.curr(15,2);
  currency_code : abap.cuky(5);
}
