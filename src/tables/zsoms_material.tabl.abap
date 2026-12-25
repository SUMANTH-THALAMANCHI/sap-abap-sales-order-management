@EndUserText.label : 'SOMS Material'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zsoms_material {
  key client    : abap.clnt not null;
  key material_id : abap.char(18) not null;
  description   : abap.char(40);
  unit          : abap.unit(3);
  @Semantics.amount.currencyCode : 'zsoms_material.currency_code'
  price         : abap.curr(11,2);
  currency_code : abap.cuky(5);
  @Semantics.quantity.unitOfMeasure : 'zsoms_material.unit'
  stock         : abap.quan(13,3);
}
