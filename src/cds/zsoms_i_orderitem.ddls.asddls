@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SOMS Order Item Detail'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSOMS_I_ORDERITEM
  as select from zsoms_so_item as i
    inner join   zsoms_so_hdr   as h on h.order_id = i.order_id
    inner join   zsoms_material as m on m.material_id = i.material_id
{
  key i.order_id    as OrderId,
  key i.item_no     as ItemNo,
      h.customer_id as CustomerId,
      i.material_id as MaterialId,
      m.description as MaterialDescription,
      @Semantics.quantity.unitOfMeasure: 'Unit'
      i.quantity    as Quantity,
      i.unit        as Unit,
      @Semantics.amount.currencyCode: 'Currency'
      i.net_amount  as NetAmount,
      i.currency_code as Currency
}
