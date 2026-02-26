@EndUserText.label: 'File Stream'
define root abstract entity ZABS_FILE_A119 {
  @Semantics.largeObject: {
      mimeType: 'Mimetype',
      fileName: 'Filename',
      contentDispositionPreference: #INLINE
  }
  @EndUserText.label: 'Select Excel File'
  Attachment : abap.rawstring(0);

  @UI.hidden: true
  Mimetype   : abap.char(128);

  @UI.hidden: true
  Filename   : abap.char(128);
}
