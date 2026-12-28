&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12
&ANALYZE-RESUME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Procedure 
/*
Author: Lana - SSCorp
Template Name: DBO
Template Library: CSTDDK
Template Version: 1.04
*/
/* Template Definitions ---                                                 */
&SCOPED-DEFINE DBOName          boss008
&SCOPED-DEFINE DBOVersion       1.00.00.000

&SCOPED-DEFINE DBOTable         ss-nota-venda-item
&SCOPED-DEFINE DBOTempTable     tt-{&DBOTable}
&SCOPED-DEFINE DBOTableBuffer   bf-{&DBOTable}
&SCOPED-DEFINE DBOQuery         DBOQry

&SCOPED-DEFINE keyField1        nr-nota
&SCOPED-DEFINE keyField2        id-produto

DEF QUERY {&DBOQuery} FOR {&DBOTable} SCROLLING .
DEF TEMP-TABLE {&DBOTempTable} NO-UNDO LIKE {&DBOTable}
    FIELD r-rowid AS ROWID
    .
DEF TEMP-TABLE tt-constraint NO-UNDO
    FIELD livre_1       AS CHAR
    .
CREATE tt-constraint .

/* Datasul ERP Includes                                                     */
{include/i-prgvrs.i {&DBOName} {&DBOVersion}}

/* Template Includes                                                        */
{cstddk/include/dbocstDefinitions.i}

/* ***************************  Definitions  ***************************    */

/* Parameters Definitions ---                                               */

/* Local Variable Definitions ---                                           */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Procedure
&Scoped-define DB-AWARE no



/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Procedure
   Allow: 
   Frames: 0
   Add Fields to: Neither
   Other Settings: CODE-ONLY
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* DESIGN Window definition (used by the UIB) 
  CREATE WINDOW Procedure ASSIGN
         HEIGHT             = 14.54
         WIDTH              = 44.72.
/* END WINDOW DEFINITION */
                                                                        */
&ANALYZE-RESUME

 


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Procedure 


/* ***************************  Main Block  *************************** */
{cstddk/include/dbocstMainBlock.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&IF DEFINED(EXCLUDE-afterCreateRecord) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE afterCreateRecord Procedure 
PROCEDURE afterCreateRecord :
RUN piAtualizaTotalNota (INPUT {&DBOTempTable}.nr-nota) .

RETURN "OK":U . 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

&IF DEFINED(EXCLUDE-afterDeleteRecord) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE afterDeleteRecord Procedure 
PROCEDURE afterDeleteRecord :
RUN piAtualizaTotalNota (INPUT {&DBOTempTable}.nr-nota) .

RETURN "OK":U .

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

&IF DEFINED(EXCLUDE-afterUpdateRecord) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE afterUpdateRecord Procedure 
PROCEDURE afterUpdateRecord :
RUN piAtualizaTotalNota (INPUT {&DBOTempTable}.nr-nota) .

RETURN "OK":U .

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

&IF DEFINED(EXCLUDE-beforeCreateRecord) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE beforeCreateRecord Procedure 
PROCEDURE beforeCreateRecord :
ASSIGN {&DBOTempTable}.vl-total = 
       {&DBOTempTable}.qt-produto *
       {&DBOTempTable}.vl-unitario .

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

&IF DEFINED(EXCLUDE-beforeUpdateRecord) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE beforeUpdateRecord Procedure 
PROCEDURE beforeUpdateRecord :
ASSIGN {&DBOTempTable}.vl-total = 
       {&DBOTempTable}.qt-produto *
       {&DBOTempTable}.vl-unitario .

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

&IF DEFINED(EXCLUDE-openQueryMain) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE openQueryMain Procedure 
PROCEDURE openQueryMain :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
OPEN QUERY {&DBOQuery} FOR EACH {&DBOTable} NO-LOCK INDEXED-REPOSITION .
/**/
RETURN "OK":U .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

&IF DEFINED(EXCLUDE-piAtualizaTotalNota) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE piAtualizaTotalNota Procedure 
PROCEDURE piAtualizaTotalNota :
DEF INPUT PARAM pNrNota AS INT NO-UNDO .

DEF VAR deTotal AS DEC NO-UNDO .

FOR EACH ss-nota-venda-item FIELDS(vl-total) NO-LOCK
    WHERE ss-nota-venda-item.nr-nota = pNrNota
    :
    ASSIGN deTotal = deTotal + ss-nota-venda-item.vl-total .
END.

FIND FIRST ss-nota-venda EXCLUSIVE-LOCK
    WHERE ss-nota-venda.nr-nota = pNrNota
    NO-ERROR.
IF AVAIL ss-nota-venda THEN DO:
    ASSIGN ss-nota-venda.vl-total = deTotal .
    FIND CURRENT ss-nota-venda NO-LOCK .
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

&IF DEFINED(EXCLUDE-validateRecord) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE validateRecord Procedure 
PROCEDURE validateRecord :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER p-type  AS CHAR NO-UNDO .

/*Chave Duplicada*/
IF p-type = "Create":U THEN DO:
    IF CAN-FIND(FIRST {&DBOTable} OF {&DBOTempTable}) 
    THEN DO:
        RUN insertErrorManual IN THIS-PROCEDURE
            (INPUT 8 , INPUT "EMS":U , INPUT "ERROR":U , INPUT "":U ,
             INPUT "J† existe um registro com a chave informada":U , 
             INPUT "":U ) 
            .
    END.
END.

/*Relacionamentos com chave externa*/
IF p-type = "Create":U OR p-type = "Update":U THEN DO:
    IF NOT CAN-FIND(
        FIRST ss-nota-venda NO-LOCK
        WHERE ss-nota-venda.nr-nota = {&DBOTempTable}.nr-nota)
    THEN DO:
        RUN insertErrorManual IN THIS-PROCEDURE(
            INPUT 17242 , INPUT "EMS":U , INPUT "ERROR":U , INPUT "":U ,
            INPUT "Nota n∆o encontrada.":U , INPUT "Verificar no programa cscd_venda_a.":U )
            .
    END.

    IF NOT CAN-FIND(
        FIRST ss-produto NO-LOCK
        WHERE ss-produto.id-produto = {&DBOTempTable}.id-produto)
    THEN DO:
        RUN insertErrorManual IN THIS-PROCEDURE(
            INPUT 17242 , INPUT "EMS":U , INPUT "ERROR":U , INPUT "":U ,
            INPUT "Produto n∆o encontrado.":U , INPUT "Verificar no programa cscd_venda_a":U )
            .
    END.

    IF {&DBOTempTable}.qt-produto <= 0 THEN DO:
        RUN insertErrorManual IN THIS-PROCEDURE(
            INPUT 17242 , INPUT "EMS":U , INPUT "ERROR":U , INPUT "":U ,
            INPUT "Quantidade inv†lida.":U , INPUT "A quantidade deve ser maior que zero.":U )
            .
    END.
END.

/*Relacionamentos com filhos*/
IF p-type = "Delete":U THEN DO:
    /*
    IF CAN-FIND(FIRST jrx_pct_conta_cta_ctbl OF {&DBOTempTable}) 
    THEN DO:
        RUN insertErrorManual IN THIS-PROCEDURE
            (INPUT 17242 , INPUT "EMS":U , INPUT "ERROR":U , INPUT "":U ,
             INPUT "Registro possui relaá‰es ativas com Contas Cont†beis do Pacote de Contas":U , 
             INPUT "Tabela: jrx_pct_conta_cta_ctbl":U ) 
            .
    END.
    */
END.

/**/
IF CAN-FIND(FIRST RowErrors WHERE RowErrors.ErrorSubType = "ERROR") THEN RETURN "NOK":U .
RETURN "OK":U .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

