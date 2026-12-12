@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SOMS Customer Sales Summary'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSOMS_I_CUSTSALES
  as select from zsoms_so_hdr   as h
    inner join   zsoms_customer as c on c.customer_id = h.customer_id
{
  key h.customer_id   as CustomerId,
      c.customer_name as CustomerName,
      h.currency_code as Currency,
      count(*)        as OrderCount,
      @Semantics.amount.currencyCode: 'Currency'
      sum( h.total_amount ) as TotalSales
}
group by h.customer_id, c.customer_name, h.currency_code
