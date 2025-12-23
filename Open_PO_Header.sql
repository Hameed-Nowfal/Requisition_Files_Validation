USE [QAOpenPODB]
-- SELECT * FROM "PR_Header_Export"
 
CREATE VIEW vw_PR_Header_Export_Validation AS
(
SELECT
 
"PR_H"."Requisition_Number" AS "Requisition_Number",
"PR_H"."UniqueName" AS "UniqueName",
"PR_H"."OriginatingSystemReferenceID" AS "OriginatingSystemReferenceID",            -- This is the Unique Identifier 
LOWER("PR_H"."Preparer") AS "Preparer",                                                -- Preparer ID is populated in all small case 
LOWER("PR_H"."Requester") AS "Requester",                                            -- Requester ID is populated in all small case 
"PR_H"."CompanyCode" AS "CompanyCode",                                                -- 
"PR_H"."DeliverTo" AS "DeliverTo",                                                    --
"PR_H"."Title" AS "Title",                                                            --
"PR_H"."Comment" AS "Comment",                                                        --
"PR_H"."IsServiceRequisition" AS "IsServiceRequisition",                            --
CASE
    WHEN "CC"."FSTVA" = 'DSA1' AND "CC"."cus_Country_UniqueName" = 'IN' THEN 'PMA-DSA-IN'
    WHEN "CC"."FSTVA" = 'DSA1' AND "CC"."cus_Country_UniqueName" = 'MU' THEN 'PMA-DSA-MU'
    ELSE 'NonDSA-CompCode'
END AS "OriginatingSystem",                                    -- We are hardcoding this instead of using "PR_H"."OriginatingSystem"
'TRUE' AS "SuppressOrder",                                    -- We are hardcoding this instead of using "PR_H"."SuppressOrder"
'FALSE' AS "ExternalComment",                                -- We are hardcoding this instead of using "PR_H"."ExternalComment"
'FALSE' AS "IsShared",                                        -- We are hardcoding this instead of using "PR_H"."IsShared"
'FALSE' AS "IsTeamReceived",                                -- We are hardcoding this instead of using "PR_H"."IsTeamReceived"
"PR_H"."cus_IsFrameWorkOrder" AS "cus_IsFrameWorkOrder",    --
"PR_H"."cus_FWOStartDate" AS "cus_FWOStartDate",            --
"PR_H"."cus_FWOEndDate" AS "cus_FWOEndDate",                --
'PasswordAdapter1' AS "PreparerPasswordAdapter",            -- We are hardcoding this instead of using "PR_H"."PreparerPasswordAdapter"
'PasswordAdapter1' AS "RequesterPasswordAdapter",            -- We are hardcoding this instead of using "PR_H"."RequesterPasswordAdapter"
'New' AS "Operation",                                        -- We are hardcoding this instead of using "PR_H"."Operation"
 
'***H_Field_Validations->' AS "***H_Field_Validations->",
 
CASE
	WHEN "PR_H"."OriginatingSystemReferenceID" IN ('') THEN 'blank'
	WHEN "PR_H"."OriginatingSystemReferenceID" NOT IN ('') THEN
		CASE
			WHEN PR_H_With_OrgSysID_Count.OrgSysID_Count > 1 THEN 'Duplicate'
			WHEN PR_H_With_OrgSysID_Count.OrgSysID_Count = 1 THEN ''
			ELSE 'Unknown Error'
		END
	ELSE 'Unknown Error'
END AS "01.IsOrgSysIDValid?",

CASE
	WHEN "PR_H"."Requisition_Number" IN ('') THEN 'blank'
	WHEN "PR_H"."Requisition_Number" NOT IN ('') THEN
		CASE
			WHEN "PR_H_With_ReqNo_Count"."ReqNo_Count" > 1 THEN 'Duplicate'
			WHEN "PR_H_With_ReqNo_Count"."ReqNo_Count" = 1 THEN ''
			ELSE 'Unknown Error'
		END
	ELSE 'Unknown Error'
END AS "02.IsReqNoValid?",

CASE
	WHEN "PR_Line_Consolidation"."Requisition_Number" IS NULL THEN 'Line Missing'
	WHEN "PR_Line_Consolidation"."Requisition_Number" IS NOT NULL THEN ''
	ELSE 'Unknown Error'
END AS "03.IsHeaderHasValidLines?",
 
CASE
	WHEN "Pre_Us"."UniqueName" IS NULL THEN 'Inactive Preparer'
	WHEN "Pre_Us"."UniqueName" IS NOT NULL THEN ''
	ELSE 'Unknown Error'
END AS "04.PreparerActive?",
 
CASE
	WHEN "PR_H"."CompanyCode" = "Pre_Us"."PurchasingUnit" OR "Pre_Gr"."User_UniqueName" IS NOT NULL THEN ''
	WHEN "PR_H"."CompanyCode" != "Pre_Us"."PurchasingUnit" AND "Pre_Gr"."User_UniqueName" IS NULL THEN 'Preparer missing ResPU'
	ELSE 'Unknown Error'
END AS "05.PreparerHasResPU?",
 
CASE
	WHEN Req_Us.UniqueName IS NULL THEN 'Inactive Requester'
	WHEN Req_Us.UniqueName IS NOT NULL THEN ''
	ELSE 'Unknown Error'
END AS "06.RequesterActive?",
 
CASE
	WHEN "CC"."BUKRS" IS NULL THEN 'Inactive CompanyCode'
	WHEN "CC"."BUKRS" IS NOT NULL THEN ''
	ELSE 'Unknown Error'
END AS "07.CompanyCodeActive?",
 
CASE 
	WHEN "PR_H"."DeliverTo" NOT IN ('') THEN ''
	WHEN "PR_H"."DeliverTo" IN ('') THEN 'BlankDeliverTo'
	ELSE 'Unknown Error'
END AS "08.IsDeliverToValid?",
 
CASE 
	WHEN "PR_H"."Title" NOT IN ('') THEN ''
	WHEN "PR_H"."Title" IN ('') THEN 'BlankTitle'
	ELSE 'Unknown Error'
END AS "09.IsTitleValid?",

CASE
	WHEN "PR_H"."cus_IsFrameWorkOrder" IN ('TRUE','FALSE','') THEN ''
	WHEN "PR_H"."cus_IsFrameWorkOrder" NOT IN ('TRUE','FALSE','') THEN 'Invalid'
	ELSE 'Unknown Error'
END AS "10.IsFWOValid?",

CASE
	WHEN "PR_H"."cus_IsFrameWorkOrder" NOT IN ('TRUE') AND "PR_H"."cus_FWOStartDate" IN ('') THEN ''
	WHEN "PR_H"."cus_IsFrameWorkOrder" NOT IN ('TRUE') AND "PR_H"."cus_FWOStartDate" NOT IN ('') THEN 'Unwanted FWOStartDate'
	WHEN "PR_H"."cus_IsFrameWorkOrder" IN ('TRUE') THEN
		CASE
			WHEN "PR_H"."cus_FWOStartDate" IS NULL OR "PR_H"."cus_FWOStartDate" = '' THEN 'Invalid: Blank/NULL'
			WHEN LEN("PR_H"."cus_FWOStartDate") <> 8 THEN 'Invalid: Not 8 characters'
			WHEN ISNUMERIC("PR_H"."cus_FWOStartDate") = 0 THEN 'Invalid: Not numeric'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_H"."cus_FWOStartDate", 1, 4) + '-' + 
				SUBSTRING("PR_H"."cus_FWOStartDate", 5, 2) + '-' + 
				SUBSTRING("PR_H"."cus_FWOStartDate", 7, 2)) IS NULL THEN 'Invalid: Not a valid date'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_H"."cus_FWOStartDate", 1, 4) + '-' + 
				SUBSTRING("PR_H"."cus_FWOStartDate", 5, 2) + '-' + 
				SUBSTRING("PR_H"."cus_FWOStartDate", 7, 2)) IS NOT NULL THEN ''
			ELSE 'unknown'
		END
	ELSE 'unknown'
END AS "11.IsFWOStartDateValid?",

CASE
	WHEN "PR_H"."cus_IsFrameWorkOrder" NOT IN ('TRUE') AND "PR_H"."cus_FWOEndDate" IN ('') THEN ''
	WHEN "PR_H"."cus_IsFrameWorkOrder" NOT IN ('TRUE') AND "PR_H"."cus_FWOEndDate" NOT IN ('') THEN 'Unwanted FWOEndDate'
	WHEN "PR_H"."cus_IsFrameWorkOrder" IN ('TRUE') THEN
		CASE
			WHEN "PR_H"."cus_FWOEndDate" IS NULL OR "PR_H"."cus_FWOEndDate" = '' THEN 'Invalid: Blank/NULL'
			WHEN LEN("PR_H"."cus_FWOEndDate") <> 8 THEN 'Invalid: Not 8 characters'
			WHEN ISNUMERIC("PR_H"."cus_FWOEndDate") = 0 THEN 'Invalid: Not numeric'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_H"."cus_FWOEndDate", 1, 4) + '-' + 
				SUBSTRING("PR_H"."cus_FWOEndDate", 5, 2) + '-' + 
				SUBSTRING("PR_H"."cus_FWOEndDate", 7, 2)) IS NULL THEN 'Invalid: Not a valid date'
			WHEN TRY_CONVERT(DATETIME, 
				SUBSTRING("PR_H"."cus_FWOEndDate", 1, 4) + '-' + 
				SUBSTRING("PR_H"."cus_FWOEndDate", 5, 2) + '-' + 
				SUBSTRING("PR_H"."cus_FWOEndDate", 7, 2)) IS NOT NULL THEN
				CASE
					WHEN CONVERT(DATETIME, 
							SUBSTRING("PR_H"."cus_FWOEndDate", 1, 4) + '-' + 
							SUBSTRING("PR_H"."cus_FWOEndDate", 5, 2) + '-' + 
							SUBSTRING("PR_H"."cus_FWOEndDate", 7, 2)) >=
						CONVERT(DATETIME, 
							SUBSTRING("PR_H"."cus_FWOEndDate", 1, 4) + '-' + 
							SUBSTRING("PR_H"."cus_FWOEndDate", 5, 2) + '-' + 
							SUBSTRING("PR_H"."cus_FWOEndDate", 7, 2))
						THEN ''
					WHEN CONVERT(DATETIME, 
						SUBSTRING("PR_H"."cus_FWOEndDate", 1, 4) + '-' + 
						SUBSTRING("PR_H"."cus_FWOEndDate", 5, 2) + '-' + 
						SUBSTRING("PR_H"."cus_FWOEndDate", 7, 2)) <
					CONVERT(DATETIME, 
						SUBSTRING("PR_H"."cus_FWOEndDate", 1, 4) + '-' + 
						SUBSTRING("PR_H"."cus_FWOEndDate", 5, 2) + '-' + 
						SUBSTRING("PR_H"."cus_FWOEndDate", 7, 2)) 
					THEN 'Invalid: EndDate is past to "StartDate"'
					ELSE 'Unknown Error'
				END
			ELSE 'unknown'
		END
	ELSE 'unknown'
END AS "12.IsFWOEndDateValid?"
 
FROM
"PR_Header_Export" AS "PR_H"
 
--Adding Below Select Query as Temp Table and Left Joining to main Query to check OriginatingSystemReferenceID count/Uniqueness
LEFT JOIN
		(
		SELECT
			"OriginatingSystemReferenceID",
			COUNT(OriginatingSystemReferenceID) AS "OrgSysID_Count"
		FROM
			"PR_Header_Export" AS "PR_H"
		GROUP BY
			"OriginatingSystemReferenceID"
		) AS "PR_H_With_OrgSysID_Count"
		ON "PR_H_With_OrgSysID_Count"."OriginatingSystemReferenceID" = "PR_H"."OriginatingSystemReferenceID"

LEFT JOIN
		(
		SELECT
			"Requisition_Number",
			COUNT(Requisition_Number) AS "ReqNo_Count"
		FROM
			"PR_Header_Export" AS "PR_H"
		GROUP BY
			"Requisition_Number"
		) AS "PR_H_With_ReqNo_Count"
		ON "PR_H_With_ReqNo_Count"."Requisition_Number" = "PR_H"."Requisition_Number"

LEFT JOIN
		(
		SELECT
			"PR_L"."Requisition_Number",
			COUNT(*) AS "Line_Count"
		FROM
			PR_Line_Export AS "PR_L"
		GROUP BY
			"PR_L"."Requisition_Number"
		) AS "PR_Line_Consolidation"
		ON
		"PR_Line_Consolidation"."Requisition_Number" = "PR_H"."Requisition_Number"
 
LEFT JOIN
		"Child_UserConsolidatedExport" AS "Pre_Us"
		ON "PR_H"."Preparer" = "Pre_Us"."UniqueName"
 
LEFT JOIN
		"Child_UserConsolidatedExport" AS "Req_Us"
		ON "PR_H"."Requester" = "Req_Us"."UniqueName"
 
LEFT JOIN
		"CompanyCodeExport" AS "CC"
		ON "PR_H"."CompanyCode" = "CC"."BUKRS"
 
LEFT JOIN
		"Child_ConsolidatedGroupExport" AS "Pre_Gr"
		ON
		"PR_H"."Preparer" = "Pre_Gr"."User_UniqueName"
		AND 
		"PR_H"."CompanyCode" = "Pre_Gr"."PurchasingUnit"
		AND
		"Pre_Gr"."UniqueName" = 'ZHC_PTP_ARB_REQPREP-GLB'

)


CREATE VIEW vw_PR_Header_Export_Validation_With_ErrorColumns AS
(
SELECT 
CONCAT
(
	CASE WHEN "01.IsOrgSysIDValid?" IN ('') THEN '' ELSE '01.IsOrgSysIDValid?' END,
	CASE WHEN "02.IsReqNoValid?" IN ('') THEN '' ELSE ' - 02.IsReqNoValid?' END,
	CASE WHEN "03.IsHeaderHasValidLines?" IN ('') THEN '' ELSE ' - 03.IsHeaderHasValidLines?' END,
	CASE WHEN "04.PreparerActive?" IN ('') THEN '' ELSE ' - 04.PreparerActive?' END,
	CASE WHEN "05.PreparerHasResPU?" IN ('') THEN '' ELSE ' - 05.PreparerHasResPU?' END,
	CASE WHEN "06.RequesterActive?" IN ('') THEN '' ELSE ' - 06.RequesterActive?' END,
	CASE WHEN "07.CompanyCodeActive?" IN ('') THEN '' ELSE ' - 07.CompanyCodeActive?' END,
	CASE WHEN "08.IsDeliverToValid?" IN ('') THEN '' ELSE ' - 08.IsDeliverToValid?' END,
	CASE WHEN "09.IsTitleValid?" IN ('') THEN '' ELSE ' - 09.IsTitleValid?' END,
	CASE WHEN "10.IsFWOValid?" IN ('') THEN '' ELSE ' - 10.IsFWOValid?' END,
	CASE WHEN "11.IsFWOStartDateValid?" IN ('') THEN '' ELSE ' - 11.IsFWOStartDateValid?' END,
	CASE WHEN "12.IsFWOEndDateValid?" IN ('') THEN '' ELSE ' - 12.IsFWOEndDateValid?' END
)
AS "H_ERROR_Columns",
*
 
FROM vw_PR_Header_Export_Validation
)
 
SELECT
*
FROM vw_PR_Header_Export_Validation_With_ErrorColumns
 
WHERE Requisition_Number NOT IN
(
    SELECT Requisition_Number FROM vw_PR_Header_Export_Validation_With_ErrorColumns WHERE "H_ERROR_Columns" <> ''
    UNION
    SELECT Requisition_Number FROM vw_PR_Line_Export_Validation_With_ErrorColumns WHERE "L_ERROR_Columns" <> ''
    UNION
    SELECT Requisition_Number FROM vw_PR_Split_Export_Validation_With_ErrorColumns WHERE "S_ERROR_Columns" <> ''
)
 
ORDER BY Requisition_Number
 
