import os
import pandas as pd
import numpy as np
import warnings
from datetime import datetime

# Suppress specific deprecation warnings
warnings.filterwarnings("ignore", category=FutureWarning)
warnings.filterwarnings("ignore", category=DeprecationWarning)


# Define the directory containing the CSV files
folder_path = input("Please enter the folder path containing the CSV files: ")

# Dictionary to hold DataFrames
dataframes = {}

# List all CSV files in the directory
csv_files = [f for f in os.listdir(folder_path) if f.endswith('.csv')]


for file in csv_files:
    file_path = os.path.join(folder_path, file)

    # Try reading the CSV file with utf-8 encoding
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            first_line = f.readline()
            if "UTF-8" in first_line:
                df = pd.read_csv(f, dtype=str, low_memory=False, na_filter=False)
            else:
                f.seek(0)
                df = pd.read_csv(f, dtype=str, low_memory=False, na_filter=False)
    except UnicodeDecodeError:
        with open(file_path, 'r', encoding='ISO-8859-1') as f:
            first_line = f.readline()
            if "UTF-8" in first_line:
                df = pd.read_csv(f, dtype=str, low_memory=False, na_filter=False)
            else:
                f.seek(0)
                df = pd.read_csv(f, dtype=str, low_memory=False, na_filter=False)

    # Check and remove the first row if it contains "UTF-8"
    if not df.empty:
        if df.iloc[0, 0] == "UTF-8":
            df = df.iloc[1:].reset_index(drop=True)

    # Convert all columns to text, ensuring blank values remain blank
    df = df.map(lambda x: x if pd.notnull(x) else '')

    # Save the modified DataFrame back to the same file
    df.to_csv(file_path, index=False, encoding='utf-8', na_rep='')

# Read each CSV file into a DataFrame and convert all columns to string type
for file in csv_files:
    file_path = os.path.join(folder_path, file)
    df_name = os.path.splitext(file)[0]  # Use the file name (without extension) as the key
    dataframes[df_name] = pd.read_csv(file_path, dtype=str, low_memory=False, na_filter=False)

# Access the specific DataFrames
RequisitionHeader_df = dataframes.get('RequisitionHeader')
RequisitionLine_df = dataframes.get('RequisitionLine')
RequisitionSplit_df = dataframes.get('RequisitionSplit')
UserConsolidatedExport_df = dataframes.get('UserConsolidatedExport')
ConsolidatedGroupExport_df = dataframes.get('ConsolidatedGroupExport')
CompanyCodeExport_df = dataframes.get('CompanyCodeExport')
AccCategoryFieldStatusComboExport_df = dataframes.get('AccCategoryFieldStatusComboExport')
AccountCategoryExport_df = dataframes.get('AccountCategoryExport')
AccountTypeExport_df = dataframes.get('AccountTypeExport')
AssetExport_df = dataframes.get('AssetExport')
CommodityExportMapExport_df = dataframes.get('CommodityExportMapExport')
CostCenterExport_df = dataframes.get('CostCenterExport')
CurrencyGlobalTable_df = dataframes.get('CurrencyGlobalTable')
GeneralLedgerExport_df = dataframes.get('GeneralLedgerExport')
GenericRelationEntryExport_df = dataframes.get('GenericRelationEntryExport')
MaterialGroupSubCategoryExport_df = dataframes.get('MaterialGroupSubCategoryExport')
MGGLComboExport_df = dataframes.get('MGGLComboExport')
PartitionedCommodityCodeExport_df = dataframes.get('PartitionedCommodityCodeExport')
PlantExport_df = dataframes.get('PlantExport')
PlantPurchaseOrgComboExport_df = dataframes.get('PlantPurchaseOrgComboExport')
ProcurementUnitExport_df = dataframes.get('ProcurementUnitExport')
PurchaseOrgExport_df = dataframes.get('PurchaseOrgExport')
PurchaseOrgSupplierComboExport_df = dataframes.get('PurchaseOrgSupplierComboExport')
PurchOrgMatGroupExport_df = dataframes.get('PurchOrgMatGroupExport')
SupplierConsolidatedExport_df = dataframes.get('SupplierConsolidatedExport')
SupplierLocationConsolidatedExport_df = dataframes.get('SupplierLocationConsolidatedExport')
UnitOfMeasureExport_df = dataframes.get('UnitOfMeasureExport')
WBSElementExport_df = dataframes.get('WBSElementExport')
CompanyCodeWBSComboExport_df = dataframes.get('CompanyCodeWBSComboExport')
DeloitteSupplierExtensionDataExport_df = dataframes.get('DeloitteSupplierExtensionDataExport')
CustomMaterialGroupCategoryClassificationExport_df = dataframes.get('CustomMaterialGroupCategoryClassificationExport')



# Convert Preparer and Requester column to lowercase
RequisitionHeader_df['Preparer'] = RequisitionHeader_df['Preparer'].str.lower()
RequisitionHeader_df['Requester'] = RequisitionHeader_df['Requester'].str.lower()

# Check for uniqueness
RequisitionHeader_df['IsOrgSysIDDuplicate'] = RequisitionHeader_df['OriginatingSystemReferenceID'].duplicated(keep=False).apply(lambda x: 'Duplicate' if x else '')
RequisitionHeader_df['IsReqNoDuplicate'] = RequisitionHeader_df['Requisition_Number'].duplicated(keep=False).apply(lambda x: 'Duplicate' if x else '')



# Check for Valid Master Data
RequisitionHeader_df['IsPreparerActive'] = RequisitionHeader_df['Preparer'].isin(UserConsolidatedExport_df['UniqueName']).apply(lambda x: '' if x else 'Preparer Inactive')
RequisitionHeader_df['IsRequesterActive'] = RequisitionHeader_df['Requester'].isin(UserConsolidatedExport_df['UniqueName']).apply(lambda x: '' if x else 'Requester Inactive')
RequisitionHeader_df['IsCompanyCodeActive'] = RequisitionHeader_df['CompanyCode'].isin(CompanyCodeExport_df['BUKRS']).apply(lambda x: '' if x else 'CompanyCode Inactive')

# Check for valid values
RequisitionHeader_df['DoesHeaderHaveValidLines'] = RequisitionHeader_df['Requisition_Number'].isin(RequisitionLine_df['Requisition_Number']).apply(lambda x: '' if x else 'Line Missing')

# Check for blank values
RequisitionHeader_df['IsTitleValid'] = RequisitionHeader_df['Title'].isna() | RequisitionHeader_df['Title'].str.strip().eq('')
RequisitionHeader_df['IsTitleValid'] = RequisitionHeader_df['IsTitleValid'].apply(lambda x: 'Invalid Title' if x else '')
RequisitionHeader_df['IsDeliverToValid'] = RequisitionHeader_df['DeliverTo'].isna() | RequisitionHeader_df['DeliverTo'].str.strip().eq('')
RequisitionHeader_df['IsDeliverToValid'] = RequisitionHeader_df['IsDeliverToValid'].apply(lambda x: 'Invalid Deliver To' if x else '')
RequisitionHeader_df['IsOrgSysIDValid'] = RequisitionHeader_df['OriginatingSystemReferenceID'].isna() | RequisitionHeader_df['OriginatingSystemReferenceID'].str.strip().eq('')
RequisitionHeader_df['IsOrgSysIDValid'] = RequisitionHeader_df['IsOrgSysIDValid'].apply(lambda x: 'Blank' if x else '')
RequisitionHeader_df['IsReqNoValid'] = RequisitionHeader_df['Requisition_Number'].isna() | RequisitionHeader_df['Requisition_Number'].str.strip().eq('')
RequisitionHeader_df['IsReqNoValid'] = RequisitionHeader_df['IsReqNoValid'].apply(lambda x: 'Blank' if x else '')


# Create a combined key for checking ValidResp
RequisitionHeader_df['User_PU'] = RequisitionHeader_df['Preparer'] + '-' + RequisitionHeader_df['CompanyCode']
ConsolidatedGroupExport_df['User_PU'] = ConsolidatedGroupExport_df['User_UniqueName'] + '-' + ConsolidatedGroupExport_df['PurchasingUnit']

# Check for ValidResp
RequisitionHeader_df['PreparerHasResPU'] = RequisitionHeader_df['User_PU'].isin(ConsolidatedGroupExport_df['User_PU']).apply(lambda x: '' if x else 'Preparer missing PU')

# Drop the temporary combined key column if desired
RequisitionHeader_df.drop(columns=['User_PU'], inplace=True)

# Check Requester PU -- Start
RequisitionHeader_df['Req_PU'] = RequisitionHeader_df['Requester'] + '-' + RequisitionHeader_df['CompanyCode']
ConsolidatedGroupExport_df['Req_PU'] = ConsolidatedGroupExport_df['User_UniqueName'] + '-' + ConsolidatedGroupExport_df['PurchasingUnit']

# Check for ValidResp
RequisitionHeader_df['RequesterHasResPU'] = RequisitionHeader_df['Req_PU'].isin(ConsolidatedGroupExport_df['Req_PU']).apply(lambda x: '' if x else 'Requester missing PU')

# Drop the temporary combined key column if desired
RequisitionHeader_df.drop(columns=['Req_PU'], inplace=True)
ConsolidatedGroupExport_df.drop(columns=['Req_PU'], inplace=True)
# Requester PU -- End

# Check for invalid values in boolean fields
valid_boolean_values = ['TRUE', 'FALSE', '']
RequisitionHeader_df['IsFWOValid'] = RequisitionHeader_df['cus_IsFrameWorkOrder'].apply(
    lambda x: '' if x.strip().upper() in valid_boolean_values else 'Invalid'
)

# Check for Date validity and convert the date format
def validate_and_format_fosdate(row):
    if row['cus_IsFrameWorkOrder'].strip().lower() == 'true':
        if pd.isna(row['cus_FWOStartDate']) or row['cus_FWOStartDate'].strip() == '':
            return 'Null or Blank'
        elif len(row['cus_FWOStartDate']) == 8 and row['cus_FWOStartDate'].isdigit():
            return ''
        else:
            return 'Invalid'
    elif pd.notnull(row['cus_FWOStartDate']) and row['cus_FWOStartDate'] != '' and not row['cus_FWOStartDate'].isspace():
        return 'Date must be blank'
    else:
        return ''


def convert_fosdate(row):
    if len(row['cus_FWOStartDate']) == 8 and row['cus_FWOStartDate'].isdigit():
            try:
                date_obj = datetime.strptime(row['cus_FWOStartDate'], '%Y%m%d')
                return date_obj.strftime('%a %b %d %H:%M:%S IST %Y')
            except ValueError:
                return 'Invalid'


RequisitionHeader_df['Is FOStartDate Valid'] = RequisitionHeader_df.apply(validate_and_format_fosdate, axis=1)

RequisitionHeader_df['cus_FWOStartDate'] = RequisitionHeader_df.apply(convert_fosdate, axis=1)


def validate_and_format_foedate(row):
    if row['cus_IsFrameWorkOrder'].strip().lower() == 'true':
        if pd.isna(row['cus_FWOEndDate']) or row['cus_FWOEndDate'].strip() == '':
            return 'Null or Blank'
        elif len(row['cus_FWOEndDate']) == 8 and row['cus_FWOEndDate'].isdigit():
            return ''
        else:
            return 'Invalid'
    elif pd.notnull(row['cus_FWOEndDate']) and row['cus_FWOEndDate'] != '' and not row['cus_FWOEndDate'].isspace():
        return 'Date must be blank'
    else:
        return ''


def convert_foedate(row):
    if len(row['cus_FWOEndDate']) == 8 and row['cus_FWOEndDate'].isdigit():
        try:
            date_obj = datetime.strptime(row['cus_FWOEndDate'], '%Y%m%d')
            return date_obj.strftime('%a %b %d %H:%M:%S IST %Y')
        except ValueError:
            return 'Invalid'


RequisitionHeader_df['Is FOEndDate Valid'] = RequisitionHeader_df.apply(validate_and_format_foedate, axis=1)

RequisitionHeader_df['cus_FWOEndDate'] = RequisitionHeader_df.apply(convert_foedate, axis=1)

# Check for invalid values in LO boolean fields
valid_LO_boolean_values = ['TRUE', 'FALSE', '']
RequisitionHeader_df['IsLOValid'] = RequisitionHeader_df['cus_IsLimitOrder'].apply(
    lambda x: '' if x.strip().upper() in valid_LO_boolean_values else 'Invalid'
)

# Check for Date validity and convert the date format
def validate_and_format_losdate(row):
    if row['cus_IsLimitOrder'].strip().lower() == 'true':
        if pd.isna(row['cus_LOValidityStartDate']) or row['cus_LOValidityStartDate'].strip() == '':
            return 'Null or Blank'
        elif len(row['cus_LOValidityStartDate']) == 8 and row['cus_LOValidityStartDate'].isdigit():
            return ''
        else:
            return 'Invalid'
    elif pd.notnull(row['cus_LOValidityStartDate']) and row['cus_LOValidityStartDate'] != '' and not row['cus_LOValidityStartDate'].isspace():
        return 'Date must be blank'
    else:
        return ''


def convert_losdate(row):
    if len(row['cus_LOValidityStartDate']) == 8 and row['cus_LOValidityStartDate'].isdigit():
            try:
                date_obj = datetime.strptime(row['cus_LOValidityStartDate'], '%Y%m%d')
                return date_obj.strftime('%a %b %d %H:%M:%S IST %Y')
            except ValueError:
                return 'Invalid'


RequisitionHeader_df['Is LOStartDate Valid'] = RequisitionHeader_df.apply(validate_and_format_losdate, axis=1)

RequisitionHeader_df['cus_LOValidityStartDate'] = RequisitionHeader_df.apply(convert_losdate, axis=1)


def validate_and_format_loedate(row):
    if row['cus_IsLimitOrder'].strip().lower() == 'true':
        if pd.isna(row['cus_LOValidityEndDate']) or row['cus_LOValidityEndDate'].strip() == '':
            return 'Null or Blank'
        elif len(row['cus_LOValidityEndDate']) == 8 and row['cus_LOValidityEndDate'].isdigit():
            return ''
        else:
            return 'Invalid'
    elif pd.notnull(row['cus_LOValidityEndDate']) and row['cus_LOValidityEndDate'] != '' and not row['cus_LOValidityEndDate'].isspace():
        return 'Date must be blank'
    else:
        return ''


def convert_loedate(row):
    if len(row['cus_LOValidityEndDate']) == 8 and row['cus_LOValidityEndDate'].isdigit():
        try:
            date_obj = datetime.strptime(row['cus_LOValidityEndDate'], '%Y%m%d')
            return date_obj.strftime('%a %b %d %H:%M:%S IST %Y')
        except ValueError:
            return 'Invalid'


RequisitionHeader_df['Is LOEndDate Valid'] = RequisitionHeader_df.apply(validate_and_format_loedate, axis=1)

RequisitionHeader_df['cus_LOValidityEndDate'] = RequisitionHeader_df.apply(convert_loedate, axis=1)


# Override the values in few columns with a constant value
SuppressOrder_value = 'TRUE'
RequisitionHeader_df['SuppressOrder'] = SuppressOrder_value
ExternalComment_value = 'FALSE'
RequisitionHeader_df['ExternalComment'] = ExternalComment_value
IsShared_value = 'FALSE'
RequisitionHeader_df['IsShared'] = IsShared_value
IsTeamReceived_value = 'FALSE'
RequisitionHeader_df['IsTeamReceived'] = IsTeamReceived_value
PreparerPasswordAdapter_value = 'PasswordAdapter1'
RequisitionHeader_df['PreparerPasswordAdapter'] = PreparerPasswordAdapter_value
RequesterPasswordAdapter_value = 'PasswordAdapter1'
RequisitionHeader_df['RequesterPasswordAdapter'] = RequesterPasswordAdapter_value

# Merge the RequisitionHeader and CompanyCodeExport
merged_df = pd.merge(RequisitionHeader_df, CompanyCodeExport_df, left_on='CompanyCode', right_on='BUKRS', how='left')

# Validate PO Type -- Start
# Create a new column 'ISPOTypeValid'
RequisitionHeader_df['ISPOTypeValid'] = ''

# Check if at least two out of three columns are "true" after converting to lowercase
RequisitionHeader_df.loc[((RequisitionHeader_df['cus_IsLimitOrder'].str.lower() == 'true') & (RequisitionHeader_df['cus_IsFrameWorkOrder'].str.lower() == 'true')) | ((RequisitionHeader_df['cus_IsLimitOrder'].str.lower() == 'true') & (RequisitionHeader_df['IsServiceRequisition'].str.lower() == 'true')) | ((RequisitionHeader_df['cus_IsFrameWorkOrder'].str.lower() == 'true') & (RequisitionHeader_df['IsServiceRequisition'].str.lower() == 'true')), 'ISPOTypeValid'] = 'Invalid POType'

# Validate PO Type -- End

# FWO Dates validation -- Start
RequisitionHeader_df['cus_FWOStartDate'] = RequisitionHeader_df['cus_FWOStartDate'].str.replace(' IST', '', regex=False)
RequisitionHeader_df['cus_FWOEndDate'] = RequisitionHeader_df['cus_FWOEndDate'].str.replace(' IST', '', regex=False)

# Convert columns to datetime
RequisitionHeader_df['cus_FWOStartDate'] = pd.to_datetime(RequisitionHeader_df['cus_FWOStartDate'])
RequisitionHeader_df['cus_FWOEndDate'] = pd.to_datetime(RequisitionHeader_df['cus_FWOEndDate'])

# Define the validation function
def validate_dates(row):
    # Check for NaT values
    if pd.isna(row['cus_FWOStartDate']) or pd.isna(row['cus_FWOEndDate']):
        return ''

    if row['cus_FWOEndDate'] >= row['cus_FWOStartDate']:
        return ''
    else:
        return 'FWO EndDate invalid'


# Apply the validation function to the DataFrame
RequisitionHeader_df['FWODatesValidation'] = RequisitionHeader_df.apply(validate_dates, axis=1)

# FWO Dates validation -- End

# LO Dates Validation -- Start
RequisitionHeader_df['cus_LOValidityStartDate'] = RequisitionHeader_df['cus_LOValidityStartDate'].str.replace(' IST', '', regex=False)
RequisitionHeader_df['cus_LOValidityEndDate'] = RequisitionHeader_df['cus_LOValidityEndDate'].str.replace(' IST', '', regex=False)

# Convert columns to datetime
RequisitionHeader_df['cus_LOValidityStartDate'] = pd.to_datetime(RequisitionHeader_df['cus_LOValidityStartDate'])
RequisitionHeader_df['cus_LOValidityEndDate'] = pd.to_datetime(RequisitionHeader_df['cus_LOValidityEndDate'])


# Define the validation function
def validate_dates_lo(row):
    # Check for NaT values
    if pd.isna(row['cus_LOValidityStartDate']) or pd.isna(row['cus_LOValidityEndDate']):
        return ''

    if row['cus_LOValidityEndDate'] >= row['cus_LOValidityStartDate']:
        return ''
    else:
        return 'LO EndDate Invalid'


# Apply the validation function to the DataFrame
RequisitionHeader_df['LODatesValidation'] = RequisitionHeader_df.apply(validate_dates_lo, axis=1)

# LO Dates Validation -- End

# Override the values in the output column based on the merged df
merged_df['OriginatingSystem'] = merged_df.apply(
    lambda row: 'PMA-DSA-IN' if row['CompanyCode'] == row['BUKRS'] and row['FSTVA'] == 'DSA1' and row['cus_Country_UniqueName'] == 'IN' else
                ('PMA-DSA-MU' if row['CompanyCode'] == row['BUKRS'] and row['FSTVA'] == 'DSA1' and row['cus_Country_UniqueName'] == 'MU' else row['OriginatingSystem']),
    axis=1
)

# Generate the output file
output_file_name = f'RequisitionHeaderWithValidations.csv'
output_path = os.path.join(folder_path, output_file_name)

# Save the resulting DataFrame
try:
    RequisitionHeader_df.to_csv(output_path, index=False)
    print(f"'{output_file_name}' generated successfully.")
except Exception as e:
    print(f"Error saving the file: {e}")
    raise

# Create a combined key for checking valid ReqNum-Line combo
RequisitionLine_df['ReqNum_Line'] = RequisitionLine_df['Requisition_Number'] + '-' + RequisitionLine_df['Line_Number']

# Check for valid ReqNum-Line combo based on the combined key
RequisitionLine_df['IsReqNumLineComboValid'] = RequisitionLine_df['ReqNum_Line'].duplicated(keep=False).apply(lambda x: 'Invalid' if x else '')

# Drop the additional columns added during the merge if not needed
RequisitionLine_df.drop(columns=['ReqNum_Line'], inplace=True)

# Check for blank values
RequisitionLine_df['IsReqNoValid'] = RequisitionLine_df['Requisition_Number'].isna() | RequisitionLine_df['Requisition_Number'].str.strip().eq('')
RequisitionLine_df['IsReqNoValid'] = RequisitionLine_df['IsReqNoValid'].apply(lambda x: 'Blank' if x else '')

# Group the split table by 'number' and 'line'
split_grouped = RequisitionSplit_df.groupby(['Requisition_Number', 'Line_Number'])

# Set the pandas option to opt-in to the future behavior to avoid warning
pd.set_option('future.no_silent_downcasting', True)


# Function to check split conditions
def check_split_conditions(row):
    requisition_number = row['Requisition_Number']
    line_number = row['Line_Number']
    act_type = row['SplitAccountingType']
    unit_price = float(row['Unit_Price']) * float(row['Quantity']) if row['Unit_Price'] and row['Quantity'] else 0.0
    qty = float(row['Quantity']) if row['Quantity'] else 0.0

    if (requisition_number, line_number) in split_grouped.groups:
        group = split_grouped.get_group((requisition_number, line_number))
        perc_sum = group['Percentage'].replace('', 0).astype(float).sum()
        qty_sum = group['Quantity'].replace('', 0).astype(float).sum()
        price_sum = group['Amount'].replace('', 0).astype(float).sum()

        if act_type == '_Percentage' and perc_sum != 100:
            return 'invalid total Percentage'
        elif act_type == '_Quantity' and qty_sum != qty:
            return 'invalid total Quantity'
        elif act_type == '_Amount' and price_sum != unit_price:
            return 'invalid total Price'
    return ''


# Apply the split check function to the merged DataFrame
RequisitionLine_df['DoesLineHaveValidSplits'] = RequisitionLine_df.apply(check_split_conditions, axis=1)

# Check for blank values
RequisitionLine_df['IsDescriptionValid'] = RequisitionLine_df['Item_Description'].isna() | RequisitionLine_df['Item_Description'].str.strip().eq('')
RequisitionLine_df['IsDescriptionValid'] = RequisitionLine_df['IsDescriptionValid'].apply(lambda x: 'Invalid' if x else '')
RequisitionLine_df['IsCurrencyValid'] = RequisitionLine_df['Currency'].isna() | RequisitionLine_df['Currency'].str.strip().eq('')
RequisitionLine_df['IsCurrencyValid'] = RequisitionLine_df['IsCurrencyValid'].apply(lambda x: 'Blank' if x else '')

# Check for invalid Item cat values
valid_values = ['M', 'S']
RequisitionLine_df['IsItemCategoryValid'] = RequisitionLine_df['Item_Category'].apply(lambda x: '' if x in valid_values else 'Invalid')

# Check for invalid values in RSE fields
valid_rse_values = ['TRUE', 'FALSE', '']
RequisitionLine_df['IsRequiresServiceEntryValid'] = RequisitionLine_df['RequiresServiceEntry'].apply(
    lambda x: '' if x.strip().upper() in valid_rse_values else 'Invalid'
)

# Check for invalid values in SC fields
valid_sc_values = ['TRUE', 'FALSE']
RequisitionLine_df['IsServiceChildValid'] = RequisitionLine_df['ServiceChild'].apply(
    lambda x: '' if x.strip().upper() in valid_sc_values else 'Invalid'
)

# Override RequiresServiceEntry for service child
condition = RequisitionLine_df['ServiceChild'] == 'TRUE'
RequisitionLine_df.loc[condition, 'RequiresServiceEntry'] = ''

# Convert columns to strings
RequisitionLine_df['RequiresServiceEntry'] = RequisitionLine_df['RequiresServiceEntry'].astype(str)
RequisitionLine_df['ServiceChild'] = RequisitionLine_df['ServiceChild'].astype(str)
RequisitionLine_df['ParentLineNumber'] = RequisitionLine_df['ParentLineNumber'].astype(str)


# Check valid Parent Child combo
condition1 = ((RequisitionLine_df['RequiresServiceEntry'].str.lower() == 'false') | (RequisitionLine_df['RequiresServiceEntry'] == '')) & (RequisitionLine_df['ServiceChild'].str.lower() == 'false') & (RequisitionLine_df['ParentLineNumber'] == '')
condition2 = (RequisitionLine_df['RequiresServiceEntry'].str.lower() == 'true') & (RequisitionLine_df['ServiceChild'].str.lower() == 'false') & (RequisitionLine_df['ParentLineNumber'] == '')
condition3 = ((RequisitionLine_df['RequiresServiceEntry'].str.lower() == 'false') | (RequisitionLine_df['RequiresServiceEntry'] == '')) & (RequisitionLine_df['ServiceChild'].str.lower() == 'true') & (RequisitionLine_df['ParentLineNumber'] != '')


valid_condition = condition1 | condition2 | condition3

#RequisitionLine_df['ParentChildComboValid'] = np.where(valid_condition, '', 'Invalid')

# Initialize the column with 'Invalid'
RequisitionLine_df['ParentChildComboValid'] = 'Invalid'

# Update the column where the condition is valid
RequisitionLine_df.loc[valid_condition, 'ParentChildComboValid'] = ''

# Check for Date validity and convert the date format
def validate_and_format_ssdate(row):
    if row['RequiresServiceEntry'] == 'True':
        if pd.isna(row['ServiceStartDate']) or row['ServiceStartDate'].strip() == '':
            return 'Null Or Blank'
        elif len(row['ServiceStartDate']) == 8 and row['ServiceStartDate'].isdigit():
            return ''
        else:
            return 'Invalid Input'
    else:
        return ''

def convert_ssdate(row):
    if len(row['ServiceStartDate']) == 8 and row['ServiceStartDate'].isdigit():
        try:
            date_obj = datetime.strptime(row['ServiceStartDate'], '%Y%m%d')
            return date_obj.strftime('%a %b %d %H:%M:%S IST %Y')
        except ValueError:
            return 'Invalid'


RequisitionLine_df['IsServiceStartDateValid'] = RequisitionLine_df.apply(validate_and_format_ssdate, axis=1)

RequisitionLine_df['ServiceStartDate'] = RequisitionLine_df.apply(convert_ssdate, axis=1)


def validate_and_format_sedate(row):
    if row['RequiresServiceEntry'] == 'True':
        if pd.isna(row['ServiceEndDate']) or row['ServiceEndDate'].strip() == '':
            return 'Null Or Blank'
        elif len(row['ServiceEndDate']) == 8 and row['ServiceEndDate'].isdigit():
            return ''
        else:
            return 'Invalid Input'
    else:
        return ''

def convert_sedate(row):
    if len(row['ServiceEndDate']) == 8 and row['ServiceEndDate'].isdigit():
        try:
            date_obj = datetime.strptime(row['ServiceEndDate'], '%Y%m%d')
            return date_obj.strftime('%a %b %d %H:%M:%S IST %Y')
        except ValueError:
            return 'Invalid'


RequisitionLine_df['IsServiceEndDateValid'] = RequisitionLine_df.apply(validate_and_format_sedate, axis=1)

RequisitionLine_df['ServiceEndDate'] = RequisitionLine_df.apply(convert_sedate, axis=1)


# Service Dates validation -- Start
RequisitionLine_df['ServiceStartDate'] = RequisitionLine_df['ServiceStartDate'].str.replace(' IST', '', regex=False)
RequisitionLine_df['ServiceEndDate'] = RequisitionLine_df['ServiceEndDate'].str.replace(' IST', '', regex=False)

# Convert columns to datetime
RequisitionLine_df['ServiceStartDate'] = pd.to_datetime(RequisitionLine_df['ServiceStartDate'])
RequisitionLine_df['ServiceEndDate'] = pd.to_datetime(RequisitionLine_df['ServiceEndDate'])


# Define the validation function
def validate_dates_sd(row):
    # Check for NaT values
    if pd.isna(row['ServiceStartDate']) or pd.isna(row['ServiceEndDate']):
        return ''

    if row['ServiceEndDate'] >= row['ServiceStartDate']:
        return ''
    else:
        return 'ServiceEndDate is invalid'


# Apply the validation function to the DataFrame
RequisitionLine_df['SDatesValidation'] = RequisitionLine_df.apply(validate_dates_sd, axis=1)

# Service Dates validation -- End


# Check for Valid currency
RequisitionLine_df['IsCurrencyValid'] = RequisitionLine_df['Currency'].isin(CurrencyGlobalTable_df['ID']).apply(lambda x: '' if x else 'Invalid')

# Check for Valid currency
RequisitionLine_df['IsMaxAmtCurrencyValid'] = np.where(RequisitionLine_df['RequiresServiceEntry'].str.lower() == 'true', RequisitionLine_df['MaximumAmountCurrency'].isin(CurrencyGlobalTable_df['ID']).apply(lambda x: '' if x else 'Invalid'), '')

# Check for Valid currency
RequisitionLine_df['IsExpAmtCurrencyValid'] = np.where(RequisitionLine_df['RequiresServiceEntry'].str.lower() == 'true', RequisitionLine_df['ExpectedAmountCurrency'].isin(CurrencyGlobalTable_df['ID']).apply(lambda x: '' if x else 'Invalid'), '')

# Check for Valid currency -- Start
# Merge RDF with HDF on Rnum to get IsL value in RDF
lmcrmerged_df = RequisitionLine_df.merge(RequisitionHeader_df, on='Requisition_Number', how='left')

# Check if LCr value of RDF exists in the list of ID in CDF only if IsL is "true"
lmcrmerged_df['IsLOMaxCurrencyValid'] = np.where(
    (lmcrmerged_df['cus_IsLimitOrder'].str.lower() == 'true'),
    lmcrmerged_df['cus_LOMaxAmount.Currency.UniqueName'].isin(CurrencyGlobalTable_df['ID']).apply(lambda x: '' if x else 'Invalid'),
    ''
)

# Assign the result to RDF
RequisitionLine_df['IsLOMaxCurrencyValid'] = lmcrmerged_df['IsLOMaxCurrencyValid']

# Drop the merged DataFrame
del lmcrmerged_df

# Check for Valid currency -- End

# Check for Valid currency -- Start
# Merge RDF with HDF on Rnum to get IsL value in RDF
lecrmerged_df = RequisitionLine_df.merge(RequisitionHeader_df, on='Requisition_Number', how='left')

# Check if LCr value of RDF exists in the list of ID in CDF only if IsL is "true"
lecrmerged_df['IsLOExpCurrencyValid'] = np.where(
    (lecrmerged_df['cus_IsLimitOrder'].str.lower() == 'true'),
    lecrmerged_df['cus_LOExpectedAmount.Currency.UniqueName'].isin(CurrencyGlobalTable_df['ID']).apply(lambda x: '' if x else 'Invalid'),
    ''
)

# Assign the result to RDF
RequisitionLine_df['IsLOExpCurrencyValid'] = lecrmerged_df['IsLOExpCurrencyValid']

# Drop the merged DataFrame
del lecrmerged_df

# Check for Valid currency -- End

# Function to validate Uprice
def validate_uprice(row):
    uprice = row['Unit_Price']

    # Check if Uprice is blank or null
    if pd.isnull(uprice) or uprice == '':
        return 'Blank or Null'

    # Temporarily convert Uprice to numeric
    try:
        numeric_value = float(uprice)
    except ValueError:
        return 'Invalid'

    # Check if the value is numeric with decimal precision up to 2
    if numeric_value == round(numeric_value, 2):
        return ''
    else:
        return 'Invalid'


# Apply the validation function to each row
RequisitionLine_df['IsUnitPriceValid'] = RequisitionLine_df.apply(validate_uprice, axis=1)

# Sum the amounts for Max Amt validation -- Start

# create temp DF for grouping
temp_RequisitionLine_df = RequisitionLine_df.copy()


# Define the function to process each group
def process_group(group):
    # Convert RSE to lowercase
    group['RequiresServiceEntry'] = group['RequiresServiceEntry'].str.lower()
    # Convert Qty and UPrice to numeric
    group['Quantity'] = pd.to_numeric(group['Quantity'])
    group['Unit_Price'] = pd.to_numeric(group['Unit_Price'])
    # group['ExpectedAmount'] = pd.to_numeric(group['ExpectedAmount'])

    # Initialize sum_value for the parent group
    sum_value = 0

    # Group by PLN within the Rnum group
    for name, sub_group in group.groupby('ParentLineNumber'):
        if name:  # Check if PLN is not null or blank
            # Calculate the sum of (Qty * UPrice) for the sub-group
            sub_sum_value = (sub_group['Quantity'] * sub_group['Unit_Price']).sum()
            # Add the sub_sum_value to the parent group's sum_value
            sum_value += sub_sum_value

    # Store the sum value in all rows of the parent group
    group['SumValue'] = sum_value

    return group


# Apply the function to each group in temp df
temp_RequisitionLine_df = temp_RequisitionLine_df.groupby('Requisition_Number', group_keys=False).apply(process_group)
# print(temp_RequisitionLine_df)

# Reset the index of the temporary DataFrame
temp_RequisitionLine_df = temp_RequisitionLine_df.reset_index(drop=True)

# Merge the SumValue back to the original RDF
RequisitionLine_df = RequisitionLine_df.merge(temp_RequisitionLine_df[['Requisition_Number', 'Line_Number', 'SumValue']], on=['Requisition_Number', 'Line_Number'], how='left')

# Drop temp df
del temp_RequisitionLine_df


# Validate Max amount --Start

# Function to validate MaxAmount
def validate_maxamt(row):
    maxamt = row['MaximumAmount']

    # Check if MaxAmount is blank or null
    if pd.isnull(maxamt) or maxamt == '':
        return 'Blank or Null'

    # Temporarily convert MaxAmount to numeric
    try:
        numeric_value = float(maxamt)
    except ValueError:
        return 'Num conversion failed'

    # Check if the value is numeric with decimal precision up to 2
    if numeric_value == round(numeric_value, 2) and (numeric_value >= (float(row['ExpectedAmount']) + row['SumValue'])):
        return ''
    else:
        return 'Invalid decimal/Max<Total'


# Apply the validation function to each row
RequisitionLine_df['IsMaxAmountValid'] = np.where(RequisitionLine_df['RequiresServiceEntry'].str.lower() == 'true', RequisitionLine_df.apply(validate_maxamt, axis=1), '')


# Validate Max amount -- End

# Function to validate ExpAmount
def validate_expamt(row):
    expamt = row['ExpectedAmount']

    # Check if ExpAmount is blank or null
    if pd.isnull(expamt) or expamt == '':
        return 'Blank or Null'

    # Temporarily convert ExpAmount to numeric
    try:
        numeric_value = float(expamt)
    except ValueError:
        return 'Num conversion failed'

    # Check if the value is numeric with decimal precision up to 2
    if numeric_value == round(numeric_value, 2) and numeric_value < float(row['MaximumAmount']):
        return ''
    else:
        return 'Invalid decimal/Exp>Max'


# Apply the validation function to each row
RequisitionLine_df['IsExpAmountValid'] = np.where(RequisitionLine_df['RequiresServiceEntry'].str.lower() == 'true', RequisitionLine_df.apply(validate_expamt, axis=1), '')


# Validate LO Max Amount -- Start

# Merge RDF with HDF on Rnum to get IsL value in RDF
lmamtmerged_df = RequisitionLine_df.merge(RequisitionHeader_df, on='Requisition_Number', how='left')

# Function to validate LOMaxAmount
def validate_lomaxamt(row):
    lomaxamt = row['cus_LOMaxAmount.Amount']
    is_l_value = row['cus_IsLimitOrder']

    # Check if LOMaxAmount is blank or null
    if is_l_value.lower() == 'true':
        if pd.isnull(lomaxamt) or lomaxamt == '':
            return 'Blank or Null'

    # Temporarily convert LOMaxAmount to numeric
        else:
            try:
                numeric_value = float(lomaxamt)
            except ValueError:
                return 'Num conversion failed'

    # Check if the value is numeric with decimal precision up to 2
        if numeric_value == round(numeric_value, 2) and numeric_value >= row['SumValue']:
            return ''
        else:
            return 'Invalid decimal/Max<Sum'

    elif pd.isnull(lomaxamt) or lomaxamt == '':
        return ''
    else:
        return 'Invalid'


# Apply the validation function to each row
lmamtmerged_df['IsLOMaxAmountValid'] = lmamtmerged_df.apply(validate_lomaxamt, axis=1)

# Assign the result to RDF
RequisitionLine_df['IsLOMaxAmountValid'] = lmamtmerged_df['IsLOMaxAmountValid']

# Drop the merged DataFrame
del lmamtmerged_df

# Validate LO Max Amt -- End

# Validate LO Exp Amount -- Start
# Merge RDF with HDF on Rnum to get IsL value in RDF
leamtmerged_df = RequisitionLine_df.merge(RequisitionHeader_df, on='Requisition_Number', how='left')

# Function to validate LOExpAmount
def validate_loexpamt(row):
    loexpamt = row['cus_LOExpectedAmount.Amount']
    is_l_value = row['cus_IsLimitOrder']

    # Check if LOExpAmount is blank or null
    if is_l_value.lower() == 'true':
        if pd.isnull(loexpamt) or loexpamt == '':
            return 'Blank or Null'

    # Temporarily convert LOExpAmount to numeric
        else:
            try:
                numeric_value = float(loexpamt)
            except ValueError:
                return 'Num conversion failed'

    # Check if the value is numeric with decimal precision up to 2
        if numeric_value == round(numeric_value, 2) and numeric_value <= float(row['cus_LOMaxAmount.Amount']):
            return ''
        else:
            return 'Decimal/Exp>Max'

    elif pd.isnull(loexpamt) or loexpamt == '':
        return ''
    else:
        return 'Invalid'


# Apply the validation function to each row
leamtmerged_df['IsLOExpAmountValid'] = leamtmerged_df.apply(validate_loexpamt, axis=1)

# Assign the result to RDF
RequisitionLine_df['IsLOExpAmountValid'] = leamtmerged_df['IsLOExpAmountValid']

# Drop the merged DataFrame
del leamtmerged_df

# Validate LO Exp Amt -- End

# Function to validate Qty
def validate_qty(row):
    qty = row['Quantity']
    unit = row['Unit_Of_Measure']

    # Check if Qty is blank or null
    if pd.isnull(qty) or qty == '':
        return 'Null or Blank'

    # Temporarily convert Qty to numeric
    try:
        numeric_value = float(qty)
    except ValueError:
        return 'Invalid num/dec'

    # Check if the value is numeric with decimal precision up to 2
    if numeric_value != round(numeric_value, 2):
        return 'Invalid num/dec'

    # Check if the value is a whole number using percentage calculation
    if numeric_value % 1 != 0:
        # Check the unit value and compare with UM in UOM DataFrame
        uom_row = UnitOfMeasureExport_df[UnitOfMeasureExport_df['UniqueName'] == unit]
        if not uom_row.empty:
            anw_value = uom_row.iloc[0]['AllowNonWhole']
            if anw_value != 'Yes':
                return 'NonWholeNotAllowed'

    return ''


# Apply the validation function to each row in Line DataFrame
RequisitionLine_df['IsQtyValid'] = RequisitionLine_df.apply(validate_qty, axis=1)

# Check for Valid UOM
RequisitionLine_df['IsUOMValid'] = RequisitionLine_df['Unit_Of_Measure'].isin(UnitOfMeasureExport_df['UniqueName']).apply(lambda x: '' if x else 'Invalid')

# Check for Active POrg
RequisitionLine_df['IsPOrgActive'] = RequisitionLine_df['Purch_Org'].isin(PurchaseOrgExport_df['EKORG']).apply(lambda x: '' if x else 'Inactive')

# Filter GREntry DataFrame for RType 'PoPu'
grentry_popu_df = GenericRelationEntryExport_df[GenericRelationEntryExport_df['RelationType.UniqueName'] == 'POrgToPUMapping'].copy()

# Create combined key in GREntry DataFrame
grentry_popu_df.loc[:, 'CombinedKey'] = grentry_popu_df['LeftId'] + grentry_popu_df['RightId']

# Create a temporary DataFrame for Line and Req combined keys
temp_df = RequisitionLine_df.merge(RequisitionHeader_df, on='Requisition_Number', how='left')
temp_df['CombinedKey'] = temp_df['Purch_Org'] + temp_df['CompanyCode']

# Function to validate POrgPU Combo
def validate_porgpu_combo(row, valid_keys):
    if row['CombinedKey'] not in valid_keys:
        return 'Invalid POrgPU Combo'
    return ''

# Get the list of valid combined keys from GREntry DataFrame
valid_combined_keys = grentry_popu_df['CombinedKey'].tolist()

# Apply the validation function to each row in the temporary DataFrame
temp_df['IsPOrgValid'] = temp_df.apply(validate_porgpu_combo, axis=1, valid_keys=valid_combined_keys)

# Select only the necessary columns to merge back
validation_results = temp_df[['Requisition_Number', 'Line_Number', 'IsPOrgValid']]

# Merge the IsPOrgValid column back to the original line_df
RequisitionLine_df = RequisitionLine_df.merge(validation_results, on=['Requisition_Number', 'Line_Number'], how='left')

# Check for invalid SplitAcctType values
valid_sat_values = ['_Percentage', '_Quantity', '_Amount']
RequisitionLine_df['IsSplitAcctTypeValid'] = RequisitionLine_df['SplitAccountingType'].apply(lambda x: '' if x in valid_sat_values else 'Invalid')

# Check for Valid Account Type
RequisitionLine_df['IsAcctTypeValid'] = RequisitionLine_df['Account_Type'].isin(AccountTypeExport_df['UniqueName']).apply(lambda x: '' if x else 'Invalid')

# Check for Valid Account Category
RequisitionLine_df['IsAcctCatValid'] = RequisitionLine_df['Account_Assignment'].isin(AccountCategoryExport_df['KNTTP']).apply(lambda x: '' if x else 'Invalid')

# Check for Active Plant
RequisitionLine_df['IsPlantActive'] = RequisitionLine_df['ShipTo'].isin(PlantExport_df['WERKS']).apply(lambda x: '' if x else 'Inactive')

# Temp data frame for PlantCC combined key
plant_cc_df = PlantExport_df.copy()

# Create combined key in Plant DataFrame
plant_cc_df.loc[:, 'CombinedKeyA'] = PlantExport_df['WERKS'] + PlantExport_df['BUKRS']

# Create a temporary DataFrame for Line and Req combined keys
temp_rl_df = RequisitionLine_df.merge(RequisitionHeader_df, on='Requisition_Number', how='left')
temp_rl_df['CombinedKeyB'] = temp_rl_df['ShipTo'] + temp_rl_df['CompanyCode']

# Function to validate PlantCC Combo
def validate_plantcc_combo(row, valid_pc_keys):
    if row['CombinedKeyB'] not in valid_pc_keys:
        return 'Invalid PlantCC Combo'
    return ''

# Get the list of valid combined keys from Plant DataFrame
valid_pccombined_keys = plant_cc_df['CombinedKeyA'].tolist()

# Apply the validation function to each row in the temporary DataFrame
temp_rl_df['IsPlantValid'] = temp_rl_df.apply(validate_plantcc_combo, axis=1, valid_pc_keys=valid_pccombined_keys)

# Select only the necessary columns to merge back
validation_pc_results = temp_rl_df[['Requisition_Number', 'Line_Number', 'IsPlantValid']]

# Merge the IsPlantValid column back to the original line_df
RequisitionLine_df = RequisitionLine_df.merge(validation_pc_results, on=['Requisition_Number', 'Line_Number'], how='left')

# Create combined key in PPOrg DataFrame
PlantPurchaseOrgComboExport_df['WEEK'] = PlantPurchaseOrgComboExport_df['WERKS'] + PlantPurchaseOrgComboExport_df['EKORG']

# Create combined key in Line DataFrame for validation
RequisitionLine_df['StOrg'] = RequisitionLine_df['ShipTo'] + RequisitionLine_df['Purch_Org']

# Function to validate PlantPOrg Combo
def validate_plantporg_combo(row, valid_keys):
    if row['StOrg'] not in valid_keys:
        return 'Invalid'
    return ''

# Get the list of valid combined keys from PPOrg DataFrame
valid_week_keys = PlantPurchaseOrgComboExport_df['WEEK'].tolist()

# Apply the validation function to each row in the Line DataFrame
RequisitionLine_df['IsPlantPOrgValid'] = RequisitionLine_df.apply(validate_plantporg_combo, axis=1, valid_keys=valid_week_keys)

# Drop the CombinedKey columns after validation
RequisitionLine_df = RequisitionLine_df.drop(columns=['StOrg'])
PlantPurchaseOrgComboExport_df = PlantPurchaseOrgComboExport_df.drop(columns=['WEEK'])

# Create combined key in SupPOrg DataFrame
PurchaseOrgSupplierComboExport_df['LORG'] = PurchaseOrgSupplierComboExport_df['LIFNR'] + PurchaseOrgSupplierComboExport_df['EKORG']

# Create combined key in Line DataFrame for validation
RequisitionLine_df['SupOrg'] = RequisitionLine_df['Supplier'] + RequisitionLine_df['Purch_Org']

# Function to validate SupPOrg Combo
def validate_supporg_combo(row, valid_sp_keys):
    if row['SupOrg'] not in valid_sp_keys:
        return 'Invalid SupPOrg Combo'
    return ''

# Get the list of valid combined keys from SupPOrg DataFrame
valid_lorg_keys = PurchaseOrgSupplierComboExport_df['LORG'].tolist()

# Apply the validation function to each row in the Line DataFrame
RequisitionLine_df['IsSupPOrgValid'] = RequisitionLine_df.apply(validate_supporg_combo, axis=1, valid_sp_keys=valid_lorg_keys)


# Drop the CombinedKey columns after validation
RequisitionLine_df = RequisitionLine_df.drop(columns=['SupOrg'])
PurchaseOrgSupplierComboExport_df = PurchaseOrgSupplierComboExport_df.drop(columns=['LORG'])

# Function to create combined keys
def create_spucombined_keys(row):
    sup = row['VendorID']
    # Remove double quotes and split by comma
    pu_values = row['PurchasingUnits'].replace('"', '').split(',')
    combined_keys = [str(sup) + pu for pu in pu_values]
    return combined_keys

# Temp data frame for SupCon combined key
supcon_df = SupplierConsolidatedExport_df.copy()

# Apply the function to each row and explode the list of combined keys into separate rows
supcon_df['SupPu'] = supcon_df.apply(create_spucombined_keys, axis=1)
supcon_exploded_df = supcon_df.explode('SupPu').reset_index(drop=True)

# Create a temporary DataFrame for Line and Req combined keys
temp_rqln_df = RequisitionLine_df.merge(RequisitionHeader_df, on='Requisition_Number', how='left')
temp_rqln_df['CombinedKeyC'] = temp_rqln_df['Supplier'] + temp_rqln_df['CompanyCode']

# Function to validate Supplier PU Combo
def validate_suppu_combo(row, valid_keys):
    if row['CombinedKeyC'] not in valid_keys:
        return 'Invalid Supplier PU Combo'
    return ''

# Get the list of valid combined keys from Plant DataFrame
valid_supconcombined_keys = supcon_exploded_df['SupPu'].tolist()

# Apply the validation function to each row in the temporary DataFrame
temp_rqln_df['IsSupplierPUValid'] = temp_rqln_df.apply(validate_suppu_combo, axis=1, valid_keys=valid_supconcombined_keys)

# Select only the necessary columns to merge back
validation_suppu_results = temp_rqln_df[['Requisition_Number', 'Line_Number', 'IsSupplierPUValid']]

# Merge the IsSupplierPUValid column back to the original line_df
RequisitionLine_df = RequisitionLine_df.merge(validation_suppu_results, on=['Requisition_Number', 'Line_Number'], how='left')

# Create combined key in SLoc DataFrame
SupplierLocationConsolidatedExport_df['SSLoc'] = SupplierLocationConsolidatedExport_df['VendorID'] + SupplierLocationConsolidatedExport_df['LocationID']

# Create combined key in Line DataFrame for validation
RequisitionLine_df['SupSLoc'] = RequisitionLine_df['Supplier'] + RequisitionLine_df['Supplier_Location']

# Function to validate SupPOrg Combo
def validate_ssloc_combo(row, valid_keys):
    if row['SupSLoc'] not in valid_keys:
        return 'Invalid Supplier To Loc Combo'
    return ''

# Get the list of valid combined keys from SLoc DataFrame
valid_sloc_keys = SupplierLocationConsolidatedExport_df['SSLoc'].tolist()

# Apply the validation function to each row in the Line DataFrame
RequisitionLine_df['IsSupToLocValid'] = RequisitionLine_df.apply(validate_ssloc_combo, axis=1, valid_keys=valid_sloc_keys)


# Drop the CombinedKey columns after validation
RequisitionLine_df = RequisitionLine_df.drop(columns=['SupSLoc'])
SupplierLocationConsolidatedExport_df = SupplierLocationConsolidatedExport_df.drop(columns=['SSLoc'])

# Interstate Validation for DSA IN ----


def interstate_validation(row, ext_df, sl_df, plnt_df):
    if row['Purch_Org'] == 8800 and row['RequiresServiceEntry'] != True and (
            pd.isnull(row['ParentLineNumber']) or row['ParentLineNumber'] == ''):
        slu_value = row['Supplier_Location']

        # Lookup in Ext data frame
        ext_match = DeloitteSupplierExtensionDataExport_df[
            DeloitteSupplierExtensionDataExport_df['UniqueName'] == slu_value]
        if ext_match.empty:
            return "Registration data missing"

        vclass_value = ext_match.iloc[0]['cus_GSTVendorClassification']
        if vclass_value != 0:
            return ""

        # Lookup in SL data frame
        sl_match = SupplierLocationConsolidatedExport_df[sl_df['LocationID'] == slu_value]
        if sl_match.empty:
            return "Location missing"

        ctry_value = sl_match.iloc[0]['Country']
        if ctry_value != "IN":
            return ""

        reg_value = sl_match.iloc[0]['Region']

        # Lookup in Plnt data frame
        plnt_match = PlantExport_df[PlantExport_df['WERKS'] == row['ShipTo']]
        if plnt_match.empty:
            return "Plant missing"

        rgn_value = plnt_match.iloc[0]['REGIO']
        if reg_value != rgn_value:
            return "Interstate Error"

        return ""
    return ""


# Apply the function to the Line data frame
RequisitionLine_df['InterstateValidation'] = RequisitionLine_df.apply(interstate_validation, axis=1, ext_df=DeloitteSupplierExtensionDataExport_df, sl_df=SupplierLocationConsolidatedExport_df, plnt_df=PlantExport_df)

# MG Classification Validation
# Step 1: Group by RNum
grouped = RequisitionLine_df.groupby('Requisition_Number')

# Initialize an empty list to store results
results = []

# Step 2: Iterate through each group
for name, group in grouped:
    # Create combined keys
    group['MGCCombinedKey'] = group['Requisition_Number'].astype(str) + group['Line_Number'].astype(str)
    group['POrgCCode'] = group['Purch_Org'] + ':' + group['Commodity_Code']

    # Step 3: Check for matches in MGClass
    mg_class_check = "MG not classified"
    for key in group['POrgCCode']:
        if key in CustomMaterialGroupCategoryClassificationExport_df['UniqueName'].values:
            cat_values = CustomMaterialGroupCategoryClassificationExport_df[CustomMaterialGroupCategoryClassificationExport_df['UniqueName'] == key]['cus_Category'].values
            if any(':' in cat for cat in cat_values):
                mg_class_check = ""
                break
            elif len(set(cat_values)) > 1:
                mg_class_check = "MGClassification Error"
                break
            else:
                mg_class_check = ""

    # Append the result for this group
    group['MGClassCheck'] = mg_class_check
    results.append(group)

# Concatenate all groups back into a single dataframe
RequisitionLine_df = pd.concat(results)

# Drop the CombinedKey columns after validation
RequisitionLine_df = RequisitionLine_df.drop(columns=['MGCCombinedKey'])
RequisitionLine_df = RequisitionLine_df.drop(columns=['POrgCCode'])

# Check if Parent linked to child exists--Start
# Create combined keys for RNum+LNum and RNum+PLN
RequisitionLine_df['RNum_LNum_RL'] = RequisitionLine_df['Requisition_Number'] + RequisitionLine_df['Line_Number']
RequisitionLine_df['RNum_PLN_RL'] = RequisitionLine_df['Requisition_Number'] + RequisitionLine_df['ParentLineNumber']

# Store all RNum+LNum combined keys in a list
RNum_LNum_RL_list = RequisitionLine_df['RNum_LNum_RL'].tolist()

# Initialize the Exists column to True
RequisitionLine_df['Exists'] = True

# Check if the combined key of RNum+PLN exists in the list of RNum+LNum values
RequisitionLine_df.loc[RequisitionLine_df['ServiceChild'].str.strip().str.lower() == 'true', 'Exists'] = RequisitionLine_df['RNum_PLN_RL'].apply(lambda x: x in RNum_LNum_RL_list)

# Initialize Validation column
RequisitionLine_df['IsParentValid'] = ''

# Set Validation column to 'Invalid' where Exists is False
RequisitionLine_df.loc[RequisitionLine_df['Exists'] == False, 'IsParentValid'] = 'Invalid'

# Drop the helper columns
RequisitionLine_df = RequisitionLine_df.drop(columns=['RNum_LNum_RL','RNum_PLN_RL', 'Exists'])

# Check if Parent linked to child exists--End

# Drop sum column used for max amt validation
RequisitionLine_df = RequisitionLine_df.drop(columns=['SumValue'])

# Generate the output file
output_file_name = f'RequisitionLineWithValidations.csv'
output_path = os.path.join(folder_path, output_file_name)

# Save the resulting DataFrame
try:
    RequisitionLine_df.to_csv(output_path, index=False)
    print(f"'{output_file_name}' generated successfully.")
except Exception as e:
    print(f"Error saving the file: {e}")
    raise

# Create a combined key for checking valid ReqNum-Line combo
RequisitionSplit_df['RLNc'] = RequisitionSplit_df['Requisition_Number'] + '-' + RequisitionSplit_df['Line_Number'] + '-' + RequisitionSplit_df['NumberInCollection']

# Check for valid Req-Line-Split combo based on the combined key
RequisitionSplit_df['IsReqLineSplitComboValid'] = RequisitionSplit_df['RLNc'].duplicated(keep=False).apply(lambda x: 'Invalid' if x else '')

# Drop the additional columns added during the merge if not needed
RequisitionSplit_df.drop(columns=['RLNc'], inplace=True)

# Remove duplicates from Rnum column in split_df
unique_rnums = RequisitionSplit_df['Requisition_Number'].drop_duplicates()

# Verify if each Rnum in split_df exists in req_df
def check_rnum_validity(rnum, valid_rnums):
    if rnum not in valid_rnums:
        return 'Invalid'
    return ''

# Get the list of valid Rnums from req_df
valid_rnums = RequisitionHeader_df['Requisition_Number'].tolist()

# Apply the validity check to each unique Rnum in split_df
RequisitionSplit_df['DoesSplitHaveValidHeader'] = RequisitionSplit_df['Requisition_Number'].apply(check_rnum_validity, valid_rnums=valid_rnums)

# Create combined key in split_df
RequisitionSplit_df['CombinedKeyD'] = RequisitionSplit_df['Requisition_Number'].astype(str) + RequisitionSplit_df['Line_Number'].astype(str)

# Create combined key in line_df
RequisitionLine_df['CombinedKeyE'] = RequisitionLine_df['Requisition_Number'].astype(str) + RequisitionLine_df['Line_Number'].astype(str)

# Get the list of unique combined keys from line_df
valid_combined_keys = RequisitionLine_df['CombinedKeyE'].tolist()

# Function to validate combined keys
def check_combined_key_validity(combined_key, valid_keys):
    if combined_key not in valid_keys:
        return 'Invalid'
    return ''

# Apply the validity check to each combined key in split_df
RequisitionSplit_df['DoesSplitHaveValidLine'] = RequisitionSplit_df['CombinedKeyD'].apply(check_combined_key_validity, valid_keys=valid_combined_keys)

# Drop the CombinedKey columns after validation
RequisitionSplit_df = RequisitionSplit_df.drop(columns=['CombinedKeyD'])
RequisitionLine_df = RequisitionLine_df.drop(columns=['CombinedKeyE'])


# Check if cctr exists in the list of uid
def check_cctr_validity(row, valid_uids, valid_combined_keys):
    cctr = row['CostCenter']
    comp = row['CompanyCode']
    stripped_cctr = cctr.lstrip('0')
    combined_key = str(cctr) + comp

    if cctr not in valid_uids:
        return 'Inactive CostCenter'
    elif combined_key not in valid_combined_keys:
        return 'CostCenter not extended'
    elif not stripped_cctr.startswith(comp[:4]):
        return 'Invalid CC Cost Combo'
    return ''


# Get the list of valid uids and combined keys from cost_df
valid_uids = CostCenterExport_df['KOSTL'].tolist()
CostCenterExport_df['CombinedKeyF'] = CostCenterExport_df['KOSTL'] + CostCenterExport_df['BUKRS']
valid_cctrcombined_keys = CostCenterExport_df['CombinedKeyF'].tolist()

# Apply the validity check to each row in split_df
RequisitionSplit_df['IsCostCenterValid'] = RequisitionSplit_df.apply(check_cctr_validity, axis=1, valid_uids=valid_uids, valid_combined_keys=valid_cctrcombined_keys)

# Merge line_df and split_df on Rnum and Lnum to get Acat value in split_df
merged_a_df = pd.merge(RequisitionSplit_df, RequisitionLine_df[['Requisition_Number', 'Line_Number', 'Account_Assignment']], on=['Requisition_Number', 'Line_Number'], how='left')


# Function to validate WBS
def validate_wbs(row, posid_list, pccode_combinations, pos_combinations):
    acat = row['Account_Assignment']
    wbs = row['WBSElement']
    cctr = row['CostCenter']
    cctr_stripped = cctr.lstrip('0')
    comp = row['CompanyCode']

    if acat == 'K':
        if wbs:
            return 'WBS must be blank'
    elif acat in ['P', 'A']:
        if wbs not in posid_list:
            return 'Inactive WBS'
        if (wbs, comp) not in pccode_combinations:
            return 'Invalid WBS-CC combo'
        if (wbs, cctr_stripped) not in pos_combinations:
            return 'Invalid WBS CostCenter combo'
    return ''


# Get the list of valid posid from pos_df
posid_list = WBSElementExport_df['POSID'].tolist()

# Create combinations of pid and cocode from pccode_df
pccode_combinations = list(zip(CompanyCodeWBSComboExport_df['POSID'], CompanyCodeWBSComboExport_df['PBUKR']))

# Strip leading zeros from cocode in pccode_df
WBSElementExport_df['CostCenter'] = WBSElementExport_df['cus_CostCenter'].apply(lambda x: x.lstrip('0'))

# Create combinations of posid and pcctr from pos_df
pos_combinations = list(zip(WBSElementExport_df['POSID'], WBSElementExport_df['CostCenter']))

# Apply the WBS validation function to each row in merged_df
merged_a_df['IsWBSValid'] = merged_a_df.apply(validate_wbs, axis=1, posid_list=posid_list, pccode_combinations=pccode_combinations, pos_combinations=pos_combinations)

# Merge the IsWBSValid column back to the original split_df
RequisitionSplit_df = RequisitionSplit_df.merge(merged_a_df[['Requisition_Number', 'Line_Number', 'NumberInCollection', 'IsWBSValid']], on=['Requisition_Number', 'Line_Number', 'NumberInCollection'], how='left')

# Drop the temp Cost Center column after validation
WBSElementExport_df = WBSElementExport_df.drop(columns=['CostCenter'])

# Create combined keys
RequisitionSplit_df['gccombined_key'] = RequisitionSplit_df['GeneralLedger'].astype(str) + '-' + RequisitionSplit_df['CompanyCode']
GeneralLedgerExport_df['combined_key'] = GeneralLedgerExport_df['SAKNR'].astype(str) + '-' + GeneralLedgerExport_df['BUKRS']

# Initialize the IsGLValid column with default value
RequisitionSplit_df['IsGLValid'] = ''

# Create a set of valid combined keys from GLM_df
valid_gccombined_keys = set(GeneralLedgerExport_df['combined_key'])

# Check if 'gl' exists in 'glid'
RequisitionSplit_df['IsGLValid'] = RequisitionSplit_df.apply(lambda row: 'Inactive' if row['GeneralLedger'] not in GeneralLedgerExport_df['SAKNR'].values else row['IsGLValid'], axis=1)

# Check if combination of 'gl' and 'comp' exists in GLM_df
RequisitionSplit_df['IsGLValid'] = RequisitionSplit_df.apply(
    lambda row: 'Invalid GL-CC combo' if row['IsGLValid'] == '' and row['gccombined_key'] not in valid_gccombined_keys else row['IsGLValid'],
    axis=1
)

# If both checks pass, set IsGLValid to blank
RequisitionSplit_df['IsGLValid'] = RequisitionSplit_df.apply(lambda row: '' if row['IsGLValid'] == '' else row['IsGLValid'], axis=1)

# Drop the temporary combined_key column
RequisitionSplit_df.drop(columns=['gccombined_key'], inplace=True)
GeneralLedgerExport_df.drop(columns=['combined_key'], inplace=True)

# Initialize the IsMGGLValid column with default value
RequisitionSplit_df['IsMGGLValid'] = ''

# Create a dictionary for quick lookup of Mg based on Rnum and Lnum
line_dict = RequisitionLine_df.set_index(['Requisition_Number', 'Line_Number'])['Commodity_Code'].to_dict()

# Check if 'Mg' exists in 'mcode'
RequisitionSplit_df['IsMGGLValid'] = RequisitionSplit_df.apply(lambda row: 'Inactive MG' if line_dict.get((row['Requisition_Number'], row['Line_Number']), '') not in PartitionedCommodityCodeExport_df['UniqueName'].values else row['IsMGGLValid'], axis=1)

# Create combined keys for validation
RequisitionSplit_df['mgglcombined_key'] = RequisitionSplit_df.apply(lambda row: f"{line_dict.get((row['Requisition_Number'], row['Line_Number']), '')}-{row['GeneralLedger']}", axis=1)

# Create a set of valid combined keys from mggl_df
valid_mgglcombined_keys = set(MGGLComboExport_df['UniqueName'])

# Check if combined key exists in mggl_df
RequisitionSplit_df['IsMGGLValid'] = RequisitionSplit_df.apply(
    lambda row: 'Invalid MGGL' if row['IsMGGLValid'] == '' and row['mgglcombined_key'] not in valid_mgglcombined_keys else row['IsMGGLValid'],
    axis=1
)

# If both checks pass, set IsMGGLValid to blank
RequisitionSplit_df['IsMGGLValid'] = RequisitionSplit_df.apply(lambda row: '' if row['IsMGGLValid'] == '' else row['IsMGGLValid'], axis=1)

# Drop the temporary combined_key column
RequisitionSplit_df.drop(columns=['mgglcombined_key'], inplace=True)

# Initialize the IsCEMEValid column with default value in split_df
RequisitionSplit_df['IsCEMEValid'] = ''

# Create a dictionary for quick lookup of Mg based on Rnum and Lnum
line_ceme_dict = RequisitionLine_df.set_index(['Requisition_Number', 'Line_Number'])['Commodity_Code'].to_dict()

# Create combined keys for split_df
RequisitionSplit_df['cemecombined_key'] = RequisitionSplit_df.apply(lambda row: f"{line_ceme_dict.get((row['Requisition_Number'], row['Line_Number']), '')}-{row['GeneralLedger']}-{row['CompanyCode']}", axis=1)

# Create combined keys for ceme_df
CommodityExportMapExport_df['cemecombined_key'] = CommodityExportMapExport_df.apply(lambda row: f"{row['MaterialGroup']}-{row['GeneralLedger']}-{row['CompanyCode.2']}", axis=1)

# Create a set of valid combined keys from ceme_df
valid_cemecombined_keys = set(CommodityExportMapExport_df['cemecombined_key'])

# Check if combined key exists in ceme_df
RequisitionSplit_df['IsCEMEValid'] = RequisitionSplit_df.apply(
    lambda row: 'Invalid CEME' if row['cemecombined_key'] not in valid_cemecombined_keys else row['IsCEMEValid'],
    axis=1
)

# Drop the temporary combined_key column
RequisitionSplit_df.drop(columns=['cemecombined_key'], inplace=True)

# Validate assets - - Start

# Create combined keys
AssetExport_df['ID_CC'] = AssetExport_df['ANLN1'] + '-' + AssetExport_df['BUKRS']
RequisitionSplit_df['AID_CCID'] = RequisitionSplit_df['Asset'] + '-' + RequisitionSplit_df['CompanyCode']

# Convert to sets for faster lookup
aid_set = set(AssetExport_df['ANLN1'])
aid_ccid_set = set(AssetExport_df['ID_CC'])


# Define the validation function
def validate_assets(row):
    id_value = row['Asset']
    id_cc_value = row['AID_CCID']

    if pd.isna(row['Asset']):
        if id_value in aid_set:
            if id_cc_value in aid_ccid_set:
                return ''
            else:
                return 'Asset not extended'
        else:
            return 'Inactive asset'
    else:
        return ''


# Apply the validation function to the DataFrame
RequisitionSplit_df['IsAssetValid'] = RequisitionSplit_df.apply(validate_assets, axis=1)

# Drop the temporary combined_key column
RequisitionSplit_df.drop(columns=['AID_CCID'], inplace=True)
AssetExport_df.drop(columns=['ID_CC'], inplace=True)

# Validate assets - - End

# Validate ReqCC - - Start

# Create combined keys
RequisitionHeader_df['RN_CC'] = RequisitionHeader_df['Requisition_Number'] + '-' + RequisitionHeader_df['CompanyCode']
RequisitionSplit_df['RNID_CCID'] = RequisitionSplit_df['Requisition_Number'] + '-' + RequisitionSplit_df['CompanyCode']

# Convert to sets for faster lookup
rid_ccid_set = set(RequisitionHeader_df['RN_CC'])


# Define the validation function
def validate_rncc(row):
    rid_cc_value = row['RNID_CCID']

    if rid_cc_value in rid_ccid_set:
        return ''
    else:
        return 'CC different from Header'


# Apply the validation function to the DataFrame
RequisitionSplit_df['IsCoCodeValid'] = RequisitionSplit_df.apply(validate_rncc, axis=1)

# Drop the temporary combined_key column
RequisitionSplit_df.drop(columns=['RNID_CCID'], inplace=True)
RequisitionHeader_df.drop(columns=['RN_CC'], inplace=True)

# Validate ReqCC - - End

# Generate the output file
output_file_name = f'RequisitionSplitWithValidations.csv'
output_path = os.path.join(folder_path, output_file_name)

# Save the resulting DataFrame
try:
    RequisitionSplit_df.to_csv(output_path, index=False)
    print(f"'{output_file_name}' generated successfully.")
except Exception as e:
    print(f"Error saving the file: {e}")
    raise

# Generate final files without validation columns

fileA = pd.read_csv(os.path.join(folder_path, 'RequisitionHeaderWithValidations.csv'), dtype=str, low_memory=False, na_filter=False)
fileB = pd.read_csv(os.path.join(folder_path, 'RequisitionLineWithValidations.csv'), dtype=str, low_memory=False, na_filter=False)
fileC = pd.read_csv(os.path.join(folder_path, 'RequisitionSplitWithValidations.csv'), dtype=str, low_memory=False, na_filter=False)

# Function to get columns after the specified validation column
def get_columns_after_validation(df, validation_prefix):
    validation_columns = [col for col in df.columns if col.startswith(validation_prefix)]
    if validation_columns:
        validation_index = df.columns.get_loc(validation_columns[0])
        return df.columns[validation_index + 1:]
    return []


columns_after_validation_A = get_columns_after_validation(fileA, 'Operation')
columns_after_validation_B = get_columns_after_validation(fileB, 'Operation')
columns_after_validation_C = get_columns_after_validation(fileC, 'SubNumber')

filtered_A = fileA[~fileA[columns_after_validation_A].any(axis=1)]
filtered_B = fileB[~fileB[columns_after_validation_B].any(axis=1)]
filtered_C = fileC[~fileC[columns_after_validation_C].any(axis=1)]


ids_A = set(filtered_A['Requisition_Number'])
ids_B = set(filtered_B['Requisition_Number'])
ids_C = set(filtered_C['Requisition_Number'])

valid_ids_A = ids_A.intersection(ids_B).intersection(ids_C)
valid_ids_B = ids_B.intersection(ids_A).intersection(ids_C)
valid_ids_C = ids_C.intersection(ids_A).intersection(ids_B)

final_A = filtered_A[filtered_A['Requisition_Number'].isin(valid_ids_A)]
final_B = filtered_B[filtered_B['Requisition_Number'].isin(valid_ids_B)]
final_C = filtered_C[filtered_C['Requisition_Number'].isin(valid_ids_C)]

final_A = final_A.drop(columns=columns_after_validation_A)
final_B = final_B.drop(columns=columns_after_validation_B)
final_C = final_C.drop(columns=columns_after_validation_C)

# Remove all child lines where parent does not exist--Start
# Create combined keys for RNum+LNum and RNum+PLN
final_B['RNum_LNum'] = final_B['Requisition_Number'] + final_B['Line_Number']
final_B['RNum_PLN'] = final_B['Requisition_Number'] + final_B['ParentLineNumber']

# Store all RNum+LNum combined keys in a list
RNum_LNum_list = final_B['RNum_LNum'].tolist()

# Initialize the Exists column to True
final_B['Exists'] = True

# Check if the combined key of RNum+PLN exists in the list of RNum+LNum values
final_B.loc[final_B['ServiceChild'].str.strip().str.lower() == 'true', 'Exists'] = final_B['RNum_PLN'].apply(lambda x: x in RNum_LNum_list)

# Delete rows where the combined key of RNum+PLN does not exist in the list
final_B_filtered = final_B[final_B['Exists']]

# Drop the helper columns
final_B_filtered = final_B_filtered.drop(columns=['RNum_PLN', 'Exists'])

# Filtered list for Split file
RNum_LNum_filtered_list = final_B_filtered['RNum_LNum'].tolist()

# Combined key for Split file
final_C['RNum_LNum'] = final_C['Requisition_Number'] + final_C['Line_Number']

# Check if the combined key of RNum+LNum exists in the list of RNum+LNum values
final_C['Exists'] = final_C['RNum_LNum'].apply(lambda x: x in RNum_LNum_filtered_list)

# Delete rows where the combined key of RNum+LNum does not exist in the list
final_C_filtered = final_C[final_C['Exists']]

# Drop the helper columns
final_B_filtered = final_B_filtered.drop(columns=['RNum_LNum'])
final_C_filtered = final_C_filtered.drop(columns=['RNum_LNum', 'Exists'])

# Filtered list for Header file
RNum_filtered_list = final_C_filtered['Requisition_Number'].tolist()

# Check if Header RNum exists in final RNum list
final_A['Exists'] = final_A['Requisition_Number'].apply(lambda x: x in RNum_filtered_list)

# Delete rows where RNum does not exist
final_A_filtered = final_A[final_A['Exists']]

# Drop the helper columns
final_A_filtered = final_A_filtered.drop(columns=['Exists'])


# Remove all child lines where parent does not exist--End


try:
    final_A_filtered.to_csv(os.path.join(folder_path, 'Header.csv'), index=False)
    final_B_filtered.to_csv(os.path.join(folder_path, 'Line.csv'), index=False)
    final_C_filtered.to_csv(os.path.join(folder_path, 'Split.csv'), index=False)
except Exception as e:
    print(f"Error saving files: {e}")
    raise

# Add UTF-8 as first row -- Start
file_name_h = 'Header.csv'
file_path_h = os.path.join(folder_path, file_name_h)

# Open the file in write mode and write "UTF-8" as the first row
with open(file_path_h, 'w', encoding='utf-8') as f:
    f.write('UTF-8\n')

# Append the DataFrame to the file without writing the header again
final_A_filtered.to_csv(file_path_h, mode='a', index=False)

file_name_l = 'Line.csv'
file_path_l = os.path.join(folder_path, file_name_l)

# Open the file in write mode and write "UTF-8" as the first row
with open(file_path_l, 'w', encoding='utf-8') as f:
    f.write('UTF-8\n')

# Append the DataFrame to the file without writing the header again
final_B_filtered.to_csv(file_path_l, mode='a', index=False)

file_name_s = 'Split.csv'
file_path_s = os.path.join(folder_path, file_name_s)

# Open the file in write mode and write "UTF-8" as the first row
with open(file_path_s, 'w', encoding='utf-8') as f:
    f.write('UTF-8\n')

# Append the DataFrame to the file without writing the header again
final_C_filtered.to_csv(file_path_s, mode='a', index=False)

# Add UTF-8 as first row -- End

print("'Final output files generated successfully.'")
