CLASS lhc_SalesOrderItem DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE SalesOrderItm.
    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE SalesOrderItm.
    METHODS read FOR READ
      IMPORTING keys FOR READ SalesOrderItm RESULT result.
    METHODS rba_Salesheader FOR READ
      IMPORTING keys_rba FOR READ SalesOrderItm\_salesheader
      FULL result_requested RESULT result LINK association_links.
ENDCLASS.

CLASS lhc_SalesOrderItem IMPLEMENTATION.
  METHOD update.
    DATA: ls_sales_itm TYPE ZITM_A119.
    LOOP AT entities INTO DATA(ls_entities).
      ls_sales_itm = CORRESPONDING #( ls_entities MAPPING FROM ENTITY ).
      IF ls_sales_itm-salesdocument IS NOT INITIAL.
        SELECT FROM ZITM_A119 FIELDS * WHERE salesdocument = @ls_sales_itm-salesdocument
            AND salesitemnumber = @ls_sales_itm-salesitemnumber
          INTO TABLE @DATA(lt_sales_itm).

        IF sy-subrc EQ 0.
          DATA(lo_util) = zcl_utl_a119=>get_instance( ).
          lo_util->set_itm_value( EXPORTING im_sales_itm = ls_sales_itm
                                  IMPORTING ex_created = DATA(lv_created) ).
          IF lv_created EQ abap_true.
            APPEND VALUE #( salesdocument = ls_sales_itm-salesdocument
                            salesitemnumber = ls_sales_itm-salesitemnumber )
                   TO mapped-salesorderitm.

            APPEND VALUE #( salesdocument = ls_entities-salesdocument
                            salesitemnumber = ls_entities-salesitemnumber
                            %msg = new_message(
                                     id = 'ZMK_SALES_MSG'
                                     number = 001
                                     v1 = 'Sales Item Updation Successful'
                                     severity = if_abap_behv_message=>severity-success ) )
                   TO reported-salesorderitm.
          ENDIF.
        ELSE.
          APPEND VALUE #( salesdocument = ls_sales_itm-salesdocument
                          salesitemnumber = ls_sales_itm-salesitemnumber )
                 TO failed-salesorderitm.

          APPEND VALUE #( salesdocument = ls_sales_itm-salesdocument
                          salesitemnumber = ls_sales_itm-salesitemnumber
                          %msg = new_message(
                                   id = 'ZMK_SALES_MSG'
                                   number = 001
                                   v1 = 'Item Not Found'
                                   severity = if_abap_behv_message=>severity-error ) )
                 TO reported-salesorderitm.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    " FIX: Reference the type directly from the utility class
    DATA ls_sales_itm TYPE zcl_utl_a119=>ty_sales_item.
    DATA(lo_util) = zcl_utl_a119=>get_instance( ).

    LOOP AT keys INTO DATA(ls_key).
      CLEAR ls_sales_itm.
      ls_sales_itm-salesdocument = ls_key-salesdocument.
      ls_sales_itm-salesitemnumber = ls_key-SalesItemnumber.
      lo_util->set_itm_t_deletion( im_sales_itm_info = ls_sales_itm ).

      APPEND VALUE #( salesdocument = ls_key-salesdocument
                      salesitemnumber = ls_key-SalesItemnumber
                      %msg = new_message(
                               id = 'ZMK_SALES_MSG'
                               number = 001
                               v1 = 'Sales Item Deletion Successful'
                               severity = if_abap_behv_message=>severity-success ) )
             TO reported-salesorderitm.
    ENDLOOP.
  ENDMETHOD.

  METHOD read. ENDMETHOD.
  METHOD rba_Salesheader. ENDMETHOD.
ENDCLASS.
