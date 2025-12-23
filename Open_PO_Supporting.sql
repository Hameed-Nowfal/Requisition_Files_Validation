Use [1_DEV_AribaDB]
USE [2_QA2_AribaDB]

Select DISTINCT SAKNR, TXT50 from GeneralLedgerExport where SAKNR IN (('0068003012'),('0068003000'),('0063200840'),('0062200010'),('0062200010'),('0063400400'),('0060809001'),('0063400400'),('0064002007'),('0016000700'),('0016000200'),('0064002007'),('0064002007'),('0063400400'),('0064000100'),('0064000100'),('0060809001'),('0064000100'),('0060600100'),('0064000100'),('0063400400'),('0063202903'),('0063200810'),('0063400400'),('0016000700'),('0016000200'),('0066003900'),('0064800120'),('0063800100'),('0063800100'),('0061600120'),('0061600120'),('0061600200'),('0016000700'),('0016000200'),('0063800211'),('0060001905'),('0060001905'),('0066003900'),('0066003900'),('0060809001'),('0062400150'),('0016000700'),('0016000200'),('0062400150'),('0066000200'),('0016000700'),('0015402014'),('0066003905'),('0066003902'),('0016000700'),('0015402014'),('0016000700'),('0015402014'),('0016000700'),('0015402014'),('0016000700'),('0016000200'),('0016000700'),('0066003902'),('0016000700'),('0016000200'),('0513140001'),('0513140002'),('0066001100'),('0066000260'),('0062600800'),('0063801100'),('0063400400'),('0066003900'),('0066003900'),('0063400400'),('0064800162'),('0064800140'),('0064800050'),('0064800120'),('0066003902'),('0016000200'),('0063400400'),('0063400400'),('0066001107'),('0016000700'),('0016000200'),('0066001100'),('0066003902'),('0066001100'),('0066001100'),('0066001100'),('0060210440'),('0066001100'),('0063200503'),('0016000700'),('0016000200'),('0016000700'),('0016000200'),('0016000700'),('0016000200'),('0016000700'),('0016000200'),('0016000700'),('0016000200'),('0063200503'),('0066003902'),('0060001905'),('0060001905'),('0060006115'),('0060006115'),('0060001918'),('0060001932'),('0060001905'),('0060001905'),('0060000300'),('0060200000'),('0063400400'),('0060001905'),('0060001905'),('0063201010'),('0063801100'),('0063400400'),('0060809001'),('0063400400'),('0063801100'),('0063400400'),('0062610200'),('0062610200'),('0063400400'),('0062610101'),('0066001107'),('0064200800'),('0062610101'),('0062610101'),('0062610101'),('0016000413'),('0060001905'),('0062610200'),('0063801100'),('0061000250'),('0060809001'),('0016000700'),('0015202101'),('0016000700'),('0015202101'),('0016000700'),('0015202101'),('0016000700'),('0016000412'),('0016000700'),('0016000412'),('0016000700'),('0015202101'),('0016000700'),('0015202101'),('0016000700'),('0015202101'),('0016000700'),('0016000412'),('0016000700'),('0016000411'),('0016000700'),('0015202101'),('0016000700'),('0015202101'),('0016000700'),('0016000411'),('0016000700'),('0016000411'),('0063400400'),('0016000700'),('0016000411'),('0063400400'),('0062600800'),('0063400400'),('0016000700'),('0016000413'),('0016000700'),('0015202101'),('0060809001'),('0060809001'),('0060809001'),('0063802500'),('0060809001'),('0016000413'),('0060809001'),('0016000700'),('0016000411'),('0063400400'),('0016000700'),('0016000200'),('0016000700'),('0016000200'),('0016000700'),('0016000200'),('0061000300'),('0061000251'),('0061000300'),('0061000300'),('0064800140'),('0062600800'),('0062600800'),('0016000700'),('0016000200'),('0062600800'),('0062600800'),('0062600800'),('0062600800'),('0062600800'),('0062600800'),('0064803701'),('0063400400'),('0016000700'),('0016000413'),('0061000300'),('0010000000'),('0066001107'),('0062600150'),('0062610101'),('0063801100'),('0063801100'),('0063400400'),('0016000700'),('0016000200'),('0061000300'),('0063400400'),('0060809001'),('0063804005'),('0061000420'),('0066003900'),('0060201055'),('0061000120'),('0061000300'),('0015202101'),('0061000300'),('0061800100'),('0062610101'))

Select DISTINCT SAKNR, TXT50 from GeneralLedgerExport where SAKNR = '0060000300'

Select * from PartitionedCommodityCodeExport

Select * from PR_Line_Export

Select * from vw_RelEntry_MaterialGroupToGLMapping where LeftKey2 like '80%'

Select * from vw_RelEntry_POrgToPUMapping where LeftKey1 = '8800'

Select * from CommodityExportMapExport where [CompanyCode.2] = '8003'

Select * from WBSElementExport

Select * from vw_PR_Split_Export_Validation

Select * from CompanyCodeExport where FSTVA = 'DSA1' AND cus_Country_UniqueName = 'LK' ORDER BY 1 DESC

Select * from CompanyCodeExport where BUKRS = '8125'

Select PR_S.Requisition_Number,
PR_S.Line_Number,
PR_S.NumberInCollection,
PR_S.LegacyLine_Number,
PR_Line_Export_WithSeqLines.SequenceLine
FROM
PR_Split_Export AS PR_S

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
         SUBSTRING(PR_S.LegacyLine_Number, 7, 10) = PR_Line_Export_WithSeqLines.Line_Number AND PR_Line_Export_WithSeqLines.ParentLineNumber IS NULL AND "PR_Line_Export_WithSeqLines"."Requisition_Number" = "PR_S"."Requisition_Number")
 )

WITH PR_Split_Consolidation AS
(
SELECT
    "PR_S"."Requisition_Number" AS "Splits_Requisition_Number",
    "PR_S"."Line_Number" AS "Splits_Line_Number",
	COUNT(*) AS "Splits_Count",
    SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Percentage")) AS "Splits_Total_Percentage",
    SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Quantity")) AS "Splits_Total_Quantity",
    SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Amount")) AS "Splits_Total_Amount"
FROM
	PR_Split_Export AS "PR_S"
GROUP BY "PR_S"."Requisition_Number", "PR_S"."Line_Number"
)
SELECT
"PR_Split_Consolidation"."Splits_Requisition_Number",
"PR_Split_Consolidation"."Splits_Line_Number",
"Splits_Count",
"PR_L"."SplitAccountingType",
"Splits_Total_Percentage",
"Splits_Total_Quantity",
"PR_L"."Quantity" AS "Line_Quantity",
"Splits_Total_Amount",
TRY_CONVERT(DECIMAL(18, 2), "PR_L"."Quantity") * TRY_CONVERT(DECIMAL(18, 2), "PR_L"."Unit_price") AS "Line_Amount"
FROM "PR_Split_Consolidation"
FULL JOIN PR_Line_Export AS "PR_L"
ON "PR_L"."Requisition_Number" = "PR_Split_Consolidation"."Splits_Requisition_Number"
AND
"PR_L"."Line_Number" = "PR_Split_Consolidation"."Splits_Line_Number"

SELECT
    "PR_S"."Requisition_Number" AS "Splits_Requisition_Number",
    "PR_S"."Line_Number" AS "Splits_Line_Number",
	COUNT(*) AS "Splits_Count",
	"PR_L"."SplitAccountingType",
    SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Percentage")) AS "Splits_Total_Percentage",
    SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Quantity")) AS "Splits_Total_Quantity",
	"PR_L"."Quantity" AS "Line_Quantity",
    SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Amount")) AS "Splits_Total_Amount",
	TRY_CONVERT(DECIMAL(18, 2), "PR_L"."Quantity") * TRY_CONVERT(DECIMAL(18, 2), "PR_L"."Unit_price") AS "Line_Amount"
FROM
	PR_Split_Export AS "PR_S"
FULL JOIN
	PR_Line_Export AS "PR_L"
		ON "PR_L"."Requisition_Number" = "PR_S"."Requisition_Number"
		AND
		"PR_L"."Line_Number" = "PR_S"."Line_Number"
GROUP BY
	"PR_S"."Requisition_Number", "PR_S"."Line_Number", "PR_L"."SplitAccountingType", "PR_L"."Quantity", "PR_L"."Unit_price"

	



SELECT
	"PR_L"."Requisition_Number",
	COUNT(*) AS "Line_Count"
FROM PR_Line_Export AS "PR_L"
GROUP BY "PR_L"."Requisition_Number"




SELECT * FROM sys.tables 

BULK INSERT PR_Header_Export
FROM 'C:\Users\hnowfal\OneDrive - Deloitte (O365D)\DSA\DEV_DSA_Open_PO\Service po done in DEV\Optimized\QA2\3-TO_Header.csv'
WITH
(
FIELDTERMINATOR = ',',
ROWTERMINATOR = '0x0a',
CODEPAGE = '65001',
FORMAT='CSV',
FIRSTROW=2
);




TRUNCATE TABLE PR_Split_Export;

DROP TABLE PR_Header_Export;

SELECT * FROM PR_Header_Export;
SELECT * FROM PR_Line_Export;
SELECT * FROM PR_Split_Export;


 
SELECT * FROM PR_Header_Export
SELECT * FROM Child_UserConsolidatedExport where UniqueName in ('lmonk')
SELECT * FROM CompanyCodeExport
SELECT * FROM Child_ConsolidatedGroupExport WHERE User_UniqueName in ('hnowfal') AND UniqueName in ('ZHC_PTP_ARB_REQPREP-GLB') ORDER BY PurchasingUnit
SELECT * FROM Child_ResponsibleUserExport WHERE UniqueName in ('lmonk') AND "GROUP" in ('ZHC_PTP_ARB_REQPREP-GLB') ORDER BY PurchasingUnit
SELECT * FROM GenericRelationEntryExport
SELECT * FROM vw_RelEntry_DefaultDeloitteOfficeToPU
SELECT * FROM vw_RelEntry_POrgToPUMapping
SELECT * FROM vw_RelEntry_MaterialGroupToGLMapping WHERE LeftKey2 IN ('5201')

SELECT * FROM CommodityExportMapExport WHERE [GeneralLedger,CompanyCode] in (SELECT BUKRS FROM CompanyCodeExport WHERE FSTVA IN ('DSA1') AND cus_Country_UniqueName IN ('IN')) AND MaterialGroup in ('M144','M320')


INSERT INTO PR_Header_Export VALUES
('IMPORT-PR12339','IMPORT-PR12339','IMPORT-PR12339','hnowfal','lmonk','5201','"Krupi, Mbg"','new Testing Service PO - V2','Header Comment','FALSE','New','DSA ERP TEST','FALSE','FALSE','FALSE','FALSE','','','','PasswordAdapter1','PasswordAdapter1'),
('IMPORT-PR12340','IMPORT-PR12340','IMPORT-PR12340','hnowfal','lmonk','5201','"Krupi, Mbg"','new Testing Service PO - V2','Header Comment','FALSE','New','DSA ERP TEST','FALSE','FALSE','FALSE','FALSE','','','','PasswordAdapter1','PasswordAdapter1'),
('IMPORT-PR12341','IMPORT-PR12341','IMPORT-PR12341','hnowfal','lmonk','5201','"Krupi, Mbg"','new Testing Service PO - V2','Header Comment','FALSE','New','DSA ERP TEST','FALSE','FALSE','FALSE','FALSE','','','','PasswordAdapter1','PasswordAdapter1')
 
INSERT INTO PR_Header_Export VALUES
('IMPORT-PR12341','IMPORT-PR12341','IMPORT-PR12341','hnowfal','lmonk','5201','"Krupi, Mbg"','new Testing Service PO - V2','Header Comment','FALSE','New','DSA ERP TEST','FALSE','FALSE','FALSE','FALSE','','','','PasswordAdapter1','PasswordAdapter1')
 
SELECT * FROM PR_Line_Export
SELECT * FROM CurrencyGlobalTable
SELECT * FROM UnitOfMeasureExport
SELECT * FROM PartitionedCommodityCodeExport
SELECT * FROM PurchaseOrgExport
SELECT * FROM AccountCategoryExport
SELECT * FROM AccountTypeExport
SELECT * FROM SupplierConsolidatedExport WHERE VendorID <> SystemID
SELECT * FROM SupplierLocationConsolidatedExport
SELECT * FROM PurchaseOrgSupplierComboExport
SELECT * FROM PlantExport
SELECT * FROM PlantPurchaseOrgComboExport
SELECT * FROM vw_RelEntry_DefaultDeloitteOfficeToPU ORDER BY LeftId
SELECT * FROM CommodityExportMapExport
 
 
INSERT INTO PR_Line_Export VALUES
('IMPORT-IMPORT-PR12339','1','Testing Service Parent Line Item 1','M','TRUE','FALSE','','Thu Feb 29 00:00:00 GMT 2025','Thu Feb 1 00:00:00 GMT 2025','USD','10','1','EA','','','10000','USD','','','8500','M179','V','Cost center-GR N/V','GE03','0042400043','0042400043','0042400043','Mbg Krupi','B502','DE5201','_Percentage','Line 1 Comment','FALSE','custom','123','','New'),
('IMPORT-IMPORT-PR12339','2','Testing Service Child Line Item 1','M','FALSE','TRUE','1','','','USD','10','10','EA','','','','','','','8500','M179','V','Cost center-GR N/V','GE03','0042400043','0042400043','0042400043','Mbg Krupi','B500','DE5201','_Percentage','Line 2 Comment','FALSE','custom','123','','New'),
('IMPORT-IMPORT-PR12339','3','Testing Service Parent Line Item 2','M','TRUE','FALSE','','Thu Feb 29 00:00:00 GMT 2025','Thu Feb 1 00:00:00 GMT 2025','GBP','1000','1','EA','','','10000','GBP','','','8500','M179','V','Cost center-GR N/V','GE03','0042400043','0042400043','0042400043','Mbg Krupi','B502','DE5201','_Percentage','Line 3 Comment','FALSE','custom','123','','New'),
('IMPORT-IMPORT-PR12339','4','Testing Service Child Line Item 2','M','FALSE','TRUE','3','','','USD','10','10','EA','','','','','','','8500','M179','V','Cost center-GR N/V','GE03','0042400043','0042400043','0042400043','Mbg Krupi','B500','DE5201','_Percentage','Line 4 Comment','FALSE','custom','123','','New'),
('IMPORT-IMPORT-PR12339','5','Testing Standalone Material Line Item 1','M','','FALSE','','','','GBP','1000','10','EA','','','','','','','8500','M179','V','Cost center-GR N/V','GE03','0042400043','0042400043','0042400043','Mbg Krupi','B502','DE5201','_Percentage','Line 5 Comment','FALSE','custom','123','','New'),
('IMPORT-IMPORT-PR12339','6','Testing Standalone Service Line Item 1','S','','FALSE','','','','USD','10','10','EA','','','','','','','8500','M179','V','Cost center-GR N/V','GE03','0042400043','0042400043','0042400043','Mbg Krupi','B500','DE5201','_Percentage','Line 6 Comment','FALSE','custom','123','','New'),
('IMPORT-IMPORT-PR12339','7','Testing Standalone Material Line Item 2-WBS','M','','FALSE','','','','GBP','1000','10','EA','','','','','','','8500','M179','P','Project','GE03','0042400043','0042400043','0042400043','Mbg Krupi','B502','DE5201','_Percentage','Line 5 Comment','FALSE','custom','123','','New');
 
 
SELECT * FROM PR_Split_Export
 
SELECT * FROM CostCenterExport
SELECT * FROM WBSElementExport
SELECT * FROM GeneralLedgerExport WHERE BUKRS IN ('8003','8004') AND SAKNR IN ('0061001000','0063402100')
SELECT * FROM CompanyCodeWBSComboExport
 
TRUNCATE TABLE PR_Split_Export
 
 
INSERT INTO PR_Split_Export VALUES
('IMPORT-IMPORT-PR12339','1','1','50','0.5','5','5201','5201','0064400100','0520199910','','','',''),
('IMPORT-IMPORT-PR12339','1','2','50','0.5','5','5201','5201','0064400100','0520199910','','','',''),
('IMPORT-IMPORT-PR12339','2','1','50','5','50','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','2','2','50','5','50','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','3','1','50','0.5','500','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','3','2','50','0.5','500','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','4','1','50','5','50','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','4','2','50','5','50','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','5','1','50','5','5000','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','5','2','50','5','5000','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','6','1','50','5','50','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','6','2','50','5','50','5201','5201','0064400100','0520100354','','','',''),
('IMPORT-IMPORT-PR12339','7','1','100','10','100','5201','5201','0064400100','0520199910','AUD00013-01-01-01-NB10','','','');
 
SELECT * FROM PR_Split_Export
 
SELECT
"Requisition_Number",
"Line_Number",
"NumberInCollection",
COUNT(CONCAT("Requisition_Number","Line_Number","NumberInCollection")) AS "ReqNo_LineNo_NoInCol_Combo_Count",
SUM(TRY_CAST("Percentage" AS INT)
FROM
"PR_Split_Export" AS "PR_S"
GROUP BY "Requisition_Number", "line_Number", "NumberInCollection"


CREATE TABLE PR_To_PO
(
"PR_OriginatingSystemReferenceID" NVARCHAR(MAX),
"PR_UniqueName" NVARCHAR(MAX),
"PR_Line_Number" NVARCHAR(MAX),
"PR_ParentLineNumber" NVARCHAR(MAX),
"PR_ReceivedQuantity" NVARCHAR(MAX),
"PR_InvoicedQuantity" NVARCHAR(MAX),
"PO_OrderID" NVARCHAR(MAX),
"PO_StatusString" NVARCHAR(MAX)
)


BULK INSERT "PR_To_PO"
FROM 'C:\Users\hnowfal\Documents\Temp_Export\2_QA2_Files\CompanyCodeExport.csv'
WITH
(
        FIELDTERMINATOR = ',',
        ROWTERMINATOR = '0x0a',
        CODEPAGE = '65001',
        FORMAT='CSV',
        FIRSTROW=2
);

WITH Test AS
(
SELECT
    "PR_S"."Requisition_Number",
    "PR_S"."Line_Number",
	COUNT(*) AS Split_Count,
    SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Percentage")) AS Total_Percentage,
    SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Quantity")) AS Total_Quantity,
    SUM(TRY_CONVERT(DECIMAL(18, 2), "PR_S"."Amount")) AS Total_Amount
FROM PR_Split_Export AS "PR_S"
GROUP BY "PR_S"."Requisition_Number", "PR_S"."Line_Number"
)
SELECT
Total_Percentage,
SQL_VARIANT_PROPERTY(CAST(Total_Percentage AS sql_variant), 'BaseType') AS Total_Amount_DataType

FROM Test

SELECT
CASE
	WHEN (TRY_CONVERT(NUMERIC(20, 2), '1.00') * TRY_CONVERT(NUMERIC(20, 2), '4.00')) = 4.00 THEN 'TRUE'
	ELSE 'FALSE'
END AS "Check"
 




CREATE VIEW vw_Test_H_Validation AS
(
SELECT

"PR_H".Title AS "Title",
"PR_H"."UniqueName" AS "UniqueName",
"PR_H"."Preparer" AS "Preparer",
'PasswordAdapter1' AS "PasswordAdapter",  -- We are hardcoding this instead of using "PR_H"."PreparerPasswordAdapter",
"PR_H".Requester,

'H_Validations' As "H_Validations",

CASE
	WHEN "pre_Us"."UniqueName" IS NULL THEN 'Inactive Preparer'
	WHEN "pre_Us"."UniqueName" IS NOT NULL THEN ''
	ELSE 'Unknown Error'
END AS "IsPreparerValid?",

CASE
	WHEN "Req_Us"."UniqueName" IS NULL THEN 'Inactive Requester'
	WHEN "Req_Us"."UniqueName" IS NOT NULL THEN ''
	ELSE 'Unknown Error'
END AS "IsRequesterValid?"

FROM PR_Header_Export As "PR_H"

LEFT JOIN
Child_UserConsolidatedExport AS "Pre_Us"
ON
"pre_Us"."UniqueName" = "PR_H".Preparer

LEFT JOIN
Child_UserConsolidatedExport AS "Req_Us"
ON
"pre_Us".UniqueName = "PR_H".requester
)

CREATE VIEW vw_Test_H_Validation_With_ErrorColumn AS
(
SELECT 
CONCAT
(
	CASE WHEN "IsPreparerValid?" IN ('') THEN '' ELSE '"IsPreparerValid?"' END,
	CASE WHEN "IsRequesterValid?" IN ('') THEN '' ELSE ' - IsRequesterValid?' END
)
AS "H_ERROR_Columns",

* FROM vw_Test_H_Validation
)

SELECT * FROM vw_Test_H_Validation_With_ErrorColumn WHERE H_ERROR_Columns