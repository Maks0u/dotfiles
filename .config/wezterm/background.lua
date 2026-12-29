local wezterm = require("wezterm")

-- https://wezterm.org/config/lua/config/background.html
local image_url = "https://images.pexels.com/photos/547115/pexels-photo-547115.jpeg"
local cache_dir = (wezterm.home_dir or os.getenv("HOME")) .. "/.cache/wezterm"
local image_path = cache_dir .. "/background.jpeg"

local function file_exists(path)
    local f = io.open(path, "r")
    if f ~= nil then
        io.close(f)
        return true
    end
    return false
end

-- Download image automatically if missing
if not file_exists(image_path) then
    wezterm.log_info("Downloading background image from " .. image_url)
    local success, stdout, stderr = wezterm.run_child_process({
        "curl",
        "--create-dirs",
        "-fsSL",
        "-o",
        image_path,
        image_url,
    })
    if not success then
        wezterm.log_error("Failed to download background image: " .. tostring(stderr))
    end
end

if file_exists(image_path) then
    return {
        {
            source = {
                File = image_path,
            },
            height = "Cover",
            horizontal_align = "Center",
            vertical_align = "Middle",
        },
        {
            source = {
                Color = "hsla(229deg, 19%, 23%, 0.87)",
            },
            width = "100%",
            height = "100%",
        },
    }
else
    return {
        {
            source = {
                Color = "hsla(229deg, 19%, 23%, 0.94)",
            },
            width = "100%",
            height = "100%",
        },
    }
end
