local Scripts = {
    { PlacesIds = {2753915549, 4442272183, 7449423635}, UrlPath = "BloxFruits.luau" },
    { PlacesIds = {10260193230}, UrlPath = "MemeSea.luau" },
}

local fetcher, urls = {}, {}
local _ENV = (getgenv or getrenv or getfenv)()

urls.Owner = "https://raw.githubusercontent.com/tlredz/"
urls.Repository = urls.Owner .. "Scripts/refs/heads/main/"
urls.Translator = urls.Repository .. "Translator/"
urls.Utils = urls.Repository .. "Utils/"

-- GUI PERSONALIZADA
local CoreGui = (gethui and gethui()) or game:GetService("CoreGui")
if CoreGui:FindFirstChild("kobayashi-panel") then
    CoreGui["kobayashi-panel"]:Destroy()
end

local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "kobayashi-panel"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false

-- Fondo principal
local Background = Instance.new("ImageLabel", ScreenGui)
Background.Size = UDim2.fromScale(1, 1)
Background.Image = "https://drive.google.com/uc?export=view&id=1SWN65DlWV9pf70NoG2Rknc7k8xj9wu9I"
Background.ScaleType = Enum.ScaleType.Crop
Background.Visible = true

-- Título
local Title = Instance.new("TextLabel", Background)
Title.Size = UDim2.fromScale(0.5, 0.1)
Title.AnchorPoint = Vector2.new(0.5, 0)
Title.Position = UDim2.fromScale(0.5, 0.05)
Title.Text = "Kobayashi Hub"
Title.Font = Enum.Font.FredokaOne
Title.TextScaled = true
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.BackgroundTransparency = 1

-- 🌸 Burbuja flotante 🌸
local Bubble = Instance.new("ImageButton", ScreenGui)
Bubble.Name = "Bubble"
Bubble.Size = UDim2.new(0, 80, 0, 80)
Bubble.Position = UDim2.new(1, -100, 1, -100) -- abajo derecha
Bubble.AnchorPoint = Vector2.new(1, 1)
Bubble.BackgroundTransparency = 1
Bubble.Image = "https://drive.google.com/uc?export=view&id=1SWN65DlWV9pf70NoG2Rknc7k8xj9wu9I"
Bubble.Visible = true

-- Hacer la burbuja draggable
local UIS = game:GetService("UserInputService")
local dragging, dragInput, dragStart, startPos

Bubble.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Bubble.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Bubble.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Bubble.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Abrir / cerrar panel con la burbuja
local PanelVisible = true
Bubble.MouseButton1Click:Connect(function()
    PanelVisible = not PanelVisible
    Background.Visible = PanelVisible
    Title.Visible = PanelVisible
end)

-- 🔗 Lógica original del loader (igual que antes)
do
    local last_exec = _ENV.rz_execute_debounce
    if last_exec and (tick() - last_exec) <= 5 then
        return nil
    end
    _ENV.rz_execute_debounce = tick()
end

do
    local executor = syn or fluxus
    local queueteleport = queue_on_teleport or (executor and executor.queue_on_teleport)

    if not _ENV.rz_added_teleport_queue and type(queueteleport) == "function" then
        local ScriptSettings = {...}
        local SettingsCode = ""
        _ENV.rz_added_teleport_queue = true

        local Success, EncodedSettings = pcall(function()
            return game:GetService("HttpService"):JSONEncode(ScriptSettings)
        end)

        if Success and EncodedSettings then
            SettingsCode = "unpack(game:GetService('HttpService'):JSONDecode('" .. EncodedSettings .. "'))"
        end

        pcall(queueteleport, ("loadstring(game:HttpGet('%smain.luau'))(%s)"):format(urls.Repository, SettingsCode))
    end
end

do
    if _ENV.rz_error_message then
        _ENV.rz_error_message:Destroy()
    end

    local identifyexecutor = identifyexecutor or (function() return "Unknown" end)

    local function CreateMessageError(Text)
        _ENV.loadedFarm = nil
        _ENV.OnFarm = false
        local Message = Instance.new("Message", workspace)
        Message.Text = string.gsub(Text, urls.Owner, "")
        _ENV.rz_error_message = Message
        error(Text, 2)
    end

    local function formatUrl(Url)
        for key, path in urls do
            if Url:find("{" .. key .. "}") then
                return select(1, Url:gsub("{" .. key .. "}", path))
            end
        end
        return Url
    end

    function fetcher.get(Url)
        local success, response = pcall(function()
            return game:HttpGet(formatUrl(Url))
        end)
        if success then
            return response
        else
            CreateMessageError(`[1] [{ identifyexecutor() }] failed to get http/url/raw: { Url }\n>>{ response }<<`)
        end
    end

    function fetcher.load(Url: string, concat: string?)
        local raw = fetcher.get(Url) .. (if concat then concat else "")
        local runFunction, errorText = loadstring(raw)
        if type(runFunction) ~= "function" then
            CreateMessageError(`[2] [{ identifyexecutor() }] sintax error: { Url }\n>>{ errorText }<<`)
        else
            return runFunction
        end
    end
end

local function IsPlace(Script)
    if Script.PlacesIds and table.find(Script.PlacesIds, game.PlaceId) then
        return true
    elseif Script.GameId and Script.GameId == game.GameId then
        return true
    end
end

for _, Script in Scripts do
    if IsPlace(Script) then
        return fetcher.load("{Repository}Games/" .. Script.UrlPath)(fetcher, ...)
    end
end
