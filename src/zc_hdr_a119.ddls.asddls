@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Order Header Consumption View'
@Search.searchable: true
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_HDR_A119
  provider contract transactional_query
  as projection on ZI_HDR_A119
{
  key SalesDocument,
  SalesDocumentType,
  OrderReason,
  SalesOrganization,
  DistributionChannel,
  Division,
  @Search.defaultSearchElement: true
  SalesOffice,
  SalesGroup,
  @Semantics.amount.currencyCode: 'Currency'
  NetPrice,
  Currency,
  LocalCreatedBy,
  LocalCreatedAt,
  LocalLastChangedBy,
  LocalLastChangedAt,
  /* Associations */
  _salesitem : redirected to composition child ZC_ITM_A119
}
