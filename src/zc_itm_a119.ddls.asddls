@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Order Item Consumption View'
@Search.searchable: true
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_ITM_A119
  as projection on ZI_ITM_A119
{
  key SalesDocument,
  key SalesItemnumber,
  @Search.defaultSearchElement: true
  Material,
  Plant,
  @Semantics.quantity.unitOfMeasure: 'Quantityunits'
  Quantity,
  Quantityunits,
  LocalCreatedBy,
  LocalCreatedAt,
  LocalLastChangedBy,
  LocalLastChangedAt,
  /* Associations */
  _salesHeader : redirected to parent ZC_HDR_A119
}
