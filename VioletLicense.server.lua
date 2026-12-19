local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local endpoint = script:GetAttribute("LicenseEndpoint")
assert(type(endpoint) == "string" and endpoint:match("^https://"), "Set the LicenseEndpoint attribute")

local lastAttempt = {}
local remote = Instance.new("RemoteFunction")
remote.Name = "VioletLicense"
remote.OnServerInvoke = function(player, key)
    if type(key) ~= "string" or #key ~= 35 or not key:match("^VH%-%x+$") then
        return {error="invalid"}
    end
    local now = os.clock()
    if lastAttempt[player] and now - lastAttempt[player] < 2 then
        return {error="limited"}
    end
    lastAttempt[player] = now
    local ok, result = pcall(function()
        local response = HttpService:RequestAsync({
            Url=endpoint, Method="POST", Headers={["Content-Type"]="application/json"},
            Body=HttpService:JSONEncode({key=key:upper()})
        })
        local data = HttpService:JSONDecode(response.Body)
        if response.Success and type(data.expiresAt) == "number" and data.expiresAt > os.time() then
            return {expiresAt=data.expiresAt, remaining=data.expiresAt-os.time()}
        end
        if response.StatusCode == 410 then return {error="expired"} end
        if response.StatusCode == 400 or response.StatusCode == 404 then return {error="invalid"} end
        return {error="unavailable"}
    end)
    return ok and result or {error="unavailable"}
end
remote.Parent = Storage
Players.PlayerRemoving:Connect(function(player) lastAttempt[player] = nil end)
