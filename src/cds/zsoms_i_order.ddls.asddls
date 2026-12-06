@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SOMS Sales Order Report'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSOMS_I_ORDER
  as select from zsoms_so_hdr as h
    inner join   zsoms_customer as c on c.customer_id = h.customer_id
{
  key h.order_id      as OrderId,
      h.customer_id   as CustomerId,
      c.customer_name as CustomerName,
      h.order_date    as OrderDate,
      h.delivery_date as DeliveryDate,
      h.status        as Status,
      @Semantics.amount.currencyCode: 'Currency'
      h.total_amount  as TotalAmount,
      h.currency_code as Currency,
      h.created_by    as CreatedBy
}
