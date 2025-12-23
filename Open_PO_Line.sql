USE [QAOpenPODB]
--SELECT * FROM "PR_Line_Export"
 
ALTER VIEW vw_PR_Line_Export_Validation AS
(
SELECT
 
"PR_L"."Requisition_Number" AS "Requisition_Number",
ROW_NUMBER() OVER (PARTITION BY "PR_L"."Requisition_Number" ORDER BY "PR_L".Requisition_Number, "PR_L".RequiresServiceEntry DESC, "PR_L".Line_Number, "PR_L".ParentLineNumber) AS Line_Number,
"PR_L"."Line_Number" AS "Legacy_Line_Number",
"PR_L"."Item_Description" AS "Item_Description",
"PR_L"."Item_Category" AS "Item_Category",

CASE
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE') THEN 'TRUE'
	WHEN "PR_L"."RequiresServiceEntry" IN ('FALSE','') THEN ''
	ELSE 'unknown'
END AS "RequiresServiceEntry",							-- Adding the Case statement to replace "FALSE" with blanks

"PR_L"."ServiceChild" AS "ServiceChild",									
PR_L_With_Seq_Line.New_Line_Number AS "ParentLineNumber",
--"PR_L"."ParentLineNumber" AS "ParentLineNumber",

CASE
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') THEN ''
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE') THEN
		CASE
			WHEN "PR_L"."ServiceStartDate" IS NULL OR "PR_L"."ServiceStartDate" = '' THEN 'Invalid: Blank/NULL'
			WHEN LEN("PR_L"."ServiceStartDate") <> 8 THEN 'Invalid: Not 8 characters'
			WHEN ISNUMERIC("PR_L"."ServiceStartDate") = 0 THEN 'Invalid: Not numeric'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_L"."ServiceStartDate", 1, 4) + '-' + 
				SUBSTRING("PR_L"."ServiceStartDate", 5, 2) + '-' + 
				SUBSTRING("PR_L"."ServiceStartDate", 7, 2)) IS NULL THEN 'Invalid: Not a valid date'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_L"."ServiceStartDate", 1, 4) + '-' + 
				SUBSTRING("PR_L"."ServiceStartDate", 5, 2) + '-' + 
				SUBSTRING("PR_L"."ServiceStartDate", 7, 2)) IS NOT NULL
				THEN FORMAT(
						CONVERT(DATETIME, 
							SUBSTRING("PR_L"."ServiceStartDate", 1, 4) + '-' + 
							SUBSTRING("PR_L"."ServiceStartDate", 5, 2) + '-' + 
							SUBSTRING("PR_L"."ServiceStartDate", 7, 2)), 'ddd MMM dd HH:mm:ss ''IST'' yyyy') 
			ELSE 'unknown'
		END
	ELSE 'unknown'
END AS "ServiceStartDate",								-- Converting Date from YYYYMMDD to ddd MMM dd HH:mm:ss ''IST'' yyyy Format

CASE
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') THEN ''
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE') THEN
		CASE
			WHEN "PR_L"."ServiceEndDate" IS NULL OR "PR_L"."ServiceEndDate" = '' THEN 'Invalid: Blank/NULL'
			WHEN LEN("PR_L"."ServiceEndDate") <> 8 THEN 'Invalid: Not 8 characters'
			WHEN ISNUMERIC("PR_L"."ServiceEndDate") = 0 THEN 'Invalid: Not numeric'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_L"."ServiceEndDate", 1, 4) + '-' + 
				SUBSTRING("PR_L"."ServiceEndDate", 5, 2) + '-' + 
				SUBSTRING("PR_L"."ServiceEndDate", 7, 2)) IS NULL THEN 'Invalid: Not a valid date'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_L"."ServiceEndDate", 1, 4) + '-' + 
				SUBSTRING("PR_L"."ServiceEndDate", 5, 2) + '-' + 
				SUBSTRING("PR_L"."ServiceEndDate", 7, 2)) IS NOT NULL
				THEN FORMAT(
						CONVERT(DATETIME, 
							SUBSTRING("PR_L"."ServiceEndDate", 1, 4) + '-' + 
							SUBSTRING("PR_L"."ServiceEndDate", 5, 2) + '-' + 
							SUBSTRING("PR_L"."ServiceEndDate", 7, 2)), 'ddd MMM dd HH:mm:ss ''IST'' yyyy') 
			ELSE 'unknown'
		END
	ELSE 'unknown'
END AS "ServiceEndDate",								-- Converting Date from YYYYMMDD to ddd MMM dd HH:mm:ss ''IST'' yyyy Format
"PR_L"."Currency" AS "Currency",
"PR_L"."Unit_Price" AS "Unit_Price",
"PR_L"."Quantity" AS "Quantity",
"PR_L"."Unit_Of_Measure" AS "Unit_Of_Measure",
CASE
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') THEN ''
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE') THEN "PR_L"."Unit_Price"
	ELSE 'unknown'
END AS "ExpectedAmount",
--"PR_L"."ExpectedAmount" AS "ExpectedAmount",
CASE
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') THEN ''
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE') THEN "PR_L"."Currency"
	ELSE 'unknown'
END AS "ExpectedAmountCurrency",
--"PR_L"."ExpectedAmountCurrency" AS "ExpectedAmountCurrency",
CASE
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') THEN ''
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE') THEN TRY_CONVERT(VARCHAR(50),TRY_CONVERT(DECIMAL(20,2),"PR_L".Unit_Price) + "PR_L_With_Sum_ChildAmt".Sum_ChildAmt)
	ELSE 'unknown'
END AS "MaximumAmount",
--"PR_L"."MaximumAmount" AS "MaximumAmount",
CASE
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') THEN ''
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE') THEN "PR_L"."Currency"
	ELSE 'unknown'
END AS "MaximumAmountCurrency",
--"PR_L"."MaximumAmountCurrency" AS "MaximumAmountCurrency",
'' AS "OverallLimit.Amount",							-- We are hardcoding this instead of using "PR_L"."OverallLimit.Amount"
'' AS "OverallLimit.Currency.UniqueName",				-- We are hardcoding this instead of using "PR_L"."OverallLimit.Currency.UniqueName"
"PR_L"."Purch_Org" AS "Purch_Org",
"PR_L"."Commodity_Code" AS "Commodity_Code",
"PR_L"."Account_Assignment" AS "Account_Assignment",
"PR_L"."Account_Type" AS "Account_Type",
"PR_L"."cus_MatGrpSubCat.UniqueName" AS "cus_MatGrpSubCat.UniqueName",
"PR_L"."Supplier" AS "Supplier",
"PR_L"."Supplier_Location" AS "Supplier_Location",
"PR_L"."Supplier_Location" AS "Contact_Id",				-- Populating value same as "Supplier_Location"
"PR_L"."DeliverTo" AS "DeliverTo",
"PR_L"."ShipTo" AS "ShipTo",
"PR_L"."ShipTo" AS "BillTo",							-- Populating value same as "ShipTo"
"PR_L"."SplitAccountingType" AS "SplitAccountingType",
"PR_L"."Comment" AS "Comment",
'FALSE' AS "ExternalComment",							-- We are hardcoding this instead of using "PR_L"."ExternalComment"
'custom' AS "Domain",									-- We are hardcoding this instead of using "PR_L"."Domain"
CASE
	WHEN "PR_L"."ParentLineNumber" IN ('') THEN CONCAT('Line No.: ',"PR_L"."Line_Number",' Parent Line No.: NA')
	WHEN "PR_L"."ParentLineNumber" NOT IN ('') THEN CONCAT('Line No.: ',"PR_L"."Line_Number",' Parent Line No.: ',"PR_L"."ParentLineNumber")
	ELSE 'Unknown'
END AS "ItemPartNo",									-- We are Using this field to capture Legacy Line/Parent Line numbers
'' AS "ManPartNo",										-- We are hardcoding this instead of using "PR_L"."ManPartNo"
'New' AS "Operation",									-- We are hardcoding this instead of using "PR_L"."Operation"
 
'***L_Field_Validations->' AS "***L_Field_Validations->",
 
CASE 
	WHEN "PR_L"."Requisition_Number" IN ('') OR "PR_L"."Line_Number" IN ('') THEN 'blank'
	WHEN "PR_L"."Requisition_Number" NOT IN ('') AND "PR_L"."Line_Number" NOT IN ('') THEN
		CASE
			WHEN PR_L_With_ReqNo_LineNo_Combo_Count.ReqNo_LineNo_Combo_Count = 1 THEN ''
			WHEN PR_L_With_ReqNo_LineNo_Combo_Count.ReqNo_LineNo_Combo_Count > 1 THEN 'Duplicate'
			ELSE 'Unknown'
		END
	ELSE 'UnknownError'
END AS "01.IsReqNumLinNumComboValid?",

CASE
	WHEN "PR_H"."Requisition_Number" IS NULL THEN 'Header Missing'
	WHEN "PR_H"."Requisition_Number" IS NOT NULL THEN ''
	ELSE 'Unknown'
END AS "02.IsLineHasValidHeader?",

CASE
	WHEN "PR_L"."SplitAccountingType" IN ('_Percentage') AND "PR_Split_Consolidation"."Total_Percentage" <> 100 THEN 'Invalid Split Total %'
	WHEN "PR_L"."SplitAccountingType" IN ('_Quantity') AND "PR_Split_Consolidation"."Total_Quantity" <>  TRY_CONVERT(NUMERIC(20, 2), "PR_L"."Quantity") THEN 'Invalid Split Total Qty'
	WHEN "PR_L"."SplitAccountingType" IN ('_Amount') AND "PR_Split_Consolidation"."Total_Amount" <>  (TRY_CONVERT(NUMERIC(20, 2), "PR_L"."Quantity") * TRY_CONVERT(NUMERIC(20, 2), "PR_L"."Unit_Price")) THEN 'Invalid Split Total Qty'
	WHEN "PR_L"."SplitAccountingType" IN ('_Percentage') AND "PR_Split_Consolidation"."Total_Percentage" = 100 THEN ''
	WHEN "PR_L"."SplitAccountingType" IN ('_Quantity') AND "PR_Split_Consolidation"."Total_Quantity" =  TRY_CONVERT(NUMERIC(20, 2), "PR_L"."Quantity") THEN ''
	WHEN "PR_L"."SplitAccountingType" IN ('_Amount') AND "PR_Split_Consolidation"."Total_Amount" =  (TRY_CONVERT(NUMERIC(20, 2), "PR_L"."Quantity") * TRY_CONVERT(NUMERIC(20, 2), "PR_L"."Unit_Price")) THEN ''
	ELSE 'Unknown'
END AS "03.IsLineHasValidSplits?",

CASE
	WHEN "PR_L"."Item_Description" NOT IN ('') THEN ''
	WHEN "PR_L"."Item_Description" IN ('') THEN 'blank'
	ELSE 'unknown'
END AS "04.IsItemDescValid?",
 
CASE
	WHEN "PR_L"."Item_Category" IN ('M','S','B') THEN ''
	WHEN "PR_L"."Item_Category" NOT IN ('M','S','B') THEN 'Invalid'
	ELSE 'UnknownError'
END AS "05.IsItemCatValid?",

CASE
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE','FALSE','') THEN ''
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE','FALSE','') THEN 'Invalid'
	ELSE 'UnknownError'
END AS "06.IsIRequiresServiceEntryValid?",

CASE
	WHEN "PR_L"."ServiceChild" IN ('TRUE','FALSE') THEN ''
	WHEN "PR_L"."ServiceChild" NOT IN ('TRUE','FALSE') THEN 'Invalid'
	ELSE 'UnknownError'
END AS "07.IsIServiceChildValid?",

CASE
	WHEN
		( "PR_L"."RequiresServiceEntry" IN ('FALSE','') AND "PR_L"."ServiceChild" IN ('FALSE') AND "PR_L"."ParentLineNumber" IN ('') )		-- Material Line including Lease and Limit POs
		OR
		( "PR_L"."RequiresServiceEntry" IN ('TRUE') AND "PR_L"."ServiceChild" IN ('FALSE') AND "PR_L"."ParentLineNumber" IN ('') )		-- Service Parent Line
		OR
		( "PR_L"."RequiresServiceEntry" IN ('FALSE','') AND "PR_L"."ServiceChild" IN ('TRUE') AND "PR_L"."ParentLineNumber" NOT IN ('') )	-- Service Child Line
	THEN ''
	ELSE 'Invalid Combo'
END AS "08.IsServiceParent/ChildComboValid?",

CASE
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') AND "PR_L"."ServiceStartDate" IN ('') THEN ''
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') AND "PR_L"."ServiceStartDate" NOT IN ('') THEN 'Unwanted StartDate'
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE') THEN
		CASE
			WHEN "PR_L"."ServiceStartDate" IS NULL OR "PR_L"."ServiceStartDate" = '' THEN 'Invalid: Blank/NULL'
			WHEN LEN("PR_L"."ServiceStartDate") <> 8 THEN 'Invalid: Not 8 characters'
			WHEN ISNUMERIC("PR_L"."ServiceStartDate") = 0 THEN 'Invalid: Not numeric'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_L"."ServiceStartDate", 1, 4) + '-' + 
				SUBSTRING("PR_L"."ServiceStartDate", 5, 2) + '-' + 
				SUBSTRING("PR_L"."ServiceStartDate", 7, 2)) IS NULL THEN 'Invalid: Not a valid date'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_L"."ServiceStartDate", 1, 4) + '-' + 
				SUBSTRING("PR_L"."ServiceStartDate", 5, 2) + '-' + 
				SUBSTRING("PR_L"."ServiceStartDate", 7, 2)) IS NOT NULL THEN ''
			ELSE 'unknown'
		END
	ELSE 'unknown'
END AS "09.IsServiceStartDateValid?",

CASE
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') AND "PR_L"."ServiceEndDate" IN ('') THEN ''
	WHEN "PR_L"."RequiresServiceEntry" NOT IN ('TRUE') AND "PR_L"."ServiceEndDate" NOT IN ('') THEN 'Unwanted EndDate'
	WHEN "PR_L"."RequiresServiceEntry" IN ('TRUE') THEN
		CASE
			WHEN "PR_L"."ServiceEndDate" IS NULL OR "PR_L"."ServiceEndDate" = '' THEN 'Invalid: Blank/NULL'
			WHEN LEN("PR_L"."ServiceEndDate") <> 8 THEN 'Invalid: Not 8 characters'
			WHEN ISNUMERIC("PR_L"."ServiceEndDate") = 0 THEN 'Invalid: Not numeric'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_L"."ServiceEndDate", 1, 4) + '-' + 
				SUBSTRING("PR_L"."ServiceEndDate", 5, 2) + '-' + 
				SUBSTRING("PR_L"."ServiceEndDate", 7, 2)) IS NULL THEN 'Invalid: Not a valid date'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_L"."ServiceEndDate", 1, 4) + '-' + 
				SUBSTRING("PR_L"."ServiceEndDate", 5, 2) + '-' + 
				SUBSTRING("PR_L"."ServiceEndDate", 7, 2)) IS NOT NULL THEN
				CASE
					WHEN CONVERT(DATETIME, 
							SUBSTRING("PR_L"."ServiceEndDate", 1, 4) + '-' + 
							SUBSTRING("PR_L"."ServiceEndDate", 5, 2) + '-' + 
							SUBSTRING("PR_L"."ServiceEndDate", 7, 2)) >=
						CONVERT(DATETIME, 
							SUBSTRING("PR_L"."ServiceStartDate", 1, 4) + '-' + 
							SUBSTRING("PR_L"."ServiceStartDate", 5, 2) + '-' + 
							SUBSTRING("PR_L"."ServiceStartDate", 7, 2))
						THEN ''
					WHEN CONVERT(DATETIME, 
						SUBSTRING("PR_L"."ServiceEndDate", 1, 4) + '-' + 
						SUBSTRING("PR_L"."ServiceEndDate", 5, 2) + '-' + 
						SUBSTRING("PR_L"."ServiceEndDate", 7, 2)) <
					CONVERT(DATETIME, 
						SUBSTRING("PR_L"."ServiceStartDate", 1, 4) + '-' + 
						SUBSTRING("PR_L"."ServiceStartDate", 5, 2) + '-' + 
						SUBSTRING("PR_L"."ServiceStartDate", 7, 2)) 
					THEN 'Invalid: EndDate is past to "StartDate"'
					ELSE 'Unknown Error'
				END
			ELSE 'unknown'
		END
	ELSE 'unknown'
END AS "10.IsServiceEndDateValid?",

CASE
	WHEN "Cur"."ID" IS NULL THEN 'Invalid'
	WHEN "Cur"."ID" IS NOT NULL THEN ''
	ELSE 'UnknownError'
END AS "11.IsCurrencyValid?",

CASE
	WHEN "PR_L"."Unit_Price" IS NULL OR "PR_L"."Unit_Price" IN ('') THEN 'Invalid: Blank/NULL'
	WHEN TRY_CONVERT(DECIMAL(20, 2), "PR_L"."Unit_Price") IS NULL THEN 'Invalid: Not numeric'
	WHEN TRY_CONVERT(DECIMAL(20, 2), "PR_L"."Unit_Price") IS NOT NULL THEN ''
	ELSE 'unknown'
END AS "12.IsUnitPriceValid?",

CASE
	WHEN "PR_L"."Quantity" IS NULL OR "PR_L"."Quantity" IN ('') THEN 'Invalid: Blank/NULL'
	WHEN TRY_CONVERT(DECIMAL(20, 2), "PR_L"."Quantity") IS NULL THEN 'Invalid: Not numeric'
	WHEN TRY_CONVERT(DECIMAL(20, 2), "PR_L"."Quantity") IS NOT NULL THEN
		CASE
			WHEN TRY_CONVERT(NUMERIC(20, 2), "PR_L"."Quantity") % 1 <> 0 AND "UOM"."AllowNonWhole" NOT IN ('Yes') THEN 'Non-Whole values not allowed'
			WHEN TRY_CONVERT(NUMERIC(20, 2), "PR_L"."Quantity") % 1 <> 0 AND "UOM"."AllowNonWhole" IN ('Yes') THEN ''
			WHEN TRY_CONVERT(NUMERIC(20, 2), "PR_L"."Quantity") % 1 = 0 THEN ''
			ELSE 'unknown'
		END
	ELSE 'unknown'
END AS "13.IsQuantityValid?",

CASE
	WHEN "UOM"."UniqueName" IS NULL THEN 'Invalid'
	WHEN "UOM"."UniqueName" IS NOT NULL THEN ''
	ELSE 'UnknownError'
END AS "14.IsUOMValid?",
 
CASE
	WHEN "POrg"."EKORG" IS NULL THEN 'Invalid'
	WHEN "POrg"."EKORG" IS NOT NULL THEN
		CASE
			WHEN "vw_POrgToPU"."LeftId" IS NULL THEN 'Invalid PU-POrg Combo'
			WHEN "vw_POrgToPU"."LeftId" IS NOT NULL THEN ''
			ELSE 'UnknownError'
		END
	ELSE 'UnknownError'
END AS "15.IsPORGValid?",
 
CASE
	WHEN "PR_L"."SplitAccountingType" NOT IN ('_Percentage','_Amount','_Quantity') THEN 'Invalid'
	WHEN "PR_L"."SplitAccountingType" IN ('_Percentage','_Amount','_Quantity') THEN ''
	ELSE 'UnknownError'
END AS "16.IsSplitAccTyValid?",
 
CASE
	WHEN "Plt"."WERKS" IS NULL THEN 'Invalid'
	WHEN "Plt"."WERKS" IS NOT NULL AND "Plt".BUKRS <> "PR_H"."CompanyCode" THEN 'Plant_CC_Combo_Invalid_In_PlantEx'
	WHEN "Plt"."WERKS" IS NOT NULL AND "Plt"."BUKRS" = "PR_H"."CompanyCode" THEN ''
	ELSE 'UnknownError'
END AS "17.IsPlantValid?",
 
CASE
	WHEN "vw_PltToPU"."LeftKey1" IS NULL THEN 'Plant_PU_Combo_Invalid_In_Plant_PU_RelEx'
	WHEN "vw_PltToPU"."LeftKey1" IS NOT NULL THEN ''
	ELSE 'UnknownError'
END AS "18.IsPlantToPUValid?",

CASE
	WHEN "PltPOrg"."WERKS" IS NULL THEN 'Invalid PlantPOrg combo'
	WHEN "PltPOrg"."WERKS" IS NOT NULL THEN ''
	ELSE 'UnknownError'
END AS "19.IsPlantToPOrgValid?",

CASE
	WHEN "Sup"."VendorID" IS NULL THEN 'Inactive Supplier'
	WHEN "Sup"."VendorID" IS NOT NULL AND ("Sup_PUs"."VendorID" IS NULL AND "Sup"."PurchasingUnits" <> '"All"') THEN 'Supplier Lacks PU'
	WHEN "Sup"."VendorID" IS NOT NULL AND ("Sup_PUs"."VendorID" IS NOT NULL OR "Sup"."PurchasingUnits" = '"All"') THEN ''
	ELSE 'UnknownError'
END AS "20.IsSupplierToPUValid?",

CASE
	WHEN "SupLoc"."LocationID" IS NULL THEN 'Inactive Supplier Location'
	WHEN "SupLoc"."LocationID" IS NOT NULL AND "SupLoc"."VendorID" <> "PR_L".Supplier_Location THEN 'Supplier_To_Location_Combo_Invalid'
	WHEN "SupLoc"."LocationID" IS NOT NULL AND "SupLoc"."VendorID" = "PR_L".Supplier_Location THEN ''
	ELSE 'UnknownError'
END AS "21.IsSupplierLocationValid?",

CASE
	WHEN "POrgSup"."LIFNR" IS NULL THEN 'Invalid Supplier POrg combo'
	WHEN "POrgSup"."LIFNR" IS NOT NULL THEN ''
	ELSE 'UnknownError'
END AS "22.IsSupplierToPOrgValid?",

CASE
	WHEN "CEME"."CompanyCode.2" IS NULL THEN 'Invalid CEME combo'
	WHEN "CEME"."CompanyCode.2" IS NOT NULL THEN ''
	ELSE 'UnknownError'
END AS "23.IsCEMEValid?"

/*
CASE
	WHEN "AccCat"."KNTTP" IS NULL THEN 'Invalid AccountCategory'
	WHEN "AccCat"."KNTTP" IS NOT NULL THEN ''
	ELSE 'UnknownError'
END AS "11.IsAccCatValid?",

CASE
	WHEN "AccTy"."UniqueName" IS NULL THEN 'Invalid AccountType'
	WHEN "AccTy"."UniqueName" IS NOT NULL THEN ''
	ELSE 'UnknownError'
END AS "12.IsAccTypeValid?"
*/

 
FROM
"PR_Line_Export" AS "PR_L"
 
LEFT JOIN
		"PR_Header_Export" AS "PR_H"
		ON "PR_H".Requisition_Number = "PR_L".Requisition_Number

LEFT JOIN(
		SELECT
 
		"PR_L"."Requisition_Number" AS "Requisition_Number",
		ROW_NUMBER() OVER (PARTITION BY "PR_L"."Requisition_Number" ORDER BY PR_L.Requisition_Number, PR_L.RequiresServiceEntry DESC, PR_L.Line_Number, PR_L.ParentLineNumber) AS New_Line_Number,
		"PR_L"."Line_Number" AS "Legacy_Line_Number"

		FROM
		PR_Line_Export AS "PR_L"
		) AS PR_L_With_Seq_Line
		ON
		"PR_L".Requisition_Number = PR_L_With_Seq_Line.Requisition_Number
		AND
		 "PR_L".ParentLineNumber = PR_L_With_Seq_Line."Legacy_Line_Number"

LEFT JOIN
        (
		Select Requisition_Number, 
		ParentLineNumber,
		SUM((CONVERT(DECIMAL(20,2),PLE.Unit_Price))*(CONVERT(DECIMAL(20,2),PLE.Quantity))) AS Sum_ChildAmt

		From PR_Line_Export AS PLE

		Group By PLE.Requisition_Number, PLE.ParentLineNumber
		) AS PR_L_With_Sum_ChildAmt
		ON
		PR_L_With_Sum_ChildAmt.Requisition_Number = "PR_L".Requisition_Number
		AND
		PR_L_With_Sum_ChildAmt.ParentLineNumber = "PR_L".Line_Number

--Adding Below Select Query as Temp Table and Left Joining to main Query to check Requisition_Number + Line_Number combo count/Uniqueness
LEFT JOIN
		(
		SELECT
			"Requisition_Number",
			--ROW_NUMBER() OVER (PARTITION BY "PR_L"."Requisition_Number" ORDER BY "PR_L".Requisition_Number, "PR_L".RequiresServiceEntry DESC, "PR_L".Line_Number, "PR_L".ParentLineNumber) AS Line_Number,
			"Line_Number",
			"ParentLineNumber",
			COUNT(CONCAT("Requisition_Number","Line_Number","ParentLineNumber")) AS "ReqNo_LineNo_Combo_Count"
		FROM
			"PR_Line_Export" AS "PR_L"
		GROUP BY
			"Requisition_Number",
			"line_Number",
			"ParentLineNUmber"
			--"RequiresServiceEntry",
			--"ParentLineNumber"
		) AS "PR_L_With_ReqNo_LineNo_Combo_Count"
		ON
		"PR_L_With_ReqNo_LineNo_Combo_Count"."Requisition_Number" = "PR_L"."Requisition_Number"
		AND
		"PR_L_With_ReqNo_LineNo_Combo_Count"."Line_Number" = "PR_L"."Line_Number"
		AND
		"PR_L_With_ReqNo_LineNo_Combo_Count"."ParentLineNumber" = "PR_L"."ParentLineNumber"

LEFT JOIN
		(
		SELECT
			"Requisition_Number",
			"Line_Number",
			COUNT(*) AS "Split_Count",
			SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Percentage")) AS "Total_Percentage",
			SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Quantity")) AS "Total_Quantity",
			SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Amount")) AS "Total_Amount"
		FROM
			PR_Split_Export AS "PR_S"
		GROUP BY
			"PR_S"."Requisition_Number",
			"PR_S"."Line_Number"
		) AS "PR_Split_Consolidation"
		ON
		"PR_Split_Consolidation"."Requisition_Number" = "PR_L"."Requisition_Number"
		AND
		"PR_Split_Consolidation"."Line_Number" = "PR_L"."Line_Number"
 
LEFT JOIN
		"CurrencyGlobalTable" AS "Cur"
		ON "PR_L"."Currency" = "Cur"."ID"
 
LEFT JOIN
		"UnitOfMeasureExport" AS "UOM"
		ON "PR_L"."Unit_Of_Measure" = "UOM"."UniqueName"
 
LEFT JOIN
		"PartitionedCommodityCodeExport" AS "PCC"
		ON "PR_L"."Commodity_Code" = "PCC"."UniqueName"
 
LEFT JOIN
		"PurchaseOrgExport" AS "POrg"
		ON "PR_L"."Purch_Org" = "POrg"."EKORG"

LEFT JOIN
		"vw_RelEntry_POrgToPUMapping" AS "vw_POrgToPU"
		ON
		"vw_POrgToPU"."LeftId" = "PR_L"."Purch_Org"
		AND
		"vw_POrgToPU"."RightId" = "PR_H"."CompanyCode"
 
LEFT JOIN
		"AccountCategoryExport" AS "AccCat"
		ON "PR_L"."Account_Assignment" = "AccCat"."KNTTP"
 
LEFT JOIN
		"AccountTypeExport" AS "AccTy"
		ON "PR_L"."Account_Assignment" = "AccTy"."UniqueName"

OUTER APPLY
		(
		SELECT TOP 1 *
		FROM
		"CommodityExportMapExport" AS "CEME"
		WHERE
		"PR_H"."CompanyCode" = "CEME"."CompanyCode.2"
		AND
		"PR_L"."Account_Type" = "CEME"."AccountType"
		AND
		"PR_L"."Commodity_Code" = "CEME"."MaterialGroup"
		AND
		"PR_L"."Account_Assignment" = "CEME"."AccountCategory"
		) AS "CEME"


---- SUPPLIER TABLES ----
LEFT JOIN
		"SupplierConsolidatedExport" AS "Sup"
		ON "PR_L"."Supplier" = "Sup"."VendorID"

LEFT JOIN
		(
		SELECT 
			VendorID,
			TRIM('"' FROM TRIM(value)) AS "PurchasingUnit"
		FROM 
			SupplierConsolidatedExport
			CROSS APPLY STRING_SPLIT(PurchasingUnits, ',')
		) AS "Sup_PUs"
		ON
		"PR_L"."Supplier" = "Sup_PUs"."VendorID"
		AND
		"PR_H"."CompanyCode" = "Sup_PUs"."PurchasingUnit"

 
LEFT JOIN
		"SupplierLocationConsolidatedExport" AS "SupLoc"
		ON "PR_L"."Supplier_Location" = "SupLoc"."LocationID"
 
LEFT JOIN
		"PurchaseOrgSupplierComboExport" AS "POrgSup"
		ON
		"PR_L"."Purch_Org" = "POrgSup"."EKORG"
		AND
		"PR_L"."Supplier" = "POrgSup"."LIFNR"
---- SUPPLIER TABLES ----

---- PLANT TABLES  ----
LEFT JOIN
		"PlantExport" AS "Plt"
		ON "PR_L"."ShipTo" = "Plt"."WERKS"
 
LEFT JOIN
		"vw_RelEntry_DefaultDeloitteOfficeToPU" AS "vw_PltToPU"
		ON
		"PR_L"."ShipTo" = "vw_PltToPU"."LeftKey1"
		AND
		"PR_H"."CompanyCode" = "vw_PltToPU"."RightKey1"
 
LEFT JOIN
		"PlantPurchaseOrgComboExport" AS "PltPOrg"
		ON
		"PR_L"."ShipTo" = "PltPOrg"."WERKS"
		AND
		"PR_L"."Purch_Org" = "PltPOrg"."EKORG"		
---- PLANT TABLES  ----
)

ALTER VIEW vw_PR_Line_Export_Validation_With_ErrorColumns AS
(
SELECT 
CONCAT
(
	CASE WHEN "01.IsReqNumLinNumComboValid?" IN ('') THEN '' ELSE '01.IsReqNumLinNumComboValid?' END,
    CASE WHEN "02.IsLineHasValidHeader?" IN ('') THEN '' ELSE '02.IsLineHasValidHeader?' END,
    CASE WHEN "03.IsLineHasValidSplits?" IN ('') THEN '' ELSE '03.IsLineHasValidSplits?' END,
    CASE WHEN "04.IsItemDescValid?" IN ('') THEN '' ELSE '04.IsItemDescValid?' END,
    CASE WHEN "05.IsItemCatValid?" IN ('') THEN '' ELSE '05.IsItemCatValid?' END,
    CASE WHEN "06.IsIRequiresServiceEntryValid?" IN ('') THEN '' ELSE '06.IsIRequiresServiceEntryValid?' END,
    CASE WHEN "07.IsIServiceChildValid?" IN ('') THEN '' ELSE '07.IsIServiceChildValid?' END,
    CASE WHEN "08.IsServiceParent/ChildComboValid?" IN ('') THEN '' ELSE '08.IsServiceParent/ChildComboValid?' END,
    CASE WHEN "09.IsServiceStartDateValid?" IN ('') THEN '' ELSE '09.IsServiceStartDateValid?' END,
    CASE WHEN "10.IsServiceEndDateValid?" IN ('') THEN '' ELSE '10.IsServiceEndDateValid?' END,
    CASE WHEN "11.IsCurrencyValid?" IN ('') THEN '' ELSE '11.IsCurrencyValid?' END,
    CASE WHEN "12.IsUnitPriceValid?" IN ('') THEN '' ELSE '12.IsUnitPriceValid?' END,
    CASE WHEN "13.IsQuantityValid?" IN ('') THEN '' ELSE '13.IsQuantityValid?' END,
    CASE WHEN "14.IsUOMValid?" IN ('') THEN '' ELSE '14.IsUOMValid?' END,
    CASE WHEN "15.IsPORGValid?" IN ('') THEN '' ELSE '15.IsPORGValid?' END,
    CASE WHEN "16.IsSplitAccTyValid?" IN ('') THEN '' ELSE '16.IsSplitAccTyValid?' END,
    CASE WHEN "17.IsPlantValid?" IN ('') THEN '' ELSE '17.IsPlantValid?' END,
    CASE WHEN "18.IsPlantToPUValid?" IN ('') THEN '' ELSE '18.IsPlantToPUValid?' END,
    CASE WHEN "19.IsPlantToPOrgValid?" IN ('') THEN '' ELSE '19.IsPlantToPOrgValid?' END,
    CASE WHEN "21.IsSupplierLocationValid?" IN ('') THEN '' ELSE '21.IsSupplierLocationValid?' END,
    CASE WHEN "22.IsSupplierToPOrgValid?" IN ('') THEN '' ELSE '22.IsSupplierToPOrgValid?' END,
    CASE WHEN "23.IsCEMEValid?" IN ('') THEN '' ELSE '23.IsCEMEValid?' END
)
AS "L_ERROR_Columns",
*
 
FROM vw_PR_Line_Export_Validation
)
 
SELECT
*
FROM vw_PR_Line_Export_Validation_With_ErrorColumns where Requisition_Number like '%4500019737'
 
WHERE Requisition_Number NOT IN
(
    SELECT Requisition_Number FROM vw_PR_Header_Export_Validation_With_ErrorColumns WHERE "H_ERROR_Columns" <> ''
    UNION
    SELECT Requisition_Number FROM vw_PR_Line_Export_Validation_With_ErrorColumns WHERE "L_ERROR_Columns" <> ''
    UNION
    SELECT Requisition_Number FROM vw_PR_Split_Export_Validation_With_ErrorColumns WHERE "S_ERROR_Columns" <> ''
)
 
ORDER BY Requisition_Number, Line_Number
 
 
