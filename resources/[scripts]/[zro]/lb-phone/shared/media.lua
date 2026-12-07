---@class PhotoRow
---@field id number
---@field link string
---@field is_video boolean | number
---@field size number
---@field metadata? string
---@field is_favourite boolean | number
---@field timestamp number

---@class PhotoCursor
---@field timestamp number
---@field id number

---@class PhotoAlbumData
---@field id number
---@field title string
---@field shared boolean
---@field cover? string
---@field photoCount number
---@field videoCount number
---@field count number
---@field removable? boolean
---@field isOwner? boolean

---@class PhotoAlbumChanges
---@field added? PhotoRow[]
---@field removed? number[]
---@field updated? PhotoRow[]

---@class PhotoAlbumUpdate : PhotoAlbumChanges
---@field album PhotoAlbumData

---@class GalleryPhoto
---@field id number
---@field src string
---@field isVideo boolean
---@field type? string
---@field favourite boolean
---@field timestamp number
---@field size number

---@param photos? PhotoRow[]
---@return GalleryPhoto[]?
function FormatPhotos(photos)
    if not photos then
        return
    end

    ---@type GalleryPhoto[]
    local formatted = {}

    for i = 1, #photos do
        local photo = photos[i]

        formatted[i] = {
            id = photo.id,

            src = photo.link,
            isVideo = photo.is_video == true or photo.is_video == 1,

            type = photo.metadata,
            favourite = photo.is_favourite == true or photo.is_favourite == 1,

            timestamp = photo.timestamp,
            size = photo.size or 0
        }
    end

    return formatted
end

local anyExternalAllowed = false

for _, v in pairs(Config.AllowExternal) do
    if v then
        anyExternalAllowed = true
    end
end

---@type string[]
local allowedPatterns = {}
---@type string[]
local blockedPatterns = {}

---@param text string
---@return string
local function EscapePattern(text)
    local escaped = text:gsub("(%W)", "%%%1")

    return escaped
end

---@param entry string
---@return string pattern
local function GetHostnamePattern(entry)
    local parts = {}

    for segment in entry:gmatch("[^%.]+") do
        parts[#parts+1] = segment == "*" and "[^.]+" or EscapePattern(segment)
    end

    return "^" .. table.concat(parts, "%.") .. "$"
end

---@param entry string
---@return string exactPattern
---@return string subdomainPattern
local function GetDomainPatterns(entry)
    local escaped = EscapePattern(entry)
    local exactPattern = "^" .. escaped .. "$"
    local subdomainPattern = "^.+%." .. escaped .. "$"

    return exactPattern, subdomainPattern
end

---@param target string[]
---@param entries? string[]
local function AddHostnamePatterns(target, entries)
    if not entries then return end

    for i = 1, #entries do
        target[#target+1] = GetHostnamePattern(entries[i])
    end
end

---@param target string[]
---@param entries? string[]
local function AddDomainPatterns(target, entries)
    if not entries then return end

    for i = 1, #entries do
        local exact, subdomain = GetDomainPatterns(entries[i])
        target[#target+1] = exact
        target[#target+1] = subdomain
    end
end

if anyExternalAllowed then
    AddHostnamePatterns(allowedPatterns, Config.ExternalWhitelistedHostnames)
    AddDomainPatterns(allowedPatterns, Config.ExternalWhitelistedDomains)
    AddHostnamePatterns(blockedPatterns, Config.ExternalBlacklistedHostnames)
    AddDomainPatterns(blockedPatterns, Config.ExternalBlacklistedDomains)
end

AddHostnamePatterns(allowedPatterns, Config.UploadWhitelistedHostnames)
AddDomainPatterns(allowedPatterns, Config.UploadWhitelistedDomains)

---@param hostname string
---@param patterns string[]
---@return boolean
local function DoesHostnameMatchPattern(hostname, patterns)
    for i = 1, #patterns do
        if hostname:find(patterns[i]) then
            return true
        end
    end

    return false
end

---@param link string
---@param source? number # The source, if called on the server. Can be used for logging or other purposes.
---@return boolean allowed
function IsMediaLinkAllowed(link, source)
    if #allowedPatterns == 0 and #blockedPatterns == 0 then
        return true
    end

    local authority = link:match("^https?://([^/?#\\]+)")

    if not authority or authority:find("[%s%c]") then
        debugprint("IsMediaLinkAllowed: Failed to extract hostname from:", link)
        return false
    end

    local hostname = authority:match("[^@]*$"):gsub(":%d*$", ""):gsub("%.+$", ""):lower()

    if hostname:find("%", 1, true) then
        debugprint("IsMediaLinkAllowed: Hostname is percent-encoded:", hostname, "from link:", link)
        return false
    end

    if not hostname:find("%.") then
        debugprint("IsMediaLinkAllowed: Hostname has no dot:", hostname, "from link:", link)
        return false
    end

    if DoesHostnameMatchPattern(hostname, blockedPatterns) then
        debugprint("IsMediaLinkAllowed: Link is blocked by config:", link)
        return false
    end

    if #allowedPatterns == 0 then
        return true
    end

    if DoesHostnameMatchPattern(hostname, allowedPatterns) then
        return true
    end

    return false
end
