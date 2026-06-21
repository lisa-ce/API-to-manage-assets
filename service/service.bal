import ballerina/http;
import ballerina/io;

enum AssetStatus {
    ACTIVE,
    UNDER_REPAIR,
    DISPOSED
}

enum WorkOrdersStatus{
    CLOSED,
    OPENED
}
type ComponentsPayload record {|
    string assetTag;
    string[] components;
|};

type BadRequestMsg record{|
    *http:BadRequest;
    ErrorDetails body;
|};

type schedulePayload record {|
    string[] dates;
|};

type SchedulesPayload record {|
    string[] dates;
|};

 // Request payload for work order updates
type WorkOrderUpdate record {|
    WorkOrdersStatus action;   // OPENED or CLOSED
    AssetStatus? newStatus;    
|};

type ErrorDetails record {
    string message;
    string details;
};

// A response message
type AssetTagNotFound record {|
    *http:NotFound;
    ErrorDetails body;
|};
type FacultyPayload record {|
    string faculty;
|};

// this record is a copy of assets but for when some fields have not been completed when updating, since when updating someone can update one field only, or may update 2 or 3, we dont want to ask the user to resubmit all the fields for just minor updates

// string? name; --> field must be present, can be null
// string name?; --> field is optional, can be absent from json
type PartialAsset record {|
    readonly string assetTag;
    string name?;
    string faculty?;
    string department?;
    string dateAcquired?;
    AssetStatus currentStatus?;
    string[] components?;
    string[] maintenanceSchedules?;
    WorkOrdersStatus[] workOrders?;
    string[] tasks?;
|};

type Asset record {|
    readonly string assetTag;
    string name;
    string faculty;
    string department;
    string dateAcquired;
    AssetStatus currentStatus;
    string[] components;
    string[] maintenanceSchedules;
    WorkOrdersStatus[] workOrders;
    string[] tasks;
|};

isolated table<Asset> key(assetTag) assets = table [
    {
        assetTag: "NUST-ENG-001",
        name: "CNC Milling Machine",
        faculty: "Engineering",
        department: "Mechanical Engineering",
        dateAcquired: "2020-02-15",
        currentStatus: ACTIVE,
        components: ["Spindle", "Coolant System", "Control Panel"],
        maintenanceSchedules: ["2023-12-01", "2024-06-01"],
        workOrders: [CLOSED],
        tasks: ["Alignment Check", "Software Update"]
    },
    {
        assetTag: "NUST-ENG-002",
        name: "Hydraulic Test Rig",
        faculty: "Engineering",
        department: "Civil Engineering",
        dateAcquired: "2019-08-21",
        currentStatus: UNDER_REPAIR,
        components: ["Pressure Pump", "Hydraulic Lines", "Sensors"],
        maintenanceSchedules: ["2023-11-10"],
        workOrders: [OPENED],
        tasks: ["Leak Repair", "Sensor Calibration"]
    },
    {
        assetTag: "NUST-ICT-001",
        name: "High-Performance Server",
        faculty: "Computing and Informatics",
        department: "Computer Science",
        dateAcquired: "2021-04-10",
        currentStatus: ACTIVE,
        components: ["Xeon Processor", "SSD Array", "Redundant PSU"],
        maintenanceSchedules: ["2023-09-30", "2024-03-30"],
        workOrders: [],
        tasks: ["Patch Updates", "Disk Health Check"]
    },
    {
        assetTag: "NUST-ICT-002",
        name: "Networking Lab Switches",
        faculty: "Computing and Informatics",
        department: "Networking",
        dateAcquired: "2022-06-12",
        currentStatus: ACTIVE,
        components: ["Cisco Switch", "Patch Panels", "UPS"],
        maintenanceSchedules: ["2023-12-20"],
        workOrders: [OPENED],
        tasks: ["Firmware Upgrade"]
    },
    {
        assetTag: "NUST-SCI-001",
        name: "Research Microscope",
        faculty: "Health and Applied Sciences",
        department: "Biology",
        dateAcquired: "2018-03-18",
        currentStatus: ACTIVE,
        components: ["Lens Kit", "Digital Camera", "Stage"],
        maintenanceSchedules: ["2023-10-15"],
        workOrders: [CLOSED],
        tasks: ["Lens Cleaning"]
    },
    {
        assetTag: "NUST-SCI-002",
        name: "Spectrophotometer",
        faculty: "Health and Applied Sciences",
        department: "Chemistry",
        dateAcquired: "2017-05-05",
        currentStatus: DISPOSED,
        components: ["Light Source", "Detector", "Sample Holder"],
        maintenanceSchedules: [],
        workOrders: [CLOSED],
        tasks: ["Decommission"]
    },
    {
        assetTag: "NUST-BUS-001",
        name: "Multimedia Projector",
        faculty: "Management Sciences",
        department: "Business Administration",
        dateAcquired: "2020-09-01",
        currentStatus: ACTIVE,
        components: ["Lamp", "HDMI Port", "Cooling Fan"],
        maintenanceSchedules: ["2023-11-01"],
        workOrders: [],
        tasks: ["Lamp Replacement"]
    },
    {
        assetTag: "NUST-BUS-002",
        name: "Conference Audio System",
        faculty: "Management Sciences",
        department: "Marketing",
        dateAcquired: "2019-11-25",
        currentStatus: UNDER_REPAIR,
        components: ["Mixer", "Microphones", "Speakers"],
        maintenanceSchedules: ["2023-12-12"],
        workOrders: [OPENED],
        tasks: ["Microphone Check", "Speaker Replacement"]
    },
    {
        assetTag: "NUST-LIB-001",
        name: "RFID Book Scanner",
        faculty: "Library Services",
        department: "Main Library",
        dateAcquired: "2021-01-11",
        currentStatus: ACTIVE,
        components: ["RFID Reader", "Antenna", "Control Software"],
        maintenanceSchedules: ["2023-09-10", "2024-01-10"],
        workOrders: [],
        tasks: ["Software Patch"]
    },
    {
        assetTag: "NUST-LIB-002",
        name: "Automated Book Return System",
        faculty: "Library Services",
        department: "Main Library",
        dateAcquired: "2019-07-23",
        currentStatus: ACTIVE,
        components: ["Conveyor Belt", "Barcode Scanner", "Sorter"],
        maintenanceSchedules: ["2023-10-20"],
        workOrders: [CLOSED],
        tasks: ["Roller Lubrication"]
    }
];

# A service representing a network-accessible API
# bound to port `9090`.
service / on new http:Listener(9090) {
    isolated resource function post assets(@http:Payload Asset asset) returns Asset{
        lock {
            assets.add(asset.clone());
        }
        return asset;
    }

    // update only the changed fields, not all of them. Hence have to check which one(s) was updated, by checking
    // if submitted json has that key or not
    isolated resource function patch assets(@http:Payload PartialAsset incomingAsset ) returns string | error{
        Asset existingAsset;
        lock {
            existingAsset = assets.clone().get(incomingAsset.assetTag);
        }

        if  (incomingAsset.hasKey("name") ){
            existingAsset.name = <string> incomingAsset.name;
        }
        if  (incomingAsset.hasKey("faculty") ){
            existingAsset.faculty = <string> incomingAsset.faculty;
        }
        if  (incomingAsset.hasKey("department") ){
            existingAsset.department = <string> incomingAsset.department;
        }
        if  (incomingAsset.hasKey("dateAcquired") ){
            existingAsset.dateAcquired = <string> incomingAsset.dateAcquired;
        }
        if  (incomingAsset.hasKey("components") ){
            existingAsset.components = <string[]> incomingAsset.components;
        }
        if  (incomingAsset.hasKey("maintenanceSchedules") ){
            existingAsset.maintenanceSchedules = <string[]> incomingAsset.maintenanceSchedules;
        }
        if  (incomingAsset.hasKey("tasks") ){
            existingAsset.tasks = <string[]> incomingAsset.tasks;
        }
        if  (incomingAsset.hasKey("workOrders") ){
            existingAsset.workOrders = <WorkOrdersStatus[]> incomingAsset.workOrders;
        }
        if  (incomingAsset.hasKey("currentStatus")){
            existingAsset.currentStatus = <AssetStatus> incomingAsset.currentStatus;
        }

        // first remove the old row, and then insert the new one to effectively update the entry
        lock {
            _ = assets.remove(existingAsset.assetTag);
            assets.add(existingAsset.clone());
        }

        return "Asset updated succesfully";
    }

    // ADD COMPONENT
    isolated resource function post assets/components(@http:Payload ComponentsPayload componentsPayload) returns http:Created | error{
        boolean found = false;

        // traversing the table to find a match of access tag (key)
        lock {
            foreach Asset asset in assets {
                // io:println(asset.assetTag);
                if(componentsPayload.assetTag == asset.assetTag){
                    // inserting payload into the assets component list
                    foreach string item in componentsPayload.clone().components {
                        asset.components.push(item);  
                    }
                    found = true;
                }
            }
        }

        if (!found){
            return error("Asset could not be found");
        }

        return http:CREATED;
    }
    
    //View all assets
    isolated resource function get assets() returns Asset[] {
        lock {
            return assets.clone().toArray();
        }
    }

    // DELETE an asset by assetTag
    isolated resource function delete assets/[string assetTag]() returns string | error {
        lock {
            if assets.hasKey(assetTag) {
                _ = assets.remove(assetTag);
                return string `Asset ${assetTag} removed successfully.`;
            } else {
                return error(string `Asset ${assetTag} not found.`);
            }
        }
    }

   // Look up asset by exact assetTag
    isolated resource function get assets/[string assetTag]() returns Asset|http:NotFound {
        lock {
            if assets.hasKey(assetTag) {
                return assets.clone().get(assetTag);
            } else {
                return http:NOT_FOUND;
            }
        }
    }
        
    // Open or close a work order for an asset
    isolated resource function post assets/[string assetTag]/workorder(@http:Payload WorkOrderUpdate update) returns string|error {
        Asset asset;
        
        lock {
            if !assets.hasKey(assetTag) {
                return error(string `Asset ${assetTag} not found.`);
            }

            asset = assets.clone().get(assetTag);
        }

        // Apply the requested work order action
        asset.workOrders.push(update.action);

        // If the payload contains a new asset status, update it too
        if update.hasKey("newStatus") {
            asset.currentStatus = <AssetStatus> update.newStatus;
        }

        // Remove and re-add to update the table
        lock {
            _ = assets.remove(asset.assetTag);
            assets.add(asset.clone());
        }

        return string `Work order ${update.action} for asset ${assetTag} processed successfully.`;
    }

    //remove the schedules from assets
    isolated resource function delete assets/[string assetTag]/schedules/[string schedule]() 
            returns string | error {
        Asset asset;

        lock {        
            if !assets.hasKey(assetTag) {
                return error(string `The asset ${assetTag} is not found.`);
            }
            asset = assets.clone().get(assetTag);
        }

        boolean removed = false;
        string[] updatedSchedules = [];
        foreach string allSchedules in asset.maintenanceSchedules {
            if allSchedules != schedule {
                updatedSchedules.push(allSchedules);
            } else {
                removed = true;
            }
        }
        if !removed {
            return error(string `The schedule ${schedule} is not found for asset ${assetTag}.`);
        }
        asset.maintenanceSchedules = updatedSchedules;

        lock {
            _ = assets.remove(asset.assetTag);
            assets.add(asset.clone());
        }

        return string `Schedule ${schedule} removed successfully from asset ${assetTag}.`;
    }

    // Get overdue assets by comparing maintenance schedules with today's date
    isolated resource function get assets/overdue(@http:Query string todayStr) returns Asset[] {
        lock {
            io:println("total assets: " + assets.clone().length().toString());

            Asset[] overdue = [];

            foreach Asset item in assets {
                io:println("asset has " + item.maintenanceSchedules.length().toString() + " schedules");
                foreach string scheduleStr in item.maintenanceSchedules {
                    io:println("Schedule: " + scheduleStr + " Today: " + todayStr);
                    io:println("comparison result: " + (todayStr> scheduleStr).toString());

                    if  todayStr> scheduleStr  {
                        io:println("Found overdue schedule: " + scheduleStr);
                        overdue.push(item);
                        break;
                    }
                }
            } 
        
        io:println("Total overdue assets: " + overdue.length().toString());

        return overdue.clone();
        }
    }

    isolated resource function get assets/overdueSchedules(@http:Query string todayStr) returns Asset[]{
        lock {
            Asset[] overdueAssets =[];
            
            foreach Asset asset in assets {
                foreach string schedule in asset.maintenanceSchedules {
                    if schedule < todayStr {
                        overdueAssets.push(asset);
                        break;
                    }
                }
            }
            
            return overdueAssets.clone();
        }
    }

    isolated resource function post assets/[string assetTag]/schedules(@http:Payload SchedulesPayload schedules) returns http:Created | AssetTagNotFound | BadRequestMsg | error {
        table <Asset> key(assetTag) assetsCopy;

        lock {
            assetsCopy = assets.clone();
        }

        if !assetsCopy.hasKey(assetTag) {
            AssetTagNotFound notFound= {
                body: {message: string `Asset tag of ${assetTag} not found`, details: string `/assets/${assetTag}`}
            };
            return notFound;
        }
        
        if schedules.dates.length ()== 0 {
            BadRequestMsg bad= {
                body: {message: "No dates provided", details: "The dates array cannot be empty."}
            };
            return bad;
        }

        // If we reach this point, the asset exists and the dates array is valid
        lock {
            Asset asset = assets.clone().get(assetTag);

            // if !contains(asset.maintenanceSchedules, schedules.dates[0]) {
                asset.maintenanceSchedules.push(schedules.dates[0]);
            //}
            _ = assets.remove(asset.assetTag);
            assets.add(asset);
        }

        return http:CREATED;
    }

    // Remove a component from an asset
    //identifies the asset and the component to remove 
    isolated resource function delete assets/[string assetTag]/components/[string componentId]() 
            returns string | error {
        Asset asset;

        lock {        
            if !assets.hasKey(assetTag) {
                return error(string `The asset ${assetTag} is not found.`);
            }
            asset = assets.clone().get(assetTag);
        }

        boolean removed = false;
        string[] updatedComponents = [];
        foreach string comp in asset.components {
            if comp != componentId {
                updatedComponents.push(comp);
            } else {
                removed = true;
            }
        }

        if !removed {
            return error(string `The component ${componentId} is not found for asset ${assetTag}.`);
        }

        asset.components = updatedComponents;

        lock {
            _ = assets.remove(asset.assetTag);
            assets.add(asset.clone());
        }

        return string `Component ${componentId} removed successfully from asset ${assetTag}.`;
    }

    // view assets that belong to one faculty
    isolated resource function get assets/byFaculty/[string faculty]() returns Asset[] {
        Asset[] facAssets = [];

        io:println("Faculty requested: >" + faculty + "<");

        table<Asset> key(assetTag) clonedAssets;

        // clone the assets inside a lock
        lock {
            clonedAssets = assets.clone();
        }

        // loop over the safe copy
        foreach Asset item in clonedAssets {
            if item.faculty.trim().toLowerAscii() == faculty.trim().toLowerAscii() {
                facAssets.push(item.clone());
            }
        }

        return facAssets;
    }
}
                