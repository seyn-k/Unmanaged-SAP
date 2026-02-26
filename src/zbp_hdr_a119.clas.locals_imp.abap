CLASS lhc_SalesOrderHdr DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR SalesOrderHdr RESULT result.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR SalesOrderHdr RESULT result.
    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE SalesOrderHdr.
    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE SalesOrderHdr.
    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE SalesOrderHdr.
    METHODS read FOR READ
      IMPORTING keys FOR READ SalesOrderHdr RESULT result.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK SalesOrderHdr.
    METHODS rba_Salesitem FOR READ
      IMPORTING keys_rba FOR READ SalesOrderHdr\_salesitem
      FULL result_requested RESULT result LINK association_links.
    METHODS cba_Salesitem FOR MODIFY
      IMPORTING entities_cba FOR CREATE SalesOrderHdr\_salesitem.

    " Action for Excel Upload
    METHODS uploadExcel FOR MODIFY
      IMPORTING keys FOR ACTION SalesOrderHdr~uploadExcel RESULT result.
ENDCLASS.

CLASS lhc_SalesOrderHdr IMPLEMENTATION.
  METHOD get_instance_authorizations. ENDMETHOD.
  METHOD get_global_authorizations. ENDMETHOD.
  METHOD lock. ENDMETHOD.

  METHOD create.
    DATA: ls_sales_hdr TYPE ZHDR_A119.
    LOOP AT entities INTO DATA(ls_entities).
      ls_sales_hdr = CORRESPONDING #( ls_entities MAPPING FROM ENTITY ).
      IF ls_sales_hdr-salesdocument IS NOT INITIAL.
        SELECT FROM ZHDR_A119 FIELDS * WHERE salesdocument = @ls_sales_hdr-salesdocument
          INTO TABLE @DATA(lt_sales_hdr).

        IF sy-subrc NE 0.
          DATA(lo_util) = zcl_utl_a119=>get_instance( ).
          lo_util->set_hdr_value( EXPORTING im_sales_hdr = ls_sales_hdr
                                  IMPORTING ex_created = DATA(lv_created) ).
          IF lv_created EQ abap_true.
            APPEND VALUE #( %cid = ls_entities-%cid
                            salesdocument = ls_sales_hdr-salesdocument )
                   TO mapped-salesorderhdr.

            APPEND VALUE #( %cid = ls_entities-%cid
                            salesdocument = ls_sales_hdr-salesdocument
                            %msg = new_message(
                                     id = 'ZMK_SALES_MSG'
                                     number = 001
                                     v1 = 'Sales Order Creation Successful'
                                     severity = if_abap_behv_message=>severity-success ) )
                   TO reported-salesorderhdr.
          ENDIF.
        ELSE.
          APPEND VALUE #( %cid = ls_entities-%cid
                          salesdocument = ls_sales_hdr-salesdocument )
                 TO failed-salesorderhdr.

          APPEND VALUE #( %cid = ls_entities-%cid
                          salesdocument = ls_sales_hdr-salesdocument
                          %msg = new_message(
                                   id = 'ZMK_SALES_MSG'
                                   number = 001
                                   v1 = 'Duplicate Sales Order'
                                   severity = if_abap_behv_message=>severity-error ) )
                 TO reported-salesorderhdr.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    DATA: ls_sales_hdr TYPE ZHDR_A119.
    LOOP AT entities INTO DATA(ls_entities).
      ls_sales_hdr = CORRESPONDING #( ls_entities MAPPING FROM ENTITY ).
      IF ls_sales_hdr-salesdocument IS NOT INITIAL.
        SELECT FROM ZHDR_A119 FIELDS * WHERE salesdocument = @ls_sales_hdr-salesdocument
          INTO TABLE @DATA(lt_sales_hdr).

        IF sy-subrc EQ 0.
          DATA(lo_util) = zcl_utl_a119=>get_instance( ).
          lo_util->set_hdr_value( EXPORTING im_sales_hdr = ls_sales_hdr
                                  IMPORTING ex_created = DATA(lv_created) ).
          IF lv_created EQ abap_true.
            APPEND VALUE #( salesdocument = ls_sales_hdr-salesdocument )
                   TO mapped-salesorderhdr.

            APPEND VALUE #( salesdocument = ls_entities-salesdocument
                            %msg = new_message(
                                     id = 'ZMK_SALES_MSG'
                                     number = 001
                                     v1 = 'Sales Order Updation Successful'
                                     severity = if_abap_behv_message=>severity-success ) )
                   TO reported-salesorderhdr.
          ENDIF.
        ELSE.
          APPEND VALUE #( salesdocument = ls_sales_hdr-salesdocument )
                 TO failed-salesorderhdr.

          APPEND VALUE #( salesdocument = ls_sales_hdr-salesdocument
                          %msg = new_message(
                                   id = 'ZMK_SALES_MSG'
                                   number = 001
                                   v1 = 'Sales Order Not Found!'
                                   severity = if_abap_behv_message=>severity-error ) )
                 TO reported-salesorderhdr.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    TYPES: BEGIN OF ty_sales_hdr,
             salesdocument TYPE vbeln,
           END OF ty_sales_hdr.
    DATA ls_sales_hdr TYPE ty_sales_hdr.
    DATA(lo_util) = zcl_utl_a119=>get_instance( ).

    LOOP AT keys INTO DATA(ls_key).
      CLEAR ls_sales_hdr.
      ls_sales_hdr-salesdocument = ls_key-salesdocument.
      lo_util->set_hdr_t_deletion( EXPORTING im_sales_doc = ls_sales_hdr ).
      lo_util->set_hdr_deletion_flag( EXPORTING im_so_delete = abap_true ).

      APPEND VALUE #( salesdocument = ls_key-salesdocument
                      %msg = new_message(
                               id = 'ZMK_SALES_MSG'
                               number = 001
                               v1 = 'Order Deletion Successful'
                               severity = if_abap_behv_message=>severity-success ) )
             TO reported-salesorderhdr.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys INTO DATA(ls_key).
      SELECT SINGLE FROM ZHDR_A119 FIELDS * WHERE salesdocument = @ls_key-salesdocument
        INTO @DATA(ls_hdr).
      IF sy-subrc = 0.
        APPEND CORRESPONDING #( ls_hdr ) TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD rba_Salesitem.
    LOOP AT keys_rba INTO DATA(ls_key).
      SELECT FROM ZITM_A119 FIELDS * WHERE salesdocument = @ls_key-salesdocument
        INTO TABLE @DATA(lt_items).
      LOOP AT lt_items INTO DATA(ls_item).
        APPEND CORRESPONDING #( ls_item ) TO result.
        APPEND VALUE #( source-salesdocument = ls_key-salesdocument
                        target-salesdocument = ls_item-salesdocument
                        target-salesitemnumber = ls_item-salesitemnumber )
               TO association_links.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD cba_Salesitem.
    DATA ls_sales_itm TYPE ZITM_A119.
    LOOP AT entities_cba INTO DATA(ls_entities_cba).
      ls_sales_itm = CORRESPONDING #( ls_entities_cba-%target[ 1 ] ).
      IF ls_sales_itm-salesdocument IS NOT INITIAL AND ls_sales_itm-salesitemnumber IS NOT INITIAL.
        SELECT FROM ZITM_A119 FIELDS * WHERE salesdocument = @ls_sales_itm-salesdocument
            AND salesitemnumber = @ls_sales_itm-salesitemnumber
          INTO TABLE @DATA(lt_sales_itm).

        IF sy-subrc NE 0.
          DATA(lo_util) = zcl_utl_a119=>get_instance( ).
          lo_util->set_itm_value( EXPORTING im_sales_itm = ls_sales_itm
                                  IMPORTING ex_created = DATA(lv_created) ).
          IF lv_created EQ abap_true.
            APPEND VALUE #( %cid = ls_entities_cba-%target[ 1 ]-%cid
                            salesdocument = ls_sales_itm-salesdocument
                            salesitemnumber = ls_sales_itm-salesitemnumber )
                   TO mapped-salesorderitm.

            APPEND VALUE #( %cid = ls_entities_cba-%target[ 1 ]-%cid
                            salesdocument = ls_sales_itm-salesdocument
                            %msg = new_message(
                                     id = 'ZMK_SALES_MSG'
                                     number = 001
                                     v1 = 'Sales Item Creation Successful'
                                     severity = if_abap_behv_message=>severity-success ) )
                   TO reported-salesorderitm.
          ENDIF.
        ELSE.
          APPEND VALUE #( %cid = ls_entities_cba-%target[ 1 ]-%cid
                          salesdocument = ls_sales_itm-salesdocument
                          salesitemnumber = ls_sales_itm-salesitemnumber )
                 TO failed-salesorderitm.

          APPEND VALUE #( %cid = ls_entities_cba-%target[ 1 ]-%cid
                          salesdocument = ls_sales_itm-salesdocument
                          %msg = new_message(
                                   id = 'ZMK_SALES_MSG'
                                   number = 002
                                   v1 = 'Duplicate Sales Item'
                                   severity = if_abap_behv_message=>severity-error ) )
                 TO reported-salesorderitm.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD uploadExcel.
    " 1. Define all fields as STRING to avoid ASSIGN_TYPE_CONFLICT from XCO
    TYPES: BEGIN OF ty_excel_row,
             salesdocument       TYPE string,
             salesdocumenttype   TYPE string,
             orderreason         TYPE string,
             salesorganization   TYPE string,
             distributionchannel TYPE string,
             division            TYPE string,
             salesoffice         TYPE string,
             netprice            TYPE string,
             currency            TYPE string,
           END OF ty_excel_row.

    DATA lt_excel_data TYPE STANDARD TABLE OF ty_excel_row.
    DATA ls_new_hdr    TYPE zhdr_a119.
    DATA(lo_util)      = zcl_utl_a119=>get_instance( ).

    " 2. CHANGED: Loop through ALL keys instead of just reading INDEX 1
    LOOP AT keys INTO DATA(ls_key).
      DATA(lv_attachment) = ls_key-%param-_streamprop-Attachment.

      IF lv_attachment IS NOT INITIAL.
        TRY.
            " 3. Parse Excel using the XCO_CP_XLSX Cloud Framework
            DATA(lo_document) = xco_cp_xlsx=>document->for_file_content( lv_attachment )->read_access( ).
            DATA(lo_worksheet) = lo_document->get_workbook( )->worksheet->at_position( 1 ).

            DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to( )->get_pattern( ).

            " The framework will now safely write the Excel strings into our string table
            lo_worksheet->select( lo_pattern )->row_stream(
              )->operation->write_to( REF #( lt_excel_data )
              )->if_xco_xlsx_ra_operation~execute( ).

            " Remove the header row (assuming Row 1 in Excel has column titles)
            IF lines( lt_excel_data ) > 0.
              DELETE lt_excel_data INDEX 1.
            ENDIF.

            " 4. Loop through parsed data and push to your Unmanaged Buffer
            LOOP AT lt_excel_data INTO DATA(ls_row) WHERE salesdocument IS NOT INITIAL.
              CLEAR ls_new_hdr.
              ls_new_hdr-client              = sy-mandt.

              " ABAP handles string-to-data-element conversions perfectly here
              ls_new_hdr-salesdocument       = ls_row-salesdocument.
              ls_new_hdr-salesdocumenttype   = ls_row-salesdocumenttype.
              ls_new_hdr-orderreason         = ls_row-orderreason.
              ls_new_hdr-salesorganization   = ls_row-salesorganization.
              ls_new_hdr-distributionchannel = ls_row-distributionchannel.
              ls_new_hdr-division            = ls_row-division.
              ls_new_hdr-salesoffice         = ls_row-salesoffice.
              ls_new_hdr-netprice            = ls_row-netprice.
              ls_new_hdr-currency            = ls_row-currency.

              " Push to buffer
              lo_util->set_hdr_value( EXPORTING im_sales_hdr = ls_new_hdr
                                      IMPORTING ex_created   = DATA(lv_created) ).

              IF lv_created = abap_true.
                 " CHANGED: Create a UNIQUE %cid for every row so RAP doesn't overwrite them!
                 APPEND VALUE #( %cid = |{ ls_key-%cid }_{ ls_new_hdr-salesdocument }|
                                 salesdocument = ls_new_hdr-salesdocument )
                        TO mapped-salesorderhdr.
              ENDIF.
            ENDLOOP.

            " 5. Send Success Message to UI
            APPEND VALUE #( %cid = ls_key-%cid
                            %msg = new_message(
                                     id = 'ZMK_SALES_MSG'
                                     number = 001
                                     v1 = 'Excel Uploaded Successfully'
                                     severity = if_abap_behv_message=>severity-success ) )
                   TO reported-salesorderhdr.

          CATCH cx_root.
            " Send Error Message to UI if parsing fails
            APPEND VALUE #( %cid = ls_key-%cid
                            %msg = new_message(
                                     id = 'ZMK_SALES_MSG'
                                     number = 002
                                     v1 = 'Error processing Excel file'
                                     severity = if_abap_behv_message=>severity-error ) )
                   TO reported-salesorderhdr.
        ENDTRY.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
