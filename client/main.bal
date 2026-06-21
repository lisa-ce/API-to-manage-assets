import ballerina/io;
import ballerina/http;
import ballerina/url;
import ballerina/lang.'int as langInt;
import ballerina/data.jsondata;

enum AssetStatus {
    ACTIVE,
    UNDER_REPAIR,
    DISPOSED
}

enum WorkOrdersStatus{
    CLOSED,
    OPENED
}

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

// create client
http:Client assetClient = check new ("localhost:9090");

public function main() returns error? {
    startInitialMenu();    
}

function startInitialMenu(){
    boolean running = true;

    while running {
        printInitialMenu();

        string choice = io:readln();

        match choice {
            "1" => {
                addAsset();
            }
            "2" => {

                error? result = updateAsset();
                if (result is error) {
                    io:println("Asset update failed: " + result.message());
                } else {
                    io:println("Asset update process completed successfully.");
                }
            }
            "3" => {
                error? result = removeAsset();
                if (result is error) {
                    io:println("Asset removal failed: " + result.message());
                } else {
                    io:println("Asset removal process completed successfully.");
                }
            }
            "4" => {
                listAllAssets();
            }
            "5" => {
                error? errorHappens = listAssetsByFaculty();
                if (errorHappens is error){
                    io:println("Error: ", errorHappens);
                }
            }
            "6" => {
                viewOverdueItems();
            }
            "7" => {
                addComponent();
            }
            "8" => {
                removeComponent();
            }
            "9" => {
                addSchedule();
            }
            "10" => {
                removeSchedule();
            }
            "11" => {
                io:println("Thanks... Goodbye!");
                running = false;
            }
            _ => {io:println("Invalid choice. Please try again.");}
        }
    }
}
function printInitialMenu(){
    io:println("\n===== Asset Management Menu =====");
    io:println("1. Add an asset");
    io:println("2. Update an asset");
    io:println("3. Remove an asset");
    io:println("4. View all assets");
    io:println("5. View assets by faculty");
    io:println("6. View overdue items");
    io:println("7. Add a component");
    io:println("8. Remove a component");
    io:println("9. Add a schedule");
    io:println("10. Remove a schedule");
    io:println("11. Exit");
    io:print("Enter choice: ");
}

function addAsset() {
    boolean running = true;

    while running {
        io:println("\n===== Add Asset Menu =====");
        io:println("1. Enter asset data");
        io:println("2. Back to initial menu");
        io:print("Enter choice: ");

        string choice = io:readln();

        if choice == "1" {
            // Prompt for the needed data
            string newAssetTag = io:readln("Enter the asset tag: ");
            string newName = io:readln("Enter the asset name: ");
            string newFaculty = io:readln("Enter the name of the faculty the asset belongs to: ");
            string newDepartment = io:readln("Enter the name of the department the asset belongs to: ");
            string statusInput = io:readln("Enter the asset status (ACTIVE, UNDER_REPAIR, DISPOSED): ");
            AssetStatus newStatus = checkpanic toAssetStatus(statusInput);
            string newAcquiredDate = io:readln("Enter the asset's acquisition date (YYYY-MM-DD): ");

            int counter = 0;
            string[] newComponents = [];
            string numberOfComponentsString = io:readln("Enter the number of components you want to add: ");
            int|error numberOfComponents = langInt:fromString(numberOfComponentsString);
            if numberOfComponents is int && numberOfComponents > 0 {
                counter = 0;

                while counter < numberOfComponents {
                    newComponents[counter] = io:readln("Enter the name of the component number " + (counter + 1).toString() + ": ");
                    counter = counter + 1;
                }
            }

            string[] newMaintenanceSchedules = [];
            string numberOfSchedulesString = io:readln("Enter the number of schedules you want to add: ");
            int|error numberOfSchedules = langInt:fromString(numberOfSchedulesString);
            if numberOfSchedules is int && numberOfSchedules > 0 {
                counter = 0;

                while counter < numberOfSchedules {
                    newMaintenanceSchedules[counter] = io:readln("Enter the date of the maintenance schedule number " + (counter + 1).toString() + ": ");
                    counter = counter + 1;
                }
            }

            WorkOrdersStatus[] newWorkOrders = [];
            string numberOfWorkOrdersString = io:readln("Enter the number of work orders you want to add (CLOSED/OPENED): ");
            int|error numberOfWorkOrders = langInt:fromString(numberOfWorkOrdersString);
            if numberOfWorkOrders is int && numberOfWorkOrders > 0 {
                counter = 0;

                while counter < numberOfWorkOrders {
                    string workOrderInput = io:readln("Enter the state of the work order number " + (counter + 1).toString() + ": ");
                    newWorkOrders[counter] = checkpanic toWorkOrdersStatus(workOrderInput);
                    counter = counter + 1;
                }
            }

            string[] newTasks = [];
            string numberOfTasksString = io:readln("Enter the number of tasks you want to add: ");
            int|error numberOfTasks = langInt:fromString(numberOfTasksString);
            if numberOfTasks is int && numberOfTasks > 0 {
                counter = 0;

                while counter < numberOfTasks {
                    newTasks[counter] = io:readln("Enter the name of the task number " + (counter + 1).toString() + ": ");
                    counter = counter + 1;
                }
            }

            Asset newAsset = {
                assetTag: newAssetTag,
                name: newName,
                faculty: newFaculty,
                department: newDepartment,
                dateAcquired: newAcquiredDate,
                currentStatus: newStatus,
                components: newComponents,
                maintenanceSchedules: newMaintenanceSchedules,
                workOrders: newWorkOrders,
                tasks: newTasks
            };

            Asset|error addedAsset = assetClient->post("/assets", newAsset);

            if addedAsset is Asset {
                io:print("Added asset:\n");
                io:println(addedAsset);
                io:println();
            } else {
                io:println("Failed to add asset: \n", addedAsset.message());
            }
        } else if choice == "2" {
            running = false;
            startInitialMenu();
        } else {
            io:println("Invalid choice. Please try again.");
        }
    } 
}

// Parse the user's options line into integer tokens (handles multi-digit tokens like "10" or "11")
function parseOptionsToIndexes(string options) returns int[]|error {
    int[] result = [];
    string current = "";
    int len = options.length();
    int idx = 0;
    // build tokens manually (split on spaces)
    while idx < len {
        string ch = options.substring(idx, idx + 1);
        if ch == " " {
            string tok = current.trim();
            if tok.length() > 0 {
                int|error v = int:fromString(tok);
                if (v is int) {
                    result.push(v);
                } else {
                    return error("Invalid token: '" + tok + "'");
                }
                current = "";
            } else {
                // skip repeated spaces
                current = "";
            }
        } else {
            current = current + ch;
        }
        idx = idx + 1;
    }
    // last token
    string lastTok = current.trim();
    if lastTok.length() > 0 {
        int|error v = int:fromString(lastTok);
        if (v is int) {
            result.push(v);
        } else {
            return error("Invalid token: '" + lastTok + "'");
        }
    }
    return result;
}

function updateAsset() returns error?{
    io:println("\n==============Update Asset==============");
    io:println("Enter asset Tag: ");

    string assetTag = io:readln();
    boolean running = displayAsset(assetTag);

    while running{
        io:println("Which attributes would you like to change? Select multiple example: 1 3 8");

        string options = io:readln().trim();
        int[] indexes = [];

        int[]|error parsed = parseOptionsToIndexes(options);
        if (parsed is error) {
            io:println(parsed.message());
            // Ask user again (return to main update loop)
            return;
        }
        indexes = parsed;

        PartialAsset updatedAsset = {assetTag: assetTag}; // just to initialise/declare it
        int i = 0;
        while(i < indexes.length()) {
            match indexes[i] {
                1 => {
                    io:print("Enter new name: ");
                    string newName = io:readln().trim();
                    updatedAsset.name = newName;
                    i = i +1;
                }
                2 => {
                    io:print("Enter new faculty: ");
                    string newFaculty = io:readln().trim();
                    updatedAsset.faculty = newFaculty;
                    i = i +1;
                }
                3 => {
                    io:print("Enter new department: ");
                    string newDepartment = io:readln().trim();
                    updatedAsset.department = newDepartment;
                    i = i +1;
                }
                4 => {
                    io:print("Enter new date acquired (YYYY-MM-DD): ");
                    string newDate = io:readln().trim();
                    updatedAsset.dateAcquired = newDate;
                    i = i +1;
                }
                5 => {
                    boolean runningStatus = true;
                    while runningStatus{
                        io:print("Enter the asset status (ACTIVE, UNDER_REPAIR, DISPOSED): ");
                        string input = io:readln().trim(); // trim to remove extra spaces
                        AssetStatus|error newAssetStatus = toAssetStatus(input);
                        if(newAssetStatus is AssetStatus){
                            updatedAsset.currentStatus = newAssetStatus;
                            runningStatus = false;
                        }else {
                            io:println("Invalid status entered");
                        }
                    }
                    i = i +1;
                }
                6 => {
                    int counter = 0;
                    string[] newComponents = [];
                    string numberOfComponentsString = io:readln("Enter the number of components you want to add: ");
                    int|error numberOfComponents = langInt:fromString(numberOfComponentsString);
                    if numberOfComponents is int && numberOfComponents > 0 {
                        counter = 0;

                        while counter < numberOfComponents {
                            newComponents[counter] = io:readln("Enter the name of the component number " + (counter + 1).toString() + ": ");
                            counter = counter + 1;
                        }
                        updatedAsset.components = newComponents;
                    }
                    i = i +1;
                }
                7 => {
                    int counter = 0;

                    string[] newMaintenanceSchedules = [];
                    string numberOfSchedulesString = io:readln("Enter the number of schedules you want to add: ");
                    int|error numberOfSchedules = langInt:fromString(numberOfSchedulesString);
                    if numberOfSchedules is int && numberOfSchedules > 0 {
                        counter = 0;

                        while counter < numberOfSchedules {
                            newMaintenanceSchedules[counter] = io:readln("Enter the date of the maintenance schedule number " + (counter + 1).toString() + ": ");
                            counter = counter + 1;
                        }
                        updatedAsset.maintenanceSchedules = newMaintenanceSchedules;
                    }
                    i = i +1;
                }
                8 => {
                    int counter = 0;

                    WorkOrdersStatus[] newWorkOrders = [];
                    string numberOfWorkOrdersString = io:readln("Enter the number of work orders you want to add (CLOSED/OPENED): ");
                    int|error numberOfWorkOrders = langInt:fromString(numberOfWorkOrdersString);
                    if numberOfWorkOrders is int && numberOfWorkOrders > 0 {
                        counter = 0;

                        while counter < numberOfWorkOrders {
                            string workOrderInput = io:readln("Enter the state of the work order number " + (counter + 1).toString() + ": ");
                            newWorkOrders[counter] = checkpanic toWorkOrdersStatus(workOrderInput);
                            counter = counter + 1;
                        }
                    }
                    i = i +1;
                }
                9 => {
                    int counter = 0;
                    string[] newTasks = [];
                    string numberOfTasksString = io:readln("Enter the number of tasks you want to add: ");
                    int|error numberOfTasks = langInt:fromString(numberOfTasksString);
                    if numberOfTasks is int && numberOfTasks > 0 {
                        counter = 0;

                        while counter < numberOfTasks {
                            newTasks[counter] = io:readln("Enter the name of the task number " + (counter + 1).toString() + ": ");
                            counter = counter + 1;
                        }
                    }
                    i = i +1;
                }
                10=>{ 
                    int counter = 0;
                    string[] componentsToRemove = [];
                    string numberOfRemovesString = io:readln("Enter the number of components you want to remove: ");
                    int|error numberOfRemoves = langInt:fromString(numberOfRemovesString);
                    if numberOfRemoves is int && numberOfRemoves > 0 {
                        counter = 0;
                        while counter < numberOfRemoves {
                            componentsToRemove.push(io:readln("Enter the name of the component number " + (counter + 1).toString() + ": "));
                            counter = counter + 1;
                        }

                        // fetch the current asset and compute the new components list
                        Asset|error currentAsset = getAsset(assetTag);
                        if currentAsset is Asset {
                            string[] existingComponents = currentAsset.components;
                            if existingComponents.length() == 0 {
                                io:println("This asset has no components to remove.");
                            } else {
                                string[] filteredComponents = [];
                                foreach string comp in existingComponents {
                                    boolean shouldRemove = false;
                                    foreach string rem in componentsToRemove {
                                        if comp == rem {
                                            shouldRemove = true;
                                            break;
                                        }
                                    }
                                    if !shouldRemove {
                                        filteredComponents.push(comp);
                                    } else {
                                        io:println("Marked removed: " + comp);
                                    }
                                }
                                updatedAsset.components = filteredComponents;
                            }
                        } else {
                            io:println("Failed to fetch current asset before removal: " + currentAsset.message());
                        }
                    }
                    i = i + 1;
                }
                11 => {
                    running = false;
                    startInitialMenu();
                    // condition to break out of loop
                }
                _ => {
                    io:println("Invalid choice. Please select 1-9.");
                    i=i+1;
                }
            }
        }

        // send patch request with (path, body)
        http:Response|error response = check assetClient->patch("/assets", updatedAsset);
        if(response is http:Response){
            string payload = check response.getTextPayload();
            io:println("Update response: ");
            io:println(payload);
        }
        
        // io:println("The updated Succesfully!");
        running = false;
        startInitialMenu();
    }
}

// convert string to int
function stringToInt(string input) returns int|error {
    return 'int:fromString(input);
}

function printUpdateOptions(){
    io:println("\n==============Update Options==============");
    io:println("1. Name: ");
    io:println("2. Faculty: ");
    io:println("3. Department: ");
    io:println("4. Date Acquired: ");
    io:println("5. Status: ");
    io:println("6. Components: ");
    io:println("7. Schedules: ");
    io:println("8. Work Orders: ");
    io:println("9. Tasks: ");
    io:println("10. Remove Components:");
    io:println("11. Return to Main menu: ");
    io:println("==========================================");
}

function displayAsset(string assetTag) returns boolean{
    if(validateLength(assetTag) ){
        
        Asset|error asset = getAsset(assetTag);

        if asset is Asset{
            io:println("asset: ");
            assetToString(asset);
            return true;
        }else{

            io:println(asset.message()); //print error message
            startInitialMenu();  
            return false;
            
        }
    }else {
        io:println("Asset tag cannot be empty");
        return false;
    }
}

function validateLength(string input) returns boolean{
    if(input.length() > 0){
        return true;
    }else {
        return false;
    }
}

// Response is not an Asset type, so we convert the JSON payload into an Asset
function getAsset(string assetTag) returns Asset|error {
    Asset|http:Response|error result = assetClient->/assets/[assetTag];
    
    if result is Asset {
        io:println("Asset Name: " + result.name);
        assetToString(result);
        return result;
    } 
    if result is http:Response {
        // Proper error handling for getTextPayload()
        var payload = result.getTextPayload();
        
        if payload is string {
            if (result.statusCode.toString() == "200"){
                if result.statusCode == 200 {
                // essentially converting the json payload into an Asset, hence the `cloneWithType(Asset)` gets the type and clones it
                json|error jsonData = payload.fromJsonString();
                if jsonData is json {
                    return jsonData.cloneWithType(Asset);
                } else {
                    return error("Failed to parse JSON: " + jsonData.message());
                }
            } else {
                return error("HTTP Error " + result.statusCode.toString() + ": " + payload);
            }

            }
            return error("HTTP Error " + result.statusCode.toString() + ": " + payload);
        } else {
            return error("HTTP Error " + result.statusCode.toString() + " (no message)");
        }
    } else {
        return error("Network error: " + result.message());
    }
}
function assetToString(Asset asset){
    io:println("\n==============Asset Details==============");
    io:println("Asset Tag      : ", asset.assetTag);
    io:println("Name           : ", asset.name);
    io:println("Faculty        : ", asset.faculty);
    io:println("Department     : ", asset.department);
    io:println("Date Acquired  : ", asset.dateAcquired);
    io:println("Status         : ", asset.currentStatus.toString());
    io:println("Components     : ", asset.components.toString());
    io:println("Schedules      : ", asset.maintenanceSchedules.toString());
    io:println("Work Orders    : ", asset.workOrders.toString());
    io:println("Tasks          : ", asset.tasks.toString());
    io:println("==========================================\n");
}

function removeAsset() returns error? {
    boolean running = true;

    while running {
        io:println("\n===== Remove Asset Menu =====");
        io:println("1. Remove an asset");
        io:println("2. Back to initial menu");
        io:print("Enter choice: ");

        string choice = io:readln();

        if choice == "1" {
            string assetTag = io:readln("Enter the asset tag: ").trim();
            io:print(string `Are you sure you want to delete asset ${assetTag}? (yes/no): `);
            string confirmation = io:readln().trim().toLowerAscii();

            if confirmation == "yes" {
                
                http:Response response = check assetClient->delete(string `/assets/${assetTag}`);
                string payload = check response.getTextPayload();

                if response.statusCode == 200 {
                    io:println("Asset deleted successfully: " + payload);
                } else {
                    io:println("Deletion failed. Server said: " + payload);
                }  
            }
        } else if choice == "2" {
            running = false;
        } else {
            io:println("Invalid choice. Please try again.");
        }
    }   
}

function listAllAssets() {
    Asset[]|error assets = assetClient->get("/assets");

    if assets is Asset[] {
        io:println("\n===== List of All Assets =====");
        foreach Asset asset in assets {
            io:println("-----------------------------");
            io:println("Asset Tag      : ", asset.assetTag);
            io:println("Name           : ", asset.name);
            io:println("Faculty        : ", asset.faculty);
            io:println("Department     : ", asset.department);
            io:println("Date Acquired  : ", asset.dateAcquired);
            io:println("Status         : ", asset.currentStatus.toString());
            io:println("Components     : ", asset.components.toString());
            io:println("Schedules      : ", asset.maintenanceSchedules.toString());
            io:println("Work Orders    : ", asset.workOrders.toString());
            io:println("Tasks          : ", asset.tasks.toString());
            io:println("-----------------------------\n");
        }
    } else {
        io:println("Failed to fetch assets: ", assets.message());
    }
}

function listAssetsByFaculty() returns error? {
    Asset[]|error assets;
    // ask user for faculty name
    io:print("Enter faculty name: ");
    string facultyN = io:readln();

    // URL encode the faculty name to handle spaces and special characters
    string encodedFaculty = check url:encode(facultyN, "UTF-8");

    // send POST with payload
    http:Response|error getResponse = assetClient->get("/assets/byFaculty/" + encodedFaculty);

    if getResponse is http:Response {
        string|error textPayload = getResponse.getTextPayload();
        if textPayload is string {
            assets = jsondata:parseString(textPayload);
            if assets is Asset[] {
                if assets.length() == 0 {
                    io:println("No assets found for faculty: " + facultyN);
                } else {
                    io:println("\n===== Assets for Faculty: " + facultyN + " =====");
                    foreach Asset asset in assets {
                        io:println("------------------------------------------------");
                        io:println("Asset Tag      : ", asset.assetTag);
                        io:println("Name           : ", asset.name);
                        io:println("Faculty        : ", asset.faculty);
                        io:println("Department     : ", asset.department);
                        io:println("Date Acquired  : ", asset.dateAcquired);
                        io:println("Status         : ", asset.currentStatus.toString());
                        io:println("Components     : ", asset.components.toString());
                        io:println("Schedules      : ", asset.maintenanceSchedules.toString());
                        io:println("Work Orders    : ", asset.workOrders.toString());
                        io:println("Tasks          : ", asset.tasks.toString());
                        io:println("----------------------------------------------\n");
                    }
                }
            } else {
                io:println("Error parsing response to Asset array.");
            }
        } else {
            io:println("Error reading response payload.");
        }
    } else {
        io:println("Request failed: Status code - ", getResponse);
    }
}

function viewOverdueItems() {
    // Getting today's date from user
    string todayStr = io:readln("Enter today's date (YYYY-MM-DD): ");

    // Call API endpoint to fetch overdue assets
    Asset[]|error overdueAssets = assetClient->get("/assets/overdue?todayStr=" + todayStr);

    if overdueAssets is Asset[] {
        if overdueAssets.length() == 0 {
            io:println(" No overdue assets found for date: ", todayStr);
            return;
        }

        io:println("\n===== List of Overdue Assets =====");
        foreach Asset asset in overdueAssets {
            io:println("-----------------------------");
            io:println("Asset Tag      : ", asset.assetTag);
            io:println("Name           : ", asset.name);
            io:println("Faculty        : ", asset.faculty);
            io:println("Department     : ", asset.department);
            io:println("Date Acquired  : ", asset.dateAcquired);
            io:println("Status         : ", asset.currentStatus.toString());
            io:println("Components     : ", asset.components.toString());
            io:println("Schedules      : ", asset.maintenanceSchedules.toString());
            io:println("Work Orders    : ", asset.workOrders.toString());
            io:println("Tasks          : ", asset.tasks.toString());
            io:println("-----------------------------\n");
        }
    } else {
        io:println(" Failed to fetch overdue assets: ", overdueAssets.message());
    }

    io:println("Using date: " + todayStr);
}
function addComponent() {}

function removeComponent() {}

// Define the schedulePayload type
type schedulePayload record {|
    string[] dates;
|};

function addSchedule() {
    io:println("\n===== Add Maintenance Schedules =====");

    // Ask for the asset tag
    string assetTag = io:readln("Enter the asset tag: ");

    string[] rawDates = [];
    string newSchedule = io:readln("Enter the new maintenance schedule date (YYYY-MM-DD): ");
    if newSchedule != "" {
        rawDates.push(newSchedule);
    }

    if rawDates.length() == 0 {
        io:println("No dates entered. Returning to menu.");
        return;
    }
    schedulePayload payload = {dates: rawDates};

    http:Response|error response = assetClient->post("/assets/" + assetTag + "/schedules", payload);

    if response is http:Response {
      if response.statusCode == 201 {
          io:println("Schedules added successfully.");
      } else {
          io:println("Failed to add schedules: " + response.statusCode.toString());
      }
    }
}

function removeSchedule() {
    io:println("\n===== Remove Schedule =====");
    string assetTag = io:readln("Enter the asset tag: ");
    string schedule = io:readln("Enter the schedule date to remove (YYYY-MM-DD): ");

    string path = string `/assets/${assetTag}/schedules/${schedule}`;

    // Send DELETE request
    string|error response = assetClient->delete(path);

    if response is string {
        io:println(response);
    } else {
        io:println("Failed to remove schedule: " + response.message());
    }
}

function toAssetStatus(string input) returns AssetStatus|error {
    match input.toUpperAscii() {
        "ACTIVE" => {
            return ACTIVE;
        }
        "UNDER_REPAIR" => {
            return UNDER_REPAIR;
        }
        "DISPOSED" => {
            return DISPOSED;
        }
        _ => {
            return error("Invalid asset status: " + input);
        }
    }
}

function toWorkOrdersStatus(string input) returns WorkOrdersStatus|error {
    match input.toUpperAscii() {
        "CLOSED" => {
            return CLOSED;
        }
        "OPENED" => {
            return OPENED;
        }
        _ => {
            return error("Invalid work order status: " + input);
        }
    }
}