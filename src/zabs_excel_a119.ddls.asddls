@EndUserText.label: 'Action Param for Uploading Excel'
define root abstract entity ZABS_EXCEL_A119
{
  @UI.hidden: true
  Dummy       : abap_boolean;

  _StreamProp : association [1] to ZABS_FILE_A119 on 1 = 1;
}
