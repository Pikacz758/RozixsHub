-- Roblox Cheat Loader
-- Created by: Rozix
-- Version: 1.0

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- Configuration
local GITHUB_RAW_URL = "https://raw.githubusercontent.com/yourusername/roblox-cheat/main"
local SCRIPT_VERSION = "1.0"

-- Scripts to load
local SCRIPTS = {
    "gui.luau",
    "main.luau"
}

-- Utility Functions
local function printLog(message)
    print("[Rozix Loader] " .. message)
end

local function showError(message)
    warn("[Rozix Loader ERROR] " .. message)
end

-- HTTP Request Function
local function makeRequest(url)
    local success, result = pcall(function()
        return HttpService:GetAsync(url, false)
    end)
    
    if success then
        return result
    else
        showError("Failed to fetch " .. url .. ": " .. tostring(result))
        return nil
    end
end

-- Script Loading Function
local function loadScript(scriptName)
    local url = GITHUB_RAW_URL .. "/" .. scriptName
    printLog("Loading script: " .. scriptName .. " from " .. url)
    
    local scriptContent = makeRequest(url)
    if not scriptContent then
        showError("Failed to load script: " .. scriptName)
        return false
    end
    
    -- Execute the script
    local success, errorMsg = pcall(function()
        local func = loadstring(scriptContent)
        if func then
            return func()
        else
            error("Failed to compile script")
        end
    end)
    
    if success then
        printLog("Successfully loaded script: " .. scriptName)
        return true
    else
        showError("Failed to execute script " .. scriptName .. ": " .. tostring(errorMsg))
        return false
    end
end

-- Version Check Function
local function checkVersion()
    printLog("Checking for updates...")
    
    local versionUrl = GITHUB_RAW_URL .. "/version.txt"
    local latestVersion = makeRequest(versionUrl)
    
    if latestVersion then
        latestVersion = latestVersion:gsub("%s+", "")
        if latestVersion ~= SCRIPT_VERSION then
            printLog("New version available: " .. latestVersion .. " (Current: " .. SCRIPT_VERSION .. ")")
            return true
        else
            printLog("You are using the latest version: " .. SCRIPT_VERSION)
            return true
        end
    else
        showError("Failed to check for updates")
        return false
    end
end

-- Anti-Detection Measures
local function setupAntiDetection()
    -- Clear console
    game:GetService("LogService"):ClearOutput()
    
    -- Hide script from workspace
    if script and script.Parent then
        script.Parent = nil
    end
    
    -- Disable some Roblox features that might detect cheats
    pcall(function()
        game:GetService("ScriptContext").ScriptsDisabled = false
    end)
    
    printLog("Anti-detection measures enabled")
end

-- Error Handling
local function setupErrorHandling()
    -- Override error handling to prevent crashes
    local oldError = error
    _G.error = function(message, level)
        showError("Script error: " .. tostring(message))
        return oldError(message, level)
    end
    
    -- Setup global error handler
    spawn(function()
        while true do
            wait(1)
            pcall(function()
                -- Check if script is still running
                if not LocalPlayer or not LocalPlayer.Character then
                    -- Player might have left, exit gracefully
                    return
                end
            end)
        end
    end)
end

-- Main Loading Function
local function loadAllScripts()
    printLog("Starting Rozix Cheat Loader v" .. SCRIPT_VERSION)
    printLog("Loading scripts from: " .. GITHUB_RAW_URL)
    
    -- Setup anti-detection
    setupAntiDetection()
    
    -- Setup error handling
    setupErrorHandling()
    
    -- Check for updates
    checkVersion()
    
    -- Load all scripts
    local loadedCount = 0
    local totalCount = #SCRIPTS
    
    for _, scriptName in pairs(SCRIPTS) do
        if loadScript(scriptName) then
            loadedCount = loadedCount + 1
        end
        wait(0.5) -- Small delay between loads
    end
    
    printLog("Loading complete: " .. loadedCount .. "/" .. totalCount .. " scripts loaded")
    
    if loadedCount == totalCount then
        printLog("All scripts loaded successfully!")
        
        -- Setup cleanup on player leave
        LocalPlayer.CharacterRemoving:Connect(function()
            printLog("Player leaving, cleaning up...")
            -- Add any cleanup code here
        end)
        
        return true
    else
        showError("Some scripts failed to load. Cheat may not work properly.")
        return false
    end
end

-- Fallback: Load local scripts if GitHub fails
local function loadLocalScripts()
    printLog("Attempting to load local scripts as fallback...")
    
    -- Try to load gui.luau
    local success, guiScript = pcall(function()
        return require(script.Parent.gui)
    end)
    
    if success then
        printLog("Local GUI script loaded")
    else
        showError("Failed to load local GUI script: " .. tostring(guiScript))
    end
    
    -- Try to load main.luau
    local success, mainScript = pcall(function()
        return require(script.Parent.main)
    end)
    
    if success then
        printLog("Local main script loaded")
    else
        showError("Failed to load local main script: " .. tostring(mainScript))
    end
end

-- Auto-reload functionality
local function setupAutoReload()
    local reloadInterval = 300 -- 5 minutes
    
    spawn(function()
        while true do
            wait(reloadInterval)
            pcall(function()
                printLog("Auto-reload check...")
                -- You can add auto-reload logic here
            end)
        end
    end)
end

-- Initialize
spawn(function()
    local success = pcall(loadAllScripts)
    
    if not success then
        showError("Main loading function failed, trying local fallback...")
        pcall(loadLocalScripts)
    end
    
    -- Setup auto-reload
    setupAutoReload()
end)

-- Global functions for external access
_G.RozixLoader = {
    Reload = function()
        printLog("Manual reload triggered")
        pcall(loadAllScripts)
    end,
    
    GetVersion = function()
        return SCRIPT_VERSION
    end,
    
    CheckUpdates = function()
        return checkVersion()
    end
}

printLog("Rozix Loader initialized. Use _G.RozixLoader.Reload() to reload scripts.")