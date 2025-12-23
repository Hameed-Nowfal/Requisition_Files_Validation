USE [QAOpenPODB]
--SELECT * FROM PR_Split_Export
 
ALTER VIEW vw_PR_Split_Export_Validation AS
(
SELECT
 
"PR_S"."Requisition_Number" AS "Requisition_Number",
ROW_NUMBER() OVER (PARTITION BY "PR_L"."Requisition_Number" ORDER BY "PR_L"."Requisition_Number", "PR_L".RequiresServiceEntry DESC, "PR_L".Line_Number, "PR_L".ParentLineNumber) AS SequenceNumber,
--ROW_NUMBER() OVER (PARTITION BY "PR_S"."Requisition_Number", "PR_S"."Line_Number", "PR_S"."NumberInCollection" ORDER BY "PR_S".Requisition_Number, "PR_S"."Line_Number", "PR_S"."NumberInCollection") AS Line_Number,
 --"PR_L_With_Seq_Line"."New_Line_Number" AS "Line_Number",
"PR_Line_Export_WithSeqLines".SequenceLine AS SequenceLine,
"PR_S"."Line_Number" AS "Line_Number",
"PR_S"."NumberInCollection" AS "NumberInCollection",
"PR_S"."Percentage" AS "Percentage",
"PR_S"."Quantity" AS "Quantity",
"PR_S"."Amount" AS "Amount",
"PR_H"."CompanyCode" AS "ProcurementUnit",									-- Populating value based on Header's CompanyCode as per mapping pemplate
"PR_H"."CompanyCode" AS "CompanyCode",										-- Populating value based on Header's CompanyCode as per mapping pemplate
"PR_S"."GeneralLedger" AS "GeneralLedger",
"PR_S"."CostCenter" AS "CostCenter",
CASE
    WHEN "PR_L"."Account_Assignment" IN ('V') THEN ''
    WHEN "PR_L"."Account_Assignment" IN ('P','A') THEN "PR_S"."WBSElement"
    ELSE 'UnknownError'
END AS "WBSElement",														-- Populating Blank for 'V' and Actual value for 'P','A'
'' AS "cus_BudgetWBS.UniqueName",											-- We are hardcoding this instead of using "PR_s"."cus_BudgetWBS.UniqueName"
'' AS "Asset",																-- We are hardcoding this instead of using "PR_s"."Asset"
'' AS "SubNumber",															-- We are hardcoding this instead of using "PR_s"."SubNumber"
 
'***S_Field_Validations->' AS "***S_Field_Validations->",

--TO BE REFINED
/*CASE 
	WHEN "PR_S"."Requisition_Number" IN ('') OR "PR_S"."Line_Number" IN ('') OR "PR_S"."NumberInCollection" IN ('') THEN 'blank'
	WHEN "PR_L"."Requisition_Number" NOT IN ('') AND "PR_L"."Line_Number" NOT IN ('') AND "PR_S"."NumberInCollection" NOT IN ('') THEN
		CASE
			WHEN "PR_S_With_ReqNo_LineNo_NoInCol_Combo_Count"."ReqNo_LineNo_NoInCol_Combo_Count" = 1 THEN ''
			WHEN "PR_S_With_ReqNo_LineNo_NoInCol_Combo_Count"."ReqNo_LineNo_NoInCol_Combo_Count" > 1 THEN 'Duplicate'
			ELSE 'Unknown'
		END
	ELSE 'UnknownError'
END AS "01.IsReqNumLinNumNoInColComboValid?",
*/
CASE
	WHEN "PR_H"."Requisition_Number" IS NULL THEN 'Header Missing'
	WHEN "PR_H"."Requisition_Number" IS NOT NULL THEN ''
	ELSE 'Unknown'
END AS "02.IsSplitHasValidHeader?",


CASE
	WHEN "PR_L"."Requisition_Number" IS NULL THEN 'Line Missing'
	WHEN "PR_L"."Requisition_Number" IS NOT NULL THEN ''
	ELSE 'Unknown'
END AS "03.IsSplitHasValidLine?",


CASE
    WHEN "GL"."SAKNR" IS NULL THEN 'GLInvalid'
    WHEN "GL"."SAKNR" IS NOT NULL THEN 
		CASE
			WHEN "vw_MGToGL"."LeftKey2" IS NULL THEN 'MG-GL Combo Invalid'
			WHEN "vw_MGToGL"."LeftKey2" IS NOT NULL THEN ''
			ELSE 'unknown'
		END
    ELSE 'UnknownError'
END AS "04.GLValid?",
 
CASE
    WHEN "CoCe"."KOSTL" IS NULL THEN 'CoCeInactive'
    WHEN "CoCe"."KOSTL" IS NOT NULL AND "PR_H"."CompanyCode" <> "CoCe".BUKRS THEN 'CoCe_CompCode_Combo_Invalid'
    WHEN "CoCe"."KOSTL" IS NOT NULL AND "PR_H"."CompanyCode" = "CoCe".BUKRS THEN ''
    ELSE 'UnknownError'
END AS "05.CostCenterValid?",
 
CASE
    WHEN "PR_L"."Account_Assignment" IN ('V') THEN ''
    WHEN "PR_L"."Account_Assignment" IN ('P','A') THEN
        CASE
            WHEN ("WBSE"."POSID" IS NOT NULL) AND ("PR_S"."CostCenter" = "WBSE"."cus_CostCenter") AND ("PR_S"."CompanyCode" = "WBSE"."cus_CostCenter_COMP_CODE") AND ("WBSE"."cus_CostCenter_COMP_CODE" IS NOT NULL) THEN ''
            WHEN "PR_S"."WBSElement" IN ('') THEN 'Blank'
            WHEN "WBSE"."POSID" IS NULL THEN 'WBSInactive'
            WHEN "WBSE"."POSID" IS NOT NULL AND "PR_S"."CostCenter" <> "WBSE"."cus_CostCenter" THEN 'WBS_CoCe_Combo_Invalid'
            WHEN "WBSE"."POSID" IS NOT NULL AND "PR_S"."CompanyCode" <> "WBSE"."cus_CostCenter_COMP_CODE" THEN 'WBS_CC_Combo_Invalid_In_WBSEx'
            WHEN "WBSE"."POSID" IS NOT NULL AND "WBSE"."cus_CostCenter_COMP_CODE" IS NULL THEN 'WBS_CC_Combo_Invalid_In_CCWBSEx'
            ELSE 'UnknownError'
        END
    ELSE 'UnknownError'
END AS "06.WBSValid"
 
FROM
"PR_Split_Export" AS "PR_S"
 
LEFT JOIN
		PR_Header_Export AS PR_H
		ON "PR_H"."Requisition_Number" = "PR_S"."Requisition_Number"


LEFT JOIN 
    PR_Line_Export AS PR_L
    ON (
        -- Join condition for Parent Lines: 5 characters in A.Concatenated_Legacy_Line matches B.Line_Number 
        (LEN(PR_S.LegacyLine_Number) = 5 AND PR_S.LegacyLine_Number = PR_L.Line_Number AND "PR_L"."Requisition_Number" = "PR_S"."Requisition_Number")
        OR
        -- Join condition for Child Lines: Splitting the concatenated value in A to match B.Line_Number and B.Parent_Line_Number
        (LEN(PR_S.LegacyLine_Number) = 19 AND 
         LEFT(PR_S.LegacyLine_Number, 5) = PR_L.ParentLineNumber AND
         SUBSTRING(PR_S.LegacyLine_Number, 7, 10) = PR_L.Line_Number AND "PR_L"."Requisition_Number" = "PR_S"."Requisition_Number")
    )

LEFT JOIN
(
SELECT
PR_L.Requisition_Number,
PR_L.Line_Number,
PR_L.ParentLineNumber,
PR_L.RequiresServiceEntry,
ROW_NUMBER() OVER (PARTITION BY "PR_L"."Requisition_Number" ORDER BY "PR_L".Requisition_Number, "PR_L".RequiresServiceEntry DESC, "PR_L".Line_Number, "PR_L".ParentLineNumber) AS SequenceLine
 
FROM
PR_Line_Export AS PR_L
) As PR_Line_Export_WithSeqLines
ON (
        -- Join condition for Parent Lines: 5 characters in A.Concatenated_Legacy_Line matches B.Line_Number 
        (LEN(PR_S.LegacyLine_Number) = 5 AND PR_S.LegacyLine_Number = PR_Line_Export_WithSeqLines.Line_Number AND "PR_Line_Export_WithSeqLines"."Requisition_Number" = "PR_S"."Requisition_Number")
        OR
        -- Join condition for Child Lines: Splitting the concatenated value in A to match B.Line_Number and B.Parent_Line_Number
        (LEN(PR_S.LegacyLine_Number) = 19 AND 
         LEFT(PR_S.LegacyLine_Number, 5) = PR_Line_Export_WithSeqLines.ParentLineNumber AND
         SUBSTRING(PR_S.LegacyLine_Number, 7, 10) = PR_Line_Export_WithSeqLines.Line_Number AND "PR_Line_Export_WithSeqLines"."Requisition_Number" = "PR_S"."Requisition_Number")
 )


/*LEFT JOIN
		PR_Line_Export AS PR_L
		ON "PR_L"."Requisition_Number" = "PR_S"."Requisition_Number"
		AND
		"PR_L"."Line_Number" = "PR_S"."Line_Number"
*/
/*
LEFT JOIN
		vw_PR_Line_Export_Validation AS PR_L_V
		ON "PR_L_V"."Requisition_Number" = "PR_S"."Requisition_Number"
		AND
		"PR_L_V"."Line_Number" = "PR_S"."Line_Number"
*/
/*LEFT JOIN
        (
		SELECT
		
		"PR_L"."Requisition_Number" AS "Requisition_Number",
		"PR_L"."RequiresServiceEntry" AS "RequiresServiceEntry",
		"PR_L"."ParentLineNumber" AS "ParentLineNumber",
		"PR_L"."Line_Number" AS "Legacy_Line_Number",
		ROW_NUMBER() OVER (PARTITION BY "PR_L"."Requisition_Number" ORDER BY "PR_L".Requisition_Number, "PR_L".RequiresServiceEntry DESC, "PR_L".Line_Number, "PR_L".ParentLineNumber) AS "New_Line_Number"
		

		FROM
		PR_Line_Export AS "PR_L"
		) AS PR_L_With_Seq_Line
		ON
		"PR_L_With_Seq_Line".Requisition_Number= "PR_S".Requisition_Number
		AND
		"PR_L_With_Seq_Line".Legacy_Line_Number = "PR_S".Line_Number 
*/		
 
--TO BE REFINED: Adding Below Select Query as Temp Table and Left Joining to main Query to check Requisition_Number + Line_Number + NumberInCollection combo count/Uniqueness
/*LEFT JOIN
		(
		SELECT
			"Requisition_Number",
			"Line_Number",
			"NumberInCollection",
			COUNT(CONCAT("Requisition_Number","Line_Number","NumberInCollection")) AS "ReqNo_LineNo_NoInCol_Combo_Count"
		FROM
			"PR_Split_Export" AS "PR_S"
		GROUP BY
			"Requisition_Number",
			"line_Number",
			"NumberInCollection"
		) AS "PR_S_With_ReqNo_LineNo_NoInCol_Combo_Count"
		ON
		"PR_S_With_ReqNo_LineNo_NoInCol_Combo_Count"."Requisition_Number" = "PR_S"."Requisition_Number"
		AND
		"PR_S_With_ReqNo_LineNo_NoInCol_Combo_Count"."Line_Number" = "PR_S"."Line_Number"
		AND
		"PR_S_With_ReqNo_LineNo_NoInCol_Combo_Count"."NumberInCollection" = "PR_S"."NumberInCollection"
*/ 
LEFT JOIN
		GeneralLedgerExport AS "GL"
		ON
		"PR_S"."GeneralLedger" = "GL"."SAKNR"
		AND
		"PR_S"."CompanyCode" = "GL"."BUKRS"

LEFT JOIN
		vw_RelEntry_MaterialGroupToGLMapping AS "vw_MGToGL"
		ON
		"vw_MGToGL"."LeftKey2" = "PR_H"."CompanyCode"
		AND
		"vw_MGToGL"."RightKey1" = "PR_L"."Commodity_Code"
		AND
		"vw_MGToGL"."LeftKey1" = "PR_S"."GeneralLedger"
		AND
		"vw_MGToGL"."LeftId" = "PR_L"."Commodity_Code"
		AND
		CONCAT("PR_S"."GeneralLedger",':',"PR_H"."CompanyCode") =  "vw_MGToGL"."RightId"
 
LEFT JOIN
		CostCenterExport AS "CoCe"
		ON
		"PR_S"."CostCenter" = "CoCe"."KOSTL"

LEFT JOIN
(
Select DISTINCT POSID, cus_CostCenter_COMP_CODE, cus_CostCenter
FROM
WBSElementExport
) AS WBSE
ON
PR_S.WBSElement = WBSE.POSID
AND
PR_S.CompanyCode = WBSE.cus_CostCenter_COMP_CODE

)

/* 
LEFT JOIN
		WBSElementExport AS "WBS"
		ON
		"PR_S"."WBSElement" = "WBS"."POSID"

*/

/*
OUTER APPLY
		(
		SELECT TOP 1 
		*
		FROM 
		WBSElementExport 
		WHERE 
		"PR_S"."WBSElement" = WBSElementExport."POSID"
		) WBS
*/
/* 
LEFT JOIN
		CompanyCodeWBSComboExport AS "CC_WBS"
		ON
		"PR_S"."WBSElement" = "CC_WBS"."POSID"
		AND
		"PR_H"."CompanyCode" = "CC_WBS"."PBUKR"
)

*/

/*OUTER APPLY
		(
		SELECT TOP 1 *
		FROM 
		CompanyCodeWBSComboExport CC_WBS
		WHERE 
		"PR_S"."WBSElement" = "CC_WBS"."POSID"
		AND
		"PR_H"."CompanyCode" = "CC_WBS"."PBUKR"
		) "CC_WBS" 
 
*/





ALTER VIEW vw_PR_Split_Export_Validation_With_ErrorColumns AS
(
SELECT 
CONCAT
(
    --CASE WHEN "01.IsReqNumLinNumNoInColComboValid?" IN ('') THEN '' ELSE '01.IsReqNumLinNumNoInColComboValid?' END,
      CASE WHEN "02.IsSplitHasValidHeader?" IN ('') THEN '' ELSE '02.IsSplitHasValidHeader?' END,
      CASE WHEN "03.IsSplitHasValidLine?" IN ('') THEN '' ELSE '03.IsSplitHasValidLine?' END,
      CASE WHEN "04.GLValid?" IN ('') THEN '' ELSE '04.GLValid?' END,
      CASE WHEN "05.CostCenterValid?" IN ('') THEN '' ELSE '05.CostCenterValid?' END,
      CASE WHEN "06.WBSValid" IN ('') THEN '' ELSE '06.WBSValid' END
)
AS "S_ERROR_Columns", 
*
 
FROM vw_PR_Split_Export_Validation
)
 
SELECT
*
FROM vw_PR_Split_Export_Validation_With_ErrorColumns

WHERE Requisition_Number NOT IN
(
    SELECT Requisition_Number FROM vw_PR_Header_Export_Validation_With_ErrorColumns WHERE "H_ERROR_Columns" <> ''
    UNION
    SELECT Requisition_Number FROM vw_PR_Line_Export_Validation_With_ErrorColumns WHERE "L_ERROR_Columns" <> ''
    UNION
    SELECT Requisition_Number FROM vw_PR_Split_Export_Validation_With_ErrorColumns WHERE "S_ERROR_Columns" <> ''
)
 
ORDER BY Requisition_Number, SequenceLine, NumberInCollection
 
