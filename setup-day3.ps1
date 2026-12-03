$utf8NoBom = New-Object System.Text.UTF8Encoding $false
$root = (Get-Location).Path

function Save-File($relPath, $content) {
    $full = Join-Path $root $relPath
    $dir = Split-Path $full -Parent
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($full, $content.TrimStart("`r","`n"), $utf8NoBom)
}

function Save-Object($api, $label, $plural, $nameLabel, $fmt, $motif) {
    Save-File "force-app/main/default/objects/$api/$api.object-meta.xml" @"
<?xml version="1.0" encoding="UTF-8"?>
<CustomObject xmlns="http://soap.sforce.com/2006/04/metadata">
    <deploymentStatus>Deployed</deploymentStatus>
    <enableActivities>true</enableActivities>
    <enableReports>true</enableReports>
    <enableSearch>true</enableSearch>
    <label>$label</label>
    <nameField>
        <displayFormat>$fmt</displayFormat>
        <label>$nameLabel</label>
        <type>AutoNumber</type>
    </nameField>
    <pluralLabel>$plural</pluralLabel>
    <sharingModel>ReadWrite</sharingModel>
</CustomObject>
"@
    Save-File "force-app/main/default/tabs/$api.tab-meta.xml" @"
<?xml version="1.0" encoding="UTF-8"?>
<CustomTab xmlns="http://soap.sforce.com/2006/04/metadata">
    <customObject>true</customObject>
    <motif>$motif</motif>
</CustomTab>
"@
}

function Save-Field($obj, $api, $xmlBody) {
    Save-File "force-app/main/default/objects/$obj/fields/$api.field-meta.xml" @"
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$api</fullName>
$xmlBody
</CustomField>
"@
}

function Picklist-Xml($label, $values) {
    $vXml = ($values | ForEach-Object { "            <value><fullName>$_</fullName><default>false</default><label>$_</label></value>" }) -join "`n"
    return @"
    <label>$label</label>
    <required>false</required>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <sorted>false</sorted>
$vXml
        </valueSetDefinition>
    </valueSet>
"@
}

# 1. Three Custom Objects + Tabs
Save-Object "Warranty__c" "Warranty" "Warranties" "Warranty Number" "WAR-{0000}" "Custom67: Gears"
Save-Object "Loyalty_Member__c" "Loyalty Member" "Loyalty Members" "Loyalty ID" "LOY-{0000}" "Custom11: Star"
Save-Object "Shipment__c" "Shipment" "Shipments" "Shipment Number" "SHP-{0000}" "Custom15: People"

# 2. Warranty__c Fields (7) + Validation Rule (1)
Save-Field "Warranty__c" "Customer__c" "    <deleteConstraint>SetNull</deleteConstraint>`n    <label>Customer</label>`n    <referenceTo>Contact</referenceTo>`n    <relationshipLabel>Warranties</relationshipLabel>`n    <relationshipName>Warranties</relationshipName>`n    <required>false</required>`n    <type>Lookup</type>"
Save-Field "Warranty__c" "Customer_Email__c" "    <label>Customer Email</label>`n    <required>false</required>`n    <type>Email</type>"
Save-Field "Warranty__c" "Order_Number__c" "    <label>Order Number</label>`n    <length>50</length>`n    <required>false</required>`n    <type>Text</type>"
Save-Field "Warranty__c" "Product_Name__c" "    <label>Product Name</label>`n    <length>100</length>`n    <required>false</required>`n    <type>Text</type>"
Save-Field "Warranty__c" "Start_Date__c" "    <label>Start Date</label>`n    <required>false</required>`n    <type>Date</type>"
Save-Field "Warranty__c" "End_Date__c" "    <label>End Date</label>`n    <required>false</required>`n    <type>Date</type>"
Save-Field "Warranty__c" "Status__c" (Picklist-Xml "Status" @("Active","Expiring Soon","Expired","Claimed"))

Save-File "force-app/main/default/objects/Warranty__c/validationRules/End_Date_After_Start_Date.validationRule-meta.xml" @'
<?xml version="1.0" encoding="UTF-8"?>
<ValidationRule xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>End_Date_After_Start_Date</fullName>
    <active>true</active>
    <errorConditionFormula>End_Date__c &lt; Start_Date__c</errorConditionFormula>
    <errorDisplayField>End_Date__c</errorDisplayField>
    <errorMessage>Warranty End Date must be after Start Date.</errorMessage>
</ValidationRule>
'@

# 3. Loyalty_Member__c Fields (6)
Save-Field "Loyalty_Member__c" "Customer__c" "    <deleteConstraint>SetNull</deleteConstraint>`n    <label>Customer</label>`n    <referenceTo>Contact</referenceTo>`n    <relationshipLabel>Loyalty Members</relationshipLabel>`n    <relationshipName>Loyalty_Members</relationshipName>`n    <required>false</required>`n    <type>Lookup</type>"
Save-Field "Loyalty_Member__c" "Email__c" "    <label>Email</label>`n    <required>false</required>`n    <type>Email</type>"
Save-Field "Loyalty_Member__c" "Phone__c" "    <label>Phone</label>`n    <required>false</required>`n    <type>Phone</type>"
Save-Field "Loyalty_Member__c" "Tier__c" (Picklist-Xml "Tier" @("Bronze","Silver","Gold","Platinum"))
Save-Field "Loyalty_Member__c" "Points_Balance__c" "    <label>Points Balance</label>`n    <precision>18</precision>`n    <required>false</required>`n    <scale>0</scale>`n    <type>Number</type>"
Save-Field "Loyalty_Member__c" "Lifetime_Spend__c" "    <label>Lifetime Spend</label>`n    <precision>18</precision>`n    <required>false</required>`n    <scale>2</scale>`n    <type>Currency</type>"

# 4. Shipment__c Fields (6)
Save-Field "Shipment__c" "Customer__c" "    <deleteConstraint>SetNull</deleteConstraint>`n    <label>Customer</label>`n    <referenceTo>Contact</referenceTo>`n    <relationshipLabel>Shipments</relationshipLabel>`n    <relationshipName>Shipments</relationshipName>`n    <required>false</required>`n    <type>Lookup</type>"
Save-Field "Shipment__c" "Order_Number__c" "    <label>Order Number</label>`n    <length>50</length>`n    <required>false</required>`n    <type>Text</type>"
Save-Field "Shipment__c" "Customer_Email__c" "    <label>Customer Email</label>`n    <required>false</required>`n    <type>Email</type>"
Save-Field "Shipment__c" "Carrier__c" (Picklist-Xml "Carrier" @("BlueDart","Delhivery","DTDC","FedEx"))
Save-Field "Shipment__c" "Status__c" (Picklist-Xml "Status" @("Processing","In Transit","Out for Delivery","Delivered","Delayed"))
Save-Field "Shipment__c" "Estimated_Delivery_Date__c" "    <label>Estimated Delivery Date</label>`n    <required>false</required>`n    <type>Date</type>"

# 5. Permission Set: NovaHome Agent Access (Least Privilege: Read/Create/Edit, NO Delete)
$allFields = @(
    "Warranty__c.Customer__c","Warranty__c.Customer_Email__c","Warranty__c.Order_Number__c",
    "Warranty__c.Product_Name__c","Warranty__c.Start_Date__c","Warranty__c.End_Date__c","Warranty__c.Status__c",
    "Loyalty_Member__c.Customer__c","Loyalty_Member__c.Email__c","Loyalty_Member__c.Phone__c",
    "Loyalty_Member__c.Tier__c","Loyalty_Member__c.Points_Balance__c","Loyalty_Member__c.Lifetime_Spend__c",
    "Shipment__c.Customer__c","Shipment__c.Order_Number__c","Shipment__c.Customer_Email__c",
    "Shipment__c.Carrier__c","Shipment__c.Status__c","Shipment__c.Estimated_Delivery_Date__c"
)
$fpXml = ($allFields | ForEach-Object {
@"
    <fieldPermissions>
        <editable>true</editable>
        <field>$_</field>
        <readable>true</readable>
    </fieldPermissions>
"@
}) -join "`n"

Save-File "force-app/main/default/permissionsets/NovaHome_Agent_Access.permissionset-meta.xml" @"
<?xml version="1.0" encoding="UTF-8"?>
<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">
    <description>Least-privilege access for NovaHome Agentforce agents (no delete access).</description>
$fpXml
    <hasActivationRequired>false</hasActivationRequired>
    <label>NovaHome Agent Access</label>
    <objectPermissions>
        <allowCreate>false</allowCreate>
        <allowDelete>false</allowDelete>
        <allowEdit>false</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Contact</object>
        <viewAllRecords>false</viewAllRecords>
    </objectPermissions>
    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>false</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Loyalty_Member__c</object>
        <viewAllRecords>false</viewAllRecords>
    </objectPermissions>
    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>false</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Shipment__c</object>
        <viewAllRecords>false</viewAllRecords>
    </objectPermissions>
    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>false</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Warranty__c</object>
        <viewAllRecords>false</viewAllRecords>
    </objectPermissions>
    <tabSettings>
        <tab>Loyalty_Member__c</tab>
        <visibility>Visible</visibility>
    </tabSettings>
    <tabSettings>
        <tab>Shipment__c</tab>
        <visibility>Visible</visibility>
    </tabSettings>
    <tabSettings>
        <tab>Warranty__c</tab>
        <visibility>Visible</visibility>
    </tabSettings>
</PermissionSet>
"@

# 6. Sample Data Files (50 Records: 10 Contacts + 15 Warranties + 10 Loyalty + 15 Shipments)
Save-File "data/novahome-plan.json" @'
[
  { "sobject": "Contact", "saveRefs": true, "resolveRefs": false, "files": ["Contact.json"] },
  { "sobject": "Warranty__c", "saveRefs": false, "resolveRefs": true, "files": ["Warranty__c.json"] },
  { "sobject": "Loyalty_Member__c", "saveRefs": false, "resolveRefs": true, "files": ["Loyalty_Member__c.json"] },
  { "sobject": "Shipment__c", "saveRefs": false, "resolveRefs": true, "files": ["Shipment__c.json"] }
]
'@

Save-File "data/Contact.json" @'
{
  "records": [
    { "attributes": { "type": "Contact", "referenceId": "ContactRef1" }, "FirstName": "Priya", "LastName": "Sharma", "Email": "priya.sharma@novahome-demo.com", "Phone": "+91-9810011001" },
    { "attributes": { "type": "Contact", "referenceId": "ContactRef2" }, "FirstName": "Rahul", "LastName": "Verma", "Email": "rahul.verma@novahome-demo.com", "Phone": "+91-9810011002" },
    { "attributes": { "type": "Contact", "referenceId": "ContactRef3" }, "FirstName": "Ananya", "LastName": "Iyer", "Email": "ananya.iyer@novahome-demo.com", "Phone": "+91-9810011003" },
    { "attributes": { "type": "Contact", "referenceId": "ContactRef4" }, "FirstName": "Vikram", "LastName": "Nair", "Email": "vikram.nair@novahome-demo.com", "Phone": "+91-9810011004" },
    { "attributes": { "type": "Contact", "referenceId": "ContactRef5" }, "FirstName": "Neha", "LastName": "Kapoor", "Email": "neha.kapoor@novahome-demo.com", "Phone": "+91-9810011005" },
    { "attributes": { "type": "Contact", "referenceId": "ContactRef6" }, "FirstName": "Arjun", "LastName": "Mehta", "Email": "arjun.mehta@novahome-demo.com", "Phone": "+91-9810011006" },
    { "attributes": { "type": "Contact", "referenceId": "ContactRef7" }, "FirstName": "Kavita", "LastName": "Reddy", "Email": "kavita.reddy@novahome-demo.com", "Phone": "+91-9810011007" },
    { "attributes": { "type": "Contact", "referenceId": "ContactRef8" }, "FirstName": "Rohan", "LastName": "Kulkarni", "Email": "rohan.kulkarni@novahome-demo.com", "Phone": "+91-9810011008" },
    { "attributes": { "type": "Contact", "referenceId": "ContactRef9" }, "FirstName": "Meera", "LastName": "Joshi", "Email": "meera.joshi@novahome-demo.com", "Phone": "+91-9810011009" },
    { "attributes": { "type": "Contact", "referenceId": "ContactRef10" }, "FirstName": "Siddharth", "LastName": "Rao", "Email": "siddharth.rao@novahome-demo.com", "Phone": "+91-9810011010" }
  ]
}
'@

Save-File "data/Warranty__c.json" @'
{
  "records": [
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef1" }, "Customer__c": "@ContactRef1", "Customer_Email__c": "priya.sharma@novahome-demo.com", "Order_Number__c": "NH-1001", "Product_Name__c": "NovaCool Split AC 1.5T", "Start_Date__c": "2025-01-15", "End_Date__c": "2027-01-15", "Status__c": "Expiring Soon" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef2" }, "Customer__c": "@ContactRef2", "Customer_Email__c": "rahul.verma@novahome-demo.com", "Order_Number__c": "NH-1002", "Product_Name__c": "NovaFrost Double Door Fridge", "Start_Date__c": "2025-06-10", "End_Date__c": "2027-06-10", "Status__c": "Active" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef3" }, "Customer__c": "@ContactRef3", "Customer_Email__c": "ananya.iyer@novahome-demo.com", "Order_Number__c": "NH-1003", "Product_Name__c": "NovaWash Front Load 7kg", "Start_Date__c": "2024-12-20", "End_Date__c": "2026-12-20", "Status__c": "Expiring Soon" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef4" }, "Customer__c": "@ContactRef4", "Customer_Email__c": "vikram.nair@novahome-demo.com", "Order_Number__c": "NH-1004", "Product_Name__c": "NovaHeat Convection Microwave", "Start_Date__c": "2024-03-01", "End_Date__c": "2026-03-01", "Status__c": "Expired" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef5" }, "Customer__c": "@ContactRef5", "Customer_Email__c": "neha.kapoor@novahome-demo.com", "Order_Number__c": "NH-1005", "Product_Name__c": "NovaPure RO Water Purifier", "Start_Date__c": "2025-09-05", "End_Date__c": "2027-09-05", "Status__c": "Active" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef6" }, "Customer__c": "@ContactRef6", "Customer_Email__c": "arjun.mehta@novahome-demo.com", "Order_Number__c": "NH-1006", "Product_Name__c": "NovaCool Window AC 1.5T", "Start_Date__c": "2025-01-25", "End_Date__c": "2027-01-25", "Status__c": "Expiring Soon" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef7" }, "Customer__c": "@ContactRef7", "Customer_Email__c": "kavita.reddy@novahome-demo.com", "Order_Number__c": "NH-1007", "Product_Name__c": "NovaAir HEPA Purifier", "Start_Date__c": "2025-04-12", "End_Date__c": "2027-04-12", "Status__c": "Claimed" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef8" }, "Customer__c": "@ContactRef8", "Customer_Email__c": "rohan.kulkarni@novahome-demo.com", "Order_Number__c": "NH-1008", "Product_Name__c": "NovaFrost Side-by-Side Fridge", "Start_Date__c": "2026-02-18", "End_Date__c": "2028-02-18", "Status__c": "Active" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef9" }, "Customer__c": "@ContactRef9", "Customer_Email__c": "meera.joshi@novahome-demo.com", "Order_Number__c": "NH-1009", "Product_Name__c": "NovaWash Top Load 8kg", "Start_Date__c": "2024-05-10", "End_Date__c": "2026-05-10", "Status__c": "Expired" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef10" }, "Customer__c": "@ContactRef10", "Customer_Email__c": "siddharth.rao@novahome-demo.com", "Order_Number__c": "NH-1010", "Product_Name__c": "NovaDish Smart Dishwasher", "Start_Date__c": "2025-11-01", "End_Date__c": "2027-11-01", "Status__c": "Active" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef11" }, "Customer__c": "@ContactRef1", "Customer_Email__c": "priya.sharma@novahome-demo.com", "Order_Number__c": "NH-1011", "Product_Name__c": "NovaAir Smart Purifier Pro", "Start_Date__c": "2026-01-10", "End_Date__c": "2028-01-10", "Status__c": "Active" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef12" }, "Customer__c": "@ContactRef2", "Customer_Email__c": "rahul.verma@novahome-demo.com", "Order_Number__c": "NH-1012", "Product_Name__c": "NovaHeat Induction Cooktop", "Start_Date__c": "2025-01-05", "End_Date__c": "2027-01-05", "Status__c": "Expiring Soon" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef13" }, "Customer__c": "@ContactRef3", "Customer_Email__c": "ananya.iyer@novahome-demo.com", "Order_Number__c": "NH-1013", "Product_Name__c": "NovaPure UV Water Purifier", "Start_Date__c": "2025-08-14", "End_Date__c": "2027-08-14", "Status__c": "Claimed" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef14" }, "Customer__c": "@ContactRef4", "Customer_Email__c": "vikram.nair@novahome-demo.com", "Order_Number__c": "NH-1014", "Product_Name__c": "NovaCool Inverter AC 2T", "Start_Date__c": "2026-05-20", "End_Date__c": "2028-05-20", "Status__c": "Active" },
    { "attributes": { "type": "Warranty__c", "referenceId": "WarRef15" }, "Customer__c": "@ContactRef5", "Customer_Email__c": "neha.kapoor@novahome-demo.com", "Order_Number__c": "NH-1015", "Product_Name__c": "NovaFrost Mini Bar Fridge", "Start_Date__c": "2024-12-28", "End_Date__c": "2026-12-28", "Status__c": "Expiring Soon" }
  ]
}
'@

Save-File "data/Loyalty_Member__c.json" @'
{
  "records": [
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef1" }, "Customer__c": "@ContactRef1", "Email__c": "priya.sharma@novahome-demo.com", "Phone__c": "+91-9810011001", "Tier__c": "Platinum", "Points_Balance__c": 12500, "Lifetime_Spend__c": 185000.00 },
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef2" }, "Customer__c": "@ContactRef2", "Email__c": "rahul.verma@novahome-demo.com", "Phone__c": "+91-9810011002", "Tier__c": "Gold", "Points_Balance__c": 7800, "Lifetime_Spend__c": 112000.00 },
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef3" }, "Customer__c": "@ContactRef3", "Email__c": "ananya.iyer@novahome-demo.com", "Phone__c": "+91-9810011003", "Tier__c": "Platinum", "Points_Balance__c": 15200, "Lifetime_Spend__c": 210000.00 },
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef4" }, "Customer__c": "@ContactRef4", "Email__c": "vikram.nair@novahome-demo.com", "Phone__c": "+91-9810011004", "Tier__c": "Silver", "Points_Balance__c": 3200, "Lifetime_Spend__c": 48000.00 },
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef5" }, "Customer__c": "@ContactRef5", "Email__c": "neha.kapoor@novahome-demo.com", "Phone__c": "+91-9810011005", "Tier__c": "Gold", "Points_Balance__c": 8900, "Lifetime_Spend__c": 129500.00 },
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef6" }, "Customer__c": "@ContactRef6", "Email__c": "arjun.mehta@novahome-demo.com", "Phone__c": "+91-9810011006", "Tier__c": "Bronze", "Points_Balance__c": 1100, "Lifetime_Spend__c": 22000.00 },
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef7" }, "Customer__c": "@ContactRef7", "Email__c": "kavita.reddy@novahome-demo.com", "Phone__c": "+91-9810011007", "Tier__c": "Gold", "Points_Balance__c": 6400, "Lifetime_Spend__c": 96000.00 },
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef8" }, "Customer__c": "@ContactRef8", "Email__c": "rohan.kulkarni@novahome-demo.com", "Phone__c": "+91-9810011008", "Tier__c": "Platinum", "Points_Balance__c": 14100, "Lifetime_Spend__c": 198000.00 },
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef9" }, "Customer__c": "@ContactRef9", "Email__c": "meera.joshi@novahome-demo.com", "Phone__c": "+91-9810011009", "Tier__c": "Silver", "Points_Balance__c": 2700, "Lifetime_Spend__c": 41500.00 },
    { "attributes": { "type": "Loyalty_Member__c", "referenceId": "LoyRef10" }, "Customer__c": "@ContactRef10", "Email__c": "siddharth.rao@novahome-demo.com", "Phone__c": "+91-9810011010", "Tier__c": "Bronze", "Points_Balance__c": 950, "Lifetime_Spend__c": 18500.00 }
  ]
}
'@

Save-File "data/Shipment__c.json" @'
{
  "records": [
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef1" }, "Customer__c": "@ContactRef1", "Order_Number__c": "NH-1001", "Customer_Email__c": "priya.sharma@novahome-demo.com", "Carrier__c": "BlueDart", "Status__c": "Delivered", "Estimated_Delivery_Date__c": "2025-01-14" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef2" }, "Customer__c": "@ContactRef2", "Order_Number__c": "NH-1002", "Customer_Email__c": "rahul.verma@novahome-demo.com", "Carrier__c": "Delhivery", "Status__c": "Delivered", "Estimated_Delivery_Date__c": "2025-06-09" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef3" }, "Customer__c": "@ContactRef3", "Order_Number__c": "NH-1003", "Customer_Email__c": "ananya.iyer@novahome-demo.com", "Carrier__c": "DTDC", "Status__c": "Delivered", "Estimated_Delivery_Date__c": "2024-12-19" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef4" }, "Customer__c": "@ContactRef4", "Order_Number__c": "NH-1004", "Customer_Email__c": "vikram.nair@novahome-demo.com", "Carrier__c": "FedEx", "Status__c": "Delivered", "Estimated_Delivery_Date__c": "2024-02-28" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef5" }, "Customer__c": "@ContactRef5", "Order_Number__c": "NH-1005", "Customer_Email__c": "neha.kapoor@novahome-demo.com", "Carrier__c": "BlueDart", "Status__c": "Delivered", "Estimated_Delivery_Date__c": "2025-09-04" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef6" }, "Customer__c": "@ContactRef6", "Order_Number__c": "NH-1006", "Customer_Email__c": "arjun.mehta@novahome-demo.com", "Carrier__c": "Delhivery", "Status__c": "In Transit", "Estimated_Delivery_Date__c": "2026-12-08" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef7" }, "Customer__c": "@ContactRef7", "Customer_Email__c": "kavita.reddy@novahome-demo.com", "Order_Number__c": "NH-1007", "Carrier__c": "FedEx", "Status__c": "Out for Delivery", "Estimated_Delivery_Date__c": "2026-12-05" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef8" }, "Customer__c": "@ContactRef8", "Customer_Email__c": "rohan.kulkarni@novahome-demo.com", "Order_Number__c": "NH-1008", "Carrier__c": "BlueDart", "Status__c": "Delivered", "Estimated_Delivery_Date__c": "2026-02-17" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef9" }, "Customer__c": "@ContactRef9", "Customer_Email__c": "meera.joshi@novahome-demo.com", "Order_Number__c": "NH-1009", "Carrier__c": "DTDC", "Status__c": "Delayed", "Estimated_Delivery_Date__c": "2026-12-10" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef10" }, "Customer__c": "@ContactRef10", "Customer_Email__c": "siddharth.rao@novahome-demo.com", "Order_Number__c": "NH-1010", "Carrier__c": "Delhivery", "Status__c": "Processing", "Estimated_Delivery_Date__c": "2026-12-12" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef11" }, "Customer__c": "@ContactRef1", "Customer_Email__c": "priya.sharma@novahome-demo.com", "Order_Number__c": "NH-1011", "Carrier__c": "FedEx", "Status__c": "In Transit", "Estimated_Delivery_Date__c": "2026-12-07" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef12" }, "Customer__c": "@ContactRef2", "Customer_Email__c": "rahul.verma@novahome-demo.com", "Order_Number__c": "NH-1012", "Carrier__c": "BlueDart", "Status__c": "Out for Delivery", "Estimated_Delivery_Date__c": "2026-12-05" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef13" }, "Customer__c": "@ContactRef3", "Customer_Email__c": "ananya.iyer@novahome-demo.com", "Order_Number__c": "NH-1013", "Carrier__c": "DTDC", "Status__c": "Delayed", "Estimated_Delivery_Date__c": "2026-12-09" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef14" }, "Customer__c": "@ContactRef4", "Customer_Email__c": "vikram.nair@novahome-demo.com", "Order_Number__c": "NH-1014", "Carrier__c": "Delhivery", "Status__c": "Processing", "Estimated_Delivery_Date__c": "2026-12-11" },
    { "attributes": { "type": "Shipment__c", "referenceId": "ShpRef15" }, "Customer__c": "@ContactRef5", "Customer_Email__c": "neha.kapoor@novahome-demo.com", "Order_Number__c": "NH-1015", "Carrier__c": "BlueDart", "Status__c": "Delivered", "Estimated_Delivery_Date__c": "2024-12-27" }
  ]
}
'@

New-Item -ItemType Directory -Path (Join-Path $root "docs/day-03") -Force | Out-Null
Write-Host "ALL DAY 3 METADATA & 50-RECORD DATA FILES CREATED SUCCESSFULLY!" -ForegroundColor Green